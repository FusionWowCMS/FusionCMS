<?php

use MX\MX_Controller;

/**
 * Game Master - announcements
 *
 * Broadcasts a message to every player of a realm and keeps a small history
 * of what was sent, so two GMs do not announce the same thing twice.
 *
 * @property Gm_model $gm_model
 */
class Announce extends MX_Controller
{
    public function __construct()
    {
        parent::__construct();

        requirePermission('announce');

        $this->load->helper('text');
        $this->load->model('gm_model');
        $this->load->config('gm_config');
    }

    public function index(): void
    {
        $this->_passClientLang();

        $this->template->setTitle(lang('announcements', 'gm'));

        $realmOptions = [];
        $realmStatus  = [];

        foreach ($this->realms->getRealms() as $realm) {
            $id = (int) $realm->getId();

            $realmOptions[$id] = $realm->getName();
            $realmStatus[$id]  = [
                'online'     => (int) $realm->getOnline(),
                'hasConsole' => $this->gm_model->canUseConsole($realm),
            ];
        }

        $history = [];

        foreach ($this->gm_model->getAnnouncements(25) as $row) {
            $row['gm_name']    = $this->external_account_model->getUsername((int) $row['sent_by']);
            $row['realm_name'] = $realmOptions[(int) $row['realm_id']] ?? ('#' . $row['realm_id']);
            $row['ago']        = $this->template->formatTime(max(0, time() - (int) $row['sent_at'])) . ' ' . lang('ago', 'gm');

            $history[] = $row;
        }

        $data = [
            'url'           => $this->template->page_url,
            'nav_active'    => 'announce',
            'realm_options' => $realmOptions,
            'realm_status'  => $realmStatus,
            'history'       => $history,
            'max_length'    => (int) $this->config->item('gm_announce_max_length'),
            'tables_ready'  => $this->gm_model->tablesReady(),
            'can'           => $this->gm_model->permissionMap(),
            'csrf'          => $this->input->cookie('csrf_cookie_name'),
        ];

        $content = $this->template->loadPage('announce.tpl', $data);
        $output  = $this->template->box(breadcrumb([
            'gm' => lang('gm_panel', 'gm'),
            'gm/announce' => lang('announcements', 'gm'),
        ]), $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /**
     * Send the announcement to every selected realm.
     */
    public function send(): void
    {
        $this->_requirePost();

        $message = Gm_model::cleanArgument(trim((string) $this->input->post('message')), (int) $this->config->item('gm_announce_max_length'));
        $realms  = $this->input->post('realms');

        if ($message === '') {
            $this->_error(lang('announce_empty', 'gm'));
        }

        if (!is_array($realms) || !$realms) {
            $this->_error(lang('announce_no_realm', 'gm'));
        }

        $sent  = 0;
        $skipped = 0;

        foreach ($realms as $realmId) {
            $realm = $this->_realm($realmId);

            if (!$realm || !$this->gm_model->canUseConsole($realm)) {
                $skipped++;
                continue;
            }

            if (!$this->gm_model->runCommand($realm, 'announce', ['message' => '"' . $message . '"'])) {
                $skipped++;
                continue;
            }

            $realmId = (int) $realm->getId();

            $this->gm_model->logAnnouncement($realmId, $message, (int) $this->user->getId());
            $this->dblogger->createGMLog('Announcement: ' . $message, $realm->getName(), Gm_model::TYPE_ANNOUNCEMENT, $realmId);

            $sent++;
        }

        if ($sent === 0) {
            $this->_error(lang('announce_failed', 'gm'));
        }

        $this->_success(
            str_replace(['%sent%', '%skipped%'], [(string) $sent, (string) $skipped], lang('announce_sent', 'gm')),
            ['sent' => $sent, 'skipped' => $skipped]
        );
    }

    /* ---------------------------------------------------------------------
     |  Helpers
     * ------------------------------------------------------------------ */

    private function _realm($realmId)
    {
        if (!$realmId || !is_numeric($realmId) || !$this->realms->realmExists((int) $realmId)) {
            return null;
        }

        return $this->realms->getRealm((int) $realmId);
    }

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
