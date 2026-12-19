<?php

use MX\MX_Controller;

/**
 * Game Master - dashboard and ticket queue
 *
 * @property Gm_model $gm_model
 */
class Gm extends MX_Controller
{
    /** A ticket is marked with a colour when it waited longer than this, in seconds */
    private int $warningAge;
    private int $highAge;
    private int $urgentAge;

    public function __construct()
    {
        parent::__construct();

        requirePermission('view');

        $this->load->helper('text');
        $this->load->model('gm_model');
        $this->load->config('gm_config');

        $this->warningAge = (int) $this->config->item('gm_ticket_warning_hours') * 3600;
        $this->highAge    = (int) $this->config->item('gm_ticket_high_hours') * 3600;
        $this->urgentAge  = (int) $this->config->item('gm_ticket_urgent_hours') * 3600;
    }

    /* ---------------------------------------------------------------------
     |  Dashboard
     * ------------------------------------------------------------------ */

    public function index(): void
    {
        $this->_passClientLang();

        $this->template->setTitle(lang('dashboard', 'gm'));

        $realms          = [];
        $queue           = [];
        $realmOptions    = [];
        $onlineTotal     = 0;
        $ticketsPerRealm = [];

        foreach ($this->realms->getRealms() as $realm) {
            $realmId = (int) $realm->getId();

            $tickets = $this->_ticketQueue($realm);
            $online  = (int) $realm->getOnline();

            $onlineTotal             += $online;
            $realmOptions[$realmId]   = $realm->getName();
            $ticketsPerRealm[$realmId] = $tickets;

            $realms[$realmId] = [
                'id'         => $realmId,
                'name'       => $realm->getName(),
                'hasConsole' => $this->gm_model->canUseConsole($realm),
                'online'     => $online,
                'cap'        => (int) $realm->getCap(),
                'percentage' => (int) $realm->getPercentage(),
                'ticketCount' => count($tickets),
                'oldest'     => $tickets ? $tickets[0]['waiting'] : 0,
            ];

            foreach ($tickets as $ticket) {
                $ticket['realm_id']   = $realmId;
                $ticket['realm_name'] = $realm->getName();
                $queue[]              = $ticket;
            }
        }

        // The busiest tickets first: urgent ones, then whatever waited longest
        usort($queue, function (array $a, array $b) {
            return $this->_priorityWeight($b['priority']) <=> $this->_priorityWeight($a['priority'])
                ?: $b['waiting'] <=> $a['waiting'];
        });

        $data = [
            'url'            => $this->template->page_url,
            'nav_active'     => 'dashboard',
            'realms'         => $realms,
            'realm_options'  => $realmOptions,
            'default_realm_id' => (int) array_key_first($realmOptions),
            'queue'          => array_slice($queue, 0, max(1, (int) $this->config->item('gm_dashboard_tickets'))),
            'summary'        => $this->gm_model->summariseTickets($ticketsPerRealm),
            'online_total'   => $onlineTotal,
            'banned_accounts' => $this->gm_model->countActiveAccountBans(),
            'banned_ips'     => $this->gm_model->countBannedIps(),
            'recent_logs'    => $this->gm_model->getRecentGmLogs((int) $this->config->item('gm_dashboard_logs')),
            'tables_ready'   => $this->gm_model->tablesReady(),
            'ban_durations'  => $this->gm_model->banDurations(),
            'ban_reasons'    => $this->gm_model->banReasons(),
            'can'            => $this->gm_model->permissionMap(),
            'csrf'           => $this->input->cookie('csrf_cookie_name'),
        ];

        $content = $this->template->loadPage('gm.tpl', $data);
        $output  = $this->template->box(lang('gm_panel', 'gm'), $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /* ---------------------------------------------------------------------
     |  Ticket queue
     * ------------------------------------------------------------------ */

    public function tickets($realmId = 0): void
    {
        requirePermission('tickets');

        $this->_passClientLang();

        $this->template->setTitle(lang('ticket_list', 'gm'));

        // The realm is part of the URL, but the filter form sends it as a
        // query string, so both are accepted.
        $realmId = (int) $realmId ?: (int) $this->input->get('realm');

        $filters = [
            'priority' => (string) $this->input->get('priority'),
            'assigned' => (string) $this->input->get('assigned'),
            'q'        => trim((string) $this->input->get('q')),
        ];

        $realms  = [];
        $queue   = [];
        $realmOptions = [];

        foreach ($this->realms->getRealms() as $realm) {
            $id = (int) $realm->getId();

            $realmOptions[$id] = $realm->getName();

            if ($realmId && $id !== $realmId) {
                continue;
            }

            $tickets = $this->_ticketQueue($realm);

            $realms[$id] = [
                'id'         => $id,
                'name'       => $realm->getName(),
                'hasConsole' => $this->gm_model->canUseConsole($realm),
                'ticketCount' => count($tickets),
            ];

            foreach ($tickets as $ticket) {
                $ticket['realm_id']   = $id;
                $ticket['realm_name'] = $realm->getName();
                $queue[]              = $ticket;
            }
        }

        $queue = $this->_filterTickets($queue, $filters);

        usort($queue, function (array $a, array $b) {
            return $this->_priorityWeight($b['priority']) <=> $this->_priorityWeight($a['priority'])
                ?: $b['waiting'] <=> $a['waiting'];
        });

        $data = [
            'url'            => $this->template->page_url,
            'nav_active'     => 'tickets',
            'realms'         => $realms,
            'realm_options'  => $realmOptions,
            'realm_id'       => $realmId,
            'tickets'        => $queue,
            'total'          => count($queue),
            'filters'        => $filters,
            'priorities'     => Gm_model::PRIORITIES,
            'tables_ready'   => $this->gm_model->tablesReady(),
            'canned_replies' => $this->gm_model->cannedReplies(),
            'disable_items'  => (bool) $this->config->item('gm_disable_send_item'),
            'icon_path'      => rtrim((string) $this->config->item('api_item_icons'), '/'),
            'can'            => $this->gm_model->permissionMap(),
            'csrf'           => $this->input->cookie('csrf_cookie_name'),
        ];

        $content = $this->template->loadPage('tickets.tpl', $data);
        $output  = $this->template->box(lang('gm_panel', 'gm'), $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /* ---------------------------------------------------------------------
     |  Ticket actions
     * ------------------------------------------------------------------ */

    /**
     * Answer a ticket by in-game mail.
     */
    public function answer($realmId = false, $id = false): void
    {
        requirePermission('answer');

        $this->_requirePost();

        $realm = $this->_realm($realmId);

        if (!$realm || !$id || !is_numeric($id)) {
            $this->_error(lang('invalid', 'gm'));
        }

        $ticket = $this->gm_model->getTicket($realm, (int) $id);

        if (!$ticket) {
            $this->_error(lang('ticket_not_found', 'gm'));
        }

        $body = (string) $this->input->post('message');

        if (trim($body) === '') {
            $this->_error(lang('message_empty', 'gm'));
        }

        if (strlen($body) >= 8000) {
            $this->_error(lang('message_too_long', 'gm'));
        }

        $character = $this->gm_model->getNameByGuid((int) $realm->getId(), (int) $ticket['guid']);

        if (!$character) {
            $this->_error(lang('character_not_found', 'gm'));
        }

        $realm->getEmulator()->sendMail($character, (string) $this->config->item('gm_answertitle'), $body);

        $this->dblogger->createGMLog('Ticket answer #' . (int) $id, (int) $ticket['guid'], Gm_model::TYPE_TICKET, (int) $realm->getId());

        $this->_success(lang('mail_sent', 'gm'));
    }

    /**
     * Close a ticket in the game.
     */
    public function close($realmId = false, $id = false): void
    {
        requirePermission('answer');

        $this->_requirePost();

        $realm = $this->_realm($realmId);

        if (!$realm || !$id || !is_numeric($id)) {
            $this->_error(lang('invalid', 'gm'));
        }

        $ticket = $this->gm_model->getTicket($realm, (int) $id);

        if (!$ticket) {
            $this->_error(lang('ticket_not_found', 'gm'));
        }

        if (!$this->gm_model->runCommand($realm, 'ticketclose', ['id' => (int) $id])) {
            $this->_error(lang('no_console', 'gm'));
        }

        $this->dblogger->createGMLog('Ticket closed #' . (int) $id, (int) $ticket['guid'], Gm_model::TYPE_TICKET, (int) $realm->getId());

        $this->_success(lang('ticket_closed', 'gm'));
    }

    /**
     * Move the character of a ticket to the unstuck position.
     */
    public function unstuck($realmId = false, $id = false): void
    {
        requirePermission('unstuck');

        $this->_requirePost();

        $realm = $this->_realm($realmId);

        if (!$realm || !$id || !is_numeric($id)) {
            $this->_error(lang('invalid', 'gm'));
        }

        $ticket = $this->gm_model->getTicket($realm, (int) $id);

        if (!$ticket) {
            $this->_error(lang('ticket_not_found', 'gm'));
        }

        $realmId  = (int) $realm->getId();
        $guid     = (int) $ticket['guid'];
        $name     = $this->gm_model->getNameByGuid($realmId, $guid);

        if (!$name) {
            $this->_error(lang('character_not_found', 'gm'));
        }

        // The character has to be offline, otherwise the position is
        // overwritten the moment it logs out again.
        if (!$this->gm_model->characterExists($guid, $realm->getCharacters()->getConnection(), $realmId)) {
            $this->_error(lang('must_be_offline', 'gm'));
        }

        $this->gm_model->setLocation(
            $this->config->item('gm_unstuck_position_x'),
            $this->config->item('gm_unstuck_position_y'),
            $this->config->item('gm_unstuck_position_z'),
            $this->config->item('gm_unstuck_orientation'),
            $this->config->item('gm_unstuck_map'),
            $guid,
            $realm->getCharacters()->getConnection(),
            $realmId
        );

        $this->dblogger->createGMLog('Unstuck ' . $name . ' (ticket #' . (int) $id . ')', $guid, Gm_model::TYPE_CHARACTER, $realmId);

        $this->_success(lang('teleported', 'gm'));
    }

    /**
     * Send an item to the character of a ticket.
     */
    public function sendItem($realmId = false, $id = false): void
    {
        requirePermission('sendItem');

        $this->_requirePost();

        if ($this->config->item('gm_disable_send_item')) {
            $this->_error(lang('send_item_disabled', 'gm'));
        }

        $realm = $this->_realm($realmId);

        if (!$realm || !$id || !is_numeric($id)) {
            $this->_error(lang('invalid', 'gm'));
        }

        $ticket = $this->gm_model->getTicket($realm, (int) $id);

        if (!$ticket) {
            $this->_error(lang('ticket_not_found', 'gm'));
        }

        $itemId = (int) $this->input->post('item');
        $count  = min(20, max(1, (int) $this->input->post('count')));

        if ($itemId <= 0) {
            $this->_error(lang('invalid_item', 'gm'));
        }

        $character = $this->gm_model->getNameByGuid((int) $realm->getId(), (int) $ticket['guid']);

        if (!$character) {
            $this->_error(lang('character_not_found', 'gm'));
        }

        $items = array_fill(0, $count, ['id' => $itemId]);

        $realm->getEmulator()->sendItems(
            $character,
            (string) $this->config->item('gm_senditemtitle'),
            (string) $this->config->item('gm_senditembody'),
            $items
        );

        $this->dblogger->createGMLog('Sent item ' . $itemId . ' x' . $count . ' (ticket #' . (int) $id . ')', (int) $ticket['guid'], Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('item_sent', 'gm'));
    }

    /**
     * Store the priority, the assignee and the internal note of a ticket.
     */
    public function meta($realmId = false, $id = false): void
    {
        requirePermission('ticketPriority');

        $this->_requirePost();

        $realm = $this->_realm($realmId);

        if (!$realm || !$id || !is_numeric($id)) {
            $this->_error(lang('invalid', 'gm'));
        }

        if (!$this->gm_model->tablesReady()) {
            $this->_error(lang('tables_missing', 'gm'));
        }

        $priority = (string) $this->input->post('priority');
        $assignee = (int) $this->input->post('assigned_to');

        if (!in_array($priority, Gm_model::PRIORITIES, true)) {
            $priority = 'normal';
        }

        // Only staff members may be assigned to a ticket
        if ($assignee > 0 && !$this->user->isStaff($assignee)) {
            $assignee = 0;
        }

        $saved = $this->gm_model->saveTicketMeta((int) $realm->getId(), (int) $id, [
            'priority'    => $priority,
            'assigned_to' => $assignee,
            'note'        => (string) $this->input->post('note'),
            'updated_by'  => (int) $this->user->getId(),
        ]);

        if (!$saved) {
            $this->_error(lang('save_failed', 'gm'));
        }

        $this->_success(lang('meta_saved', 'gm'), [
            'priority'    => $priority,
            'assigned_to' => $assignee,
            'assigned_to_me' => $assignee === (int) $this->user->getId(),
        ]);
    }

    /**
     * Assign a ticket to the current user (or release it again).
     */
    public function assign($realmId = false, $id = false): void
    {
        requirePermission('ticketPriority');

        $this->_requirePost();

        $realm = $this->_realm($realmId);

        if (!$realm || !$id || !is_numeric($id)) {
            $this->_error(lang('invalid', 'gm'));
        }

        $meta     = $this->gm_model->getTicketMeta((int) $realm->getId(), [(int) $id]);
        $current  = $meta[(int) $id] ?? [];
        $assignee = (int) ($current['assigned_to'] ?? 0);
        $me       = (int) $this->user->getId();

        // Clicking twice releases the ticket again
        $assignee = $assignee === $me ? 0 : $me;

        $this->gm_model->saveTicketMeta((int) $realm->getId(), (int) $id, [
            'priority'    => $current['priority'] ?? 'normal',
            'assigned_to' => $assignee,
            'note'        => $current['note'] ?? '',
            'updated_by'  => $me,
        ]);

        $this->_success($assignee ? lang('ticket_assigned', 'gm') : lang('ticket_released', 'gm'), [
            'assigned_to' => $assignee,
            'assignee_name' => $assignee ? $this->external_account_model->getUsername($assignee) : '',
        ]);
    }

    /**
     * Kick a character by name, used by the quick actions of the dashboard.
     */
    public function kick(): void
    {
        requirePermission('kick');

        $this->_requirePost();

        $realm = $this->_realm($this->input->post('realm'));

        if (!$realm) {
            $this->_error(lang('invalid', 'gm'));
        }

        $name = Gm_model::cleanName((string) $this->input->post('character'));

        if ($name === '') {
            $this->_error(lang('character_name_required', 'gm'));
        }

        $realmId = (int) $realm->getId();
        $guid    = $this->gm_model->getGuidByName($realm, $name);

        if (!$guid) {
            $this->_error(lang('character_not_found', 'gm'));
        }

        if (!$this->gm_model->runCommand($realm, 'kick', ['character' => $name])) {
            $this->_error(lang('no_console', 'gm'));
        }

        $this->dblogger->createGMLog('Kicked ' . $name, (int) $guid, Gm_model::TYPE_CHARACTER, $realmId);

        $this->_success(lang('character_has_been_kicked', 'gm'), ['name' => $name]);
    }

    /**
     * Ban an account by its name. Used by the dashboard and the ban list.
     */
    public function ban($username = ''): void
    {
        requirePermission('ban');

        $this->_requirePost();

        $username = trim((string) $username);

        if ($username === '') {
            $this->_error(lang('account_name_required', 'gm'));
        }

        $accountId = $this->external_account_model->getId($username);

        if (!$accountId) {
            $this->_error(lang('account_not_found', 'gm'));
        }

        $hours  = (int) $this->input->post('hours');
        $reason = Gm_model::cleanArgument((string) $this->input->post('reason'));

        if ($reason === '') {
            $reason = lang('no_reason', 'gm');
        }

        $connection = $this->external_account_model->getConnection();
        $bannedBy   = $this->user->getUsername();
        $existing   = $this->gm_model->getBan($connection, $accountId);

        // 0 hours means permanent. The emulators mark that with an unbandate
        // that lies before the bandate.
        $seconds = $hours > 0 ? $hours * 3600 : (time() * -1);

        if ($existing && (int) $existing['banCount'] > 0) {
            $this->gm_model->updateBan($connection, $accountId, $bannedBy, $reason, $seconds);
        } else {
            $this->gm_model->setBan($connection, $accountId, $bannedBy, $reason, $seconds);
        }

        $kicked = $this->_kickAccountEverywhere($accountId);

        $this->dblogger->createGMLog(
            'Banned account ' . $username . ' (' . ($hours > 0 ? $hours . 'h' : 'permanent') . ') - ' . $reason,
            $accountId,
            Gm_model::TYPE_ACCOUNT,
            1
        );

        $this->_success(lang('account_has_been_banned', 'gm'), ['kicked' => $kicked]);
    }

    /* ---------------------------------------------------------------------
     |  Helpers
     * ------------------------------------------------------------------ */

    /**
     * Kick every online character of an account, on every realm it plays on.
     */
    private function _kickAccountEverywhere(int $accountId): int
    {
        $kicked = 0;

        foreach ($this->realms->getRealms() as $realm) {
            if (!$this->gm_model->canUseConsole($realm)) {
                continue;
            }

            foreach ($this->gm_model->getCharactersByAccount((int) $realm->getId(), $accountId) as $character) {
                if (empty($character['online'])) {
                    continue;
                }

                $name = Gm_model::cleanName((string) $character['name']);

                if ($name !== '' && $this->gm_model->runCommand($realm, 'kick', ['character' => $name])) {
                    $kicked++;
                }
            }
        }

        return $kicked;
    }

    /**
     * The open tickets of a realm with everything the views need.
     *
     * @return array<int,array>
     */
    private function _ticketQueue(object $realm): array
    {
        $tickets = $this->gm_model->getTickets($realm);

        if (!$tickets) {
            return [];
        }

        $realmId = (int) $realm->getId();
        $meta    = $this->gm_model->getTicketMeta($realmId, array_map('intval', array_column($tickets, 'ticketId')));

        $assignees = [];

        foreach ($meta as $row) {
            if (!empty($row['assigned_to'])) {
                $assignees[] = (int) $row['assigned_to'];
            }
        }

        $names = [];

        foreach ($this->gm_model->getAccounts($assignees) as $id => $account) {
            $names[$id] = $account['username'];
        }

        $queue = [];

        foreach ($tickets as $ticket) {
            $ticketId = (int) $ticket['ticketId'];
            $waiting  = max(0, time() - (int) $ticket['createTime']);

            $character = $ticket['name'] ?: $this->gm_model->getNameByGuid($realmId, (int) $ticket['guid']);

            $ticket['realm_id']    = $realmId;
            $ticket['guid']        = (int) $ticket['guid'];
            $ticket['name']        = $character ?: '#' . (int) $ticket['guid'];
            $ticket['waiting']     = $waiting;
            $ticket['ago']         = $this->template->formatTime($waiting) . ' ' . lang('ago', 'gm');
            $ticket['message_short'] = character_limiter((string) $ticket['message'], 90);
            $ticket['age_class']   = $this->_ageClass($waiting);
            $ticket['priority']    = $meta[$ticketId]['priority'] ?? 'normal';
            $ticket['assigned_to'] = (int) ($meta[$ticketId]['assigned_to'] ?? 0);
            $ticket['assigned_name'] = $ticket['assigned_to'] ? ($names[$ticket['assigned_to']] ?? '') : '';
            $ticket['note']        = (string) ($meta[$ticketId]['note'] ?? '');

            $queue[] = $ticket;
        }

        return $queue;
    }

    /**
     * @param array<int,array> $queue
     */
    private function _filterTickets(array $queue, array $filters): array
    {
        $me = (int) $this->user->getId();

        return array_values(array_filter($queue, function (array $ticket) use ($filters, $me) {
            if ($filters['priority'] !== '' && $ticket['priority'] !== $filters['priority']) {
                return false;
            }

            switch ($filters['assigned']) {
                case 'me':
                    if ($ticket['assigned_to'] !== $me) {
                        return false;
                    }
                    break;
                case 'free':
                    if ($ticket['assigned_to'] !== 0) {
                        return false;
                    }
                    break;
                case 'taken':
                    if ($ticket['assigned_to'] === 0) {
                        return false;
                    }
                    break;
            }

            if ($filters['q'] !== '') {
                $haystack = $ticket['name'] . ' ' . $ticket['message'] . ' ' . $ticket['ticketId'];

                if (mb_stripos($haystack, $filters['q']) === false) {
                    return false;
                }
            }

            return true;
        }));
    }

    /**
     * CSS class of the waiting time, the queue is colour coded.
     */
    private function _ageClass(int $waiting): string
    {
        if ($waiting >= $this->urgentAge) {
            return 'age-urgent';
        }

        if ($waiting >= $this->highAge) {
            return 'age-high';
        }

        if ($waiting >= $this->warningAge) {
            return 'age-warning';
        }

        return 'age-ok';
    }

    private function _priorityWeight(string $priority): int
    {
        return ['urgent' => 4, 'high' => 3, 'normal' => 2, 'low' => 1][$priority] ?? 0;
    }

    /**
     * Realm out of the realm id of the URL, null when it does not exist.
     */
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
     * Make the strings that the JavaScript of this page uses available on the
     * client side.
     */
    /**
     * Hand the language strings of gm.js to the client
     */
    private function _passClientLang(): void
    {
        $this->gm_model->registerClientLang();
    }
}
