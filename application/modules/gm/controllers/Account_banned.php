<?php

use MX\MX_Controller;

/**
 * Game Master - banned accounts
 *
 * @property Gm_model $gm_model
 */
class Account_banned extends MX_Controller
{
    public function __construct()
    {
        parent::__construct();

        // Working on bans needs at least one of the two permissions
        if (!hasPermission('ban') && !hasPermission('unban')) {
            $this->template->showError(lang('permission_denied', 'error'));
        }

        $this->load->helper('text');
        $this->load->model('gm_model');
        $this->load->config('gm_config');
    }

    public function index($status = 'active'): void
    {
        $this->_passClientLang();

        $this->template->setTitle(lang('banned_account_list', 'gm'));

        $status = $status === 'expired' ? 'expired' : 'active';

        $connection = $this->external_account_model->getConnection();
        $bans       = $this->gm_model->getAccountsBan($connection, $status === 'active' ? 1 : 0);

        // Username, e-mail and last IP of every banned account, in one query
        $accounts = $this->gm_model->getAccounts(array_column($bans, 'id'));

        $now   = time();
        $rows  = [];

        foreach ($bans as $ban) {
            $accountId = (int) $ban['id'];
            $unbanDate = (int) ($ban['unbandate'] ?? 0);
            $bandate   = (int) ($ban['bandate'] ?? 0);

            // A permanent ban is marked with an unbandate in the past
            $permanent = $unbanDate > 0 && $unbanDate <= $bandate;
            $remaining = (!$permanent && $unbanDate > $now) ? $unbanDate - $now : 0;

            $ban['account_id']  = $accountId;
            $ban['username']    = $accounts[$accountId]['username'] ?? $this->external_account_model->getUsername($accountId);
            $ban['email']       = $accounts[$accountId]['email'] ?? '';
            $ban['last_ip']     = $accounts[$accountId]['last_ip'] ?? '';
            $ban['last_login']  = $accounts[$accountId]['last_login'] ?? '';
            $ban['permanent']   = $permanent;
            $ban['remaining']   = $remaining;
            $ban['remaining_text'] = $remaining > 0
                ? $this->template->formatTime($remaining)
                : ($permanent ? lang('permanent', 'gm') : lang('expired', 'gm'));

            $rows[] = $ban;
        }

        $active = 0;

        foreach ($rows as $row) {
            if (!$row['permanent'] && $row['remaining'] > 0) {
                $active++;
            }
        }

        $data = [
            'url'            => $this->template->page_url,
            'nav_active'     => 'account_banned',
            'status'         => $status,
            'bans'           => $rows,
            'total'          => count($rows),
            'active_count'   => $active,
            'permanent_count' => count($rows) - $active,
            'ban_durations'  => $this->gm_model->banDurations(),
            'reasons'        => $this->gm_model->banReasons(),
            'can_ban'        => hasPermission('ban'),
            'can_unban'      => hasPermission('unban'),
            'can'            => $this->gm_model->permissionMap(),
            'csrf'           => $this->input->cookie('csrf_cookie_name'),
        ];

        $content = $this->template->loadPage('account_banned.tpl', $data);
        $output  = $this->template->box(breadcrumb([
            'gm' => lang('gm_panel', 'gm'),
            'gm/account_banned' => lang('banned_account_list', 'gm'),
        ]), $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /**
     * Lift the ban of an account.
     */
    public function unban($id = false): void
    {
        requirePermission('unban');

        $this->_requirePost();

        if (!$id || !is_numeric($id)) {
            $this->_error(lang('invalid', 'gm'));
        }

        $this->gm_model->setUnBanAccount($this->external_account_model->getConnection(), (int) $id);

        $this->dblogger->createGMLog('Account unbanned', (int) $id, Gm_model::TYPE_ACCOUNT, 1);

        $this->_success(lang('account_has_been_unbanned', 'gm'));
    }

    /* ---------------------------------------------------------------------
     |  Helpers
     * ------------------------------------------------------------------ */

    private function _requirePost(): void
    {
        if ($this->input->method() !== 'post' || !$this->input->is_ajax_request()) {
            $this->_error(lang('invalid_request', 'gm'));
        }
    }

    private function _success(string $message = '', array $data = []): void
    {
        die(json_encode(['success' => true, 'message' => $message] + $data));
    }

    private function _error(string $message): void
    {
        die(json_encode(['success' => false, 'message' => $message]));
    }

    /**
     * Hand the language strings of gm.js to the client
     */
    private function _passClientLang(): void
    {
        $this->gm_model->registerClientLang();
    }
}
