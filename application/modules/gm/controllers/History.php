<?php

use MX\MX_Controller;

/**
 * Game Master - activity log
 *
 * @property Gm_model $gm_model
 */
class History extends MX_Controller
{
    /** Log types that can be filtered for */
    private const TYPES = [
        'ticket',
        'characters',
        'account',
        'ip',
        'announce',
    ];

    public function __construct()
    {
        parent::__construct();

        requirePermission('history');

        $this->load->helper('text');
        $this->load->model('gm_model');
        $this->load->config('gm_config');
    }

    public function index(): void
    {
        $this->_passClientLang();

        $this->template->setTitle(lang('history_list', 'gm'));

        $filters = $this->_filters();
        $perPage = max(10, (int) $this->config->item('gm_history_per_page'));
        $page    = max(1, (int) $this->input->get('page'));

        $total = $this->gm_model->countGmLogs($filters);
        $logs  = $this->gm_model->getGmLogs($filters, $perPage, ($page - 1) * $perPage);

        $realmOptions = [];

        foreach ($this->realms->getRealms() as $realm) {
            $realmOptions[(int) $realm->getId()] = $realm->getName();
        }

        // Both pagination and the CSV export have to keep the filters
        $query = array_filter($filters, function ($value) {
            return $value !== '' && $value !== 0;
        });

        $pageUrl = function (int $target) use ($query) {
            return $this->template->page_url . 'gm/history?' . http_build_query($query + ['page' => $target]);
        };

        $data = [
            'url'          => $this->template->page_url,
            'nav_active'   => 'history',
            'page_prev'    => $pageUrl(max(1, $page - 1)),
            'page_next'    => $pageUrl($page + 1),
            'export_url'   => $this->template->page_url . 'gm/history/export?' . http_build_query($query),
            'logs'         => $logs,
            'total'        => $total,
            'page'         => $page,
            'per_page'     => $perPage,
            'pages'        => max(1, (int) ceil($total / $perPage)),
            'filters'      => $filters,
            'types'        => self::TYPES,
            'realm_options' => $realmOptions,
            'testers'      => $this->_staffOptions(),
            'can_export'   => hasPermission('exportHistory'),
            'can'          => $this->gm_model->permissionMap(),
            'csrf'         => $this->input->cookie('csrf_cookie_name'),
        ];

        $content = $this->template->loadPage('history.tpl', $data);
        $output  = $this->template->box(breadcrumb([
            'gm' => lang('gm_panel', 'gm'),
            'gm/history' => lang('history_list', 'gm'),
        ]), $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /**
     * Download the filtered log as a CSV file.
     */
    public function export(): void
    {
        requirePermission('exportHistory');

        // Make sure the download really starts with a clean buffer
        while (ob_get_level() > 0) {
            ob_end_clean();
        }

        $logs = $this->gm_model->getGmLogs($this->_filters(), 5000, 0);

        header('Content-Type: text/csv; charset=utf-8');
        header('Content-Disposition: attachment; filename="gm-activity-' . date('Y-m-d-Hi') . '.csv"');

        $handle = fopen('php://output', 'w');

        // UTF-8 BOM, so that Excel opens the file with the right encoding
        fwrite($handle, "\xEF\xBB\xBF");

        fputcsv($handle, ['ID', 'Date', 'GM', 'Type', 'Action', 'Affected', 'IP', 'Realm']);

        foreach ($logs as $log) {
            fputcsv($handle, [
                (int) $log['id'],
                date('Y-m-d H:i:s', (int) $log['time']),
                (string) ($log['gmName'] ?? ''),
                (string) $log['type'],
                (string) $log['action'],
                $log['type'] === Gm_model::TYPE_CHARACTER && $log['charName'] ? $log['charName'] : (string) $log['affected'],
                (string) $log['ip'],
                (int) $log['realm'],
            ]);
        }

        fclose($handle);

        die();
    }

    /* ---------------------------------------------------------------------
     |  Helpers
     * ------------------------------------------------------------------ */

    /**
     * @return array<string,mixed>
     */
    private function _filters(): array
    {
        $from = (string) $this->input->get('from');
        $to   = (string) $this->input->get('to');

        return [
            'q'      => trim((string) $this->input->get('q')),
            'type'   => in_array($this->input->get('type'), self::TYPES, true) ? (string) $this->input->get('type') : '',
            'realm'  => (int) $this->input->get('realm'),
            'gm'     => (int) $this->input->get('gm'),
            'from'   => $from !== '' ? (int) strtotime($from) : 0,
            'to'     => $to !== '' ? (int) strtotime($to . ' 23:59:59') : 0,
        ];
    }

    /**
     * Staff members that appear in the filter, id => username.
     *
     * @return array<int,string>
     */
    private function _staffOptions(): array
    {
        $options = [];

        // Only the last handful of log rows is read, the filter does not have
        // to contain every GM that ever used the panel.
        foreach ($this->gm_model->getRecentGmLogs(200) as $log) {
            $id = (int) $log['gm_id'];

            if ($id > 0 && $log['gmName']) {
                $options[$id] = $log['gmName'];
            }
        }

        asort($options);

        return $options;
    }

    /**
     * Hand the language strings of gm.js to the client
     */
    private function _passClientLang(): void
    {
        $this->gm_model->registerClientLang();
    }
}
