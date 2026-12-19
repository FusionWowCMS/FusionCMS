<?php

use MX\MX_Controller;

/**
 * Game Master - banned IP addresses
 *
 * @property Gm_model $gm_model
 */
class Ip_banned extends MX_Controller
{
    public function __construct()
    {
        parent::__construct();

        if (!hasPermission('ban') && !hasPermission('unban')) {
            $this->template->showError(lang('permission_denied', 'error'));
        }

        $this->load->helper('text');
        $this->load->model('gm_model');
        $this->load->config('gm_config');
    }

    public function index(): void
    {
        $this->_passClientLang();

        $this->template->setTitle(lang('banned_ip_list', 'gm'));

        $bans = $this->gm_model->getIPsBan($this->external_account_model->getConnection());

        $now     = time();
        $active  = 0;
        $reasons = [];

        foreach ($bans as $index => $ban) {
            $unbanDate = (int) ($ban['unbandate'] ?? 0);
            $bandate   = (int) ($ban['bandate'] ?? 0);
            $permanent = $unbanDate > 0 && $unbanDate <= $bandate;
            $remaining = (!$permanent && $unbanDate > $now) ? $unbanDate - $now : 0;

            if ($remaining > 0) {
                $active++;
            }

            $bans[$index]['permanent']      = $permanent;
            $bans[$index]['remaining']      = $remaining;
            $bans[$index]['remaining_text'] = $remaining > 0
                ? $this->template->formatTime($remaining)
                : ($permanent ? lang('permanent', 'gm') : lang('expired', 'gm'));

            $reason = trim((string) ($ban['banreason'] ?? ''));

            if ($reason !== '') {
                $reasons[$reason] = ($reasons[$reason] ?? 0) + 1;
            }
        }

        arsort($reasons);

        $data = [
            'url'         => $this->template->page_url,
            'nav_active'  => 'ip_banned',
            'bans'        => $bans,
            'total'       => count($bans),
            'active_count' => $active,
            'top_reasons' => array_slice($reasons, 0, 5, true),
            'durations'   => $this->gm_model->banDurations(),
            'reasons'     => $this->gm_model->banReasons(),
            'can_ban'     => hasPermission('ban'),
            'can_unban'   => hasPermission('unban'),
            'can'         => $this->gm_model->permissionMap(),
            'csrf'        => $this->input->cookie('csrf_cookie_name'),
        ];

        $content = $this->template->loadPage('ip_banned.tpl', $data);
        $output  = $this->template->box(breadcrumb([
            'gm' => lang('gm_panel', 'gm'),
            'gm/ip_banned' => lang('banned_ip_list', 'gm'),
        ]), $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /**
     * Ban an IP address.
     */
    public function banIP(): void
    {
        requirePermission('ban');

        $this->_requirePost();

        $ip      = trim((string) $this->input->post('ip'));
        $reason  = Gm_model::cleanArgument((string) $this->input->post('reason'));
        $hours   = (int) $this->input->post('hours');

        if (!filter_var($ip, FILTER_VALIDATE_IP)) {
            $this->_error(lang('invalid_ip', 'gm'));
        }

        if ($reason === '') {
            $this->_error(lang('reason_required', 'gm'));
        }

        if ($hours < 0) {
            $this->_error(lang('invalid', 'gm'));
        }

        // 0 hours means permanent, the emulator convention for that is a huge
        // unbandate.
        $duration = $hours > 0 ? $hours : 876000;

        $this->gm_model->setBanIP($this->external_account_model->getConnection(), $ip, $this->user->getUsername(), $reason, $duration);

        $this->dblogger->createGMLog('IP banned: ' . $ip . ' (' . ($hours > 0 ? $hours . 'h' : 'permanent') . ') - ' . $reason, $ip, Gm_model::TYPE_IP, 1);

        $this->_success(lang('ip_has_been_banned', 'gm'), ['ip' => $ip]);
    }

    /**
     * Lift an IP ban.
     */
    public function unbanIP(): void
    {
        requirePermission('unban');

        $this->_requirePost();

        $ip = trim((string) $this->input->post('ip'));

        if (!filter_var($ip, FILTER_VALIDATE_IP)) {
            $this->_error(lang('invalid_ip', 'gm'));
        }

        $this->gm_model->setUnBanIP($this->external_account_model->getConnection(), $ip);

        $this->dblogger->createGMLog('IP unbanned: ' . $ip, $ip, Gm_model::TYPE_IP, 1);

        $this->_success(lang('ip_has_been_unbanned', 'gm'));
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
