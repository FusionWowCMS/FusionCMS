<?php

use MX\MX_Controller;

/**
 * Game Master - players
 *
 * The player browser (search, filters, pagination), the character profile and
 * every tool that can be used on a character. All tools are POSTed to the same
 * endpoint so the JavaScript stays small; the endpoint checks the permission
 * of each action before it runs it.
 *
 * @property Gm_model $gm_model
 */
class Players extends MX_Controller
{
    /** Actions that need a remote console, with the placeholder they use */
    private const CONSOLE_ACTIONS = ['kick', 'mute', 'unmute', 'freeze', 'unfreeze', 'revive', 'summon', 'goto', 'teleport', 'level'];

    public function __construct()
    {
        parent::__construct();

        requirePermission('players');

        $this->load->helper('text');
        $this->load->model('gm_model');
        $this->load->config('gm_config');
    }

    /* ---------------------------------------------------------------------
     |  Player browser
     * ------------------------------------------------------------------ */

    public function index($realmId = 0): void
    {
        $this->_passClientLang();

        $this->template->setTitle(lang('players', 'gm'));

        $realmOptions = [];

        foreach ($this->realms->getRealms() as $realm) {
            $realmOptions[(int) $realm->getId()] = $realm->getName();
        }

        // The realm is part of the URL, the filter form sends it as a query
        // string, so both are accepted.
        $realmId = (int) $realmId ?: (int) $this->input->get('realm');

        if (!$realmId || !isset($realmOptions[$realmId])) {
            $realmId = (int) array_key_first($realmOptions);
        }

        $filters = [
            'q'         => trim((string) $this->input->get('q')),
            'online'    => $this->input->get('online') === null ? '' : (string) $this->input->get('online'),
            'min_level' => (int) $this->input->get('min_level'),
            'max_level' => (int) $this->input->get('max_level'),
            'class'     => (int) $this->input->get('class'),
            'order'     => (string) $this->input->get('order'),
        ];

        $perPage = max(10, (int) $this->config->item('gm_players_per_page'));
        $page    = max(1, (int) $this->input->get('page'));

        $total      = $this->gm_model->countCharacters($realmId, $filters);
        $characters = $this->gm_model->findCharacters($realmId, $filters, $perPage, ($page - 1) * $perPage);

        $accounts = $this->gm_model->getAccounts(array_column($characters, 'account'));

        foreach ($characters as $index => $character) {
            $characters[$index]['username'] = $accounts[(int) $character['account']]['username'] ?? ('#' . $character['account']);
        }

        $realm = $this->realms->getRealm($realmId);

        // Pagination links keep the filters of the current request
        $query = array_filter($filters, function ($value) {
            return $value !== '' && $value !== 0;
        });

        $pageUrl = function (int $target) use ($query, $realmId) {
            return $this->template->page_url . 'gm/players/' . $realmId . '?'
                . http_build_query($query + ['page' => $target]);
        };

        $data = [
            'url'          => $this->template->page_url,
            'nav_active'   => 'players',
            'page_prev'    => $pageUrl(max(1, $page - 1)),
            'page_next'    => $pageUrl($page + 1),
            'realm_id'     => $realmId,
            'realm_name'   => $realmOptions[$realmId],
            'realm_options' => $realmOptions,
            'has_console'  => $this->gm_model->canUseConsole($realm),
            'characters'   => $characters,
            'total'        => $total,
            'page'         => $page,
            'pages'        => max(1, (int) ceil($total / $perPage)),
            'per_page'     => $perPage,
            'filters'      => $filters,
            'classes'      => $this->realms->getClassList(),
            'online'       => (int) $realm->getOnline(),
            'can'          => $this->gm_model->permissionMap(),
            'max_level'    => (int) $this->config->item('gm_max_level'),
            'max_gold'     => (int) $this->config->item('gm_max_gold'),
            'mute_minutes' => (int) $this->config->item('gm_mute_default_minutes'),
            'mute_max'     => (int) $this->config->item('gm_mute_max_minutes'),
            'reasons'      => $this->gm_model->banReasons(),
            'ban_durations' => $this->gm_model->banDurations(),
            'csrf'         => $this->input->cookie('csrf_cookie_name'),
        ];

        $content = $this->template->loadPage('players.tpl', $data);
        $output  = $this->template->box(lang('gm_panel', 'gm'), $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /* ---------------------------------------------------------------------
     |  Character profile
     * ------------------------------------------------------------------ */

    public function view($realmId = 0, $guid = 0): void
    {
        $realm = $this->_realm($realmId);

        if (!$realm || !is_numeric($guid) || (int) $guid <= 0) {
            redirect($this->template->page_url . 'gm/players');
            return;
        }

        $guid      = (int) $guid;
        $realmId   = (int) $realm->getId();
        $character = $this->gm_model->getCharacter($realmId, $guid);

        if (!$character) {
            redirect($this->template->page_url . 'gm/players/' . $realmId);
            return;
        }

        $this->_passClientLang();

        $this->template->setTitle($character['name']);

        $accountId = (int) $character['account'];
        $accounts  = $this->gm_model->getAccounts([$accountId]);
        $account   = $accounts[$accountId] ?? [];

        $data = [
            'url'            => $this->template->page_url,
            'nav_active'     => 'players',
            'realm_id'       => $realmId,
            'realm_name'     => $realm->getName(),
            'character'      => $character,
            'class_name'     => $this->realms->getClass((int) $character['class']),
            'race_name'      => $this->realms->getRace((int) $character['race']),
            'faction'        => $this->realms->getFactionByRaceId((int) $character['race']),
            'zone_name'      => $this->realms->getZone((int) ($character['zone'] ?? 0)),
            'map_name'       => $this->realms->getMap((int) ($character['map'] ?? 0)),
            'guild'          => $this->gm_model->getGuildName($realmId, $guid),
            'account'        => $account,
            'account_id'     => $accountId,
            'account_rank'   => $accountId ? $this->external_account_model->getRank($accountId) : 0,
            'account_ban'    => $accountId ? $this->external_account_model->getBannedStatus($accountId) : false,
            'characters'     => $this->gm_model->getCharactersByAccount($realmId, $accountId),
            'notes'          => $this->gm_model->getCharacterNotes($realmId, $guid),
            'logs'           => $this->gm_model->getGmLogs(['realm' => $realmId, 'affected' => $guid, 'type' => Gm_model::TYPE_CHARACTER], 8),
            'has_console'    => $this->gm_model->canUseConsole($realm),
            'can'            => $this->gm_model->permissionMap(),
            'max_level'      => (int) $this->config->item('gm_max_level'),
            'max_gold'       => (int) $this->config->item('gm_max_gold'),
            'mute_minutes'   => (int) $this->config->item('gm_mute_default_minutes'),
            'mute_max'       => (int) $this->config->item('gm_mute_max_minutes'),
            'reasons'        => $this->gm_model->banReasons(),
            'ban_durations'  => $this->gm_model->banDurations(),
            'note_max'       => (int) $this->config->item('gm_note_max_length'),
            'tables_ready'   => $this->gm_model->tablesReady(),
            'csrf'           => $this->input->cookie('csrf_cookie_name'),
        ];

        $breadcrumb = '<a href="' . $this->template->page_url . 'gm/players/' . $realmId . '">'
            . lang('players', 'gm') . '</a> &rarr; ' . htmlspecialchars((string) $character['name']);

        $content = $this->template->loadPage('player.tpl', $data);
        $output  = $this->template->box($breadcrumb, $content);

        $this->template->view($output, 'modules/gm/css/gm.css', 'modules/gm/js/gm.js');
    }

    /* ---------------------------------------------------------------------
     |  Tools
     * ------------------------------------------------------------------ */

    /**
     * Every tool of the character profile. The action decides which
     * permission is needed, so it is checked after the request was read.
     */
    public function action(): void
    {
        $this->_requirePost();

        $action = (string) $this->input->post('action');
        $realm  = $this->_realm((int) $this->input->post('realm'));

        if (!$realm) {
            $this->_error(lang('invalid', 'gm'));
        }

        $realmId = (int) $realm->getId();
        $guid    = (int) $this->input->post('guid');
        $name    = Gm_model::cleanName((string) $this->input->post('name'));

        // The name is the only thing the console commands need, so make sure
        // it really belongs to the character that was opened.
        $character = $this->gm_model->getCharacter($realmId, $guid);

        if (!$character) {
            $this->_error(lang('character_not_found', 'gm'));
        }

        if ($name === '' || strcasecmp($name, (string) $character['name']) !== 0) {
            $name = (string) $character['name'];
        }

        $name = Gm_model::cleanName($name);

        if ($name === '') {
            $this->_error(lang('character_not_found', 'gm'));
        }

        // Everything except the database tools needs a working console
        if (in_array($action, self::CONSOLE_ACTIONS, true) && !$this->gm_model->canUseConsole($realm)) {
            $this->_error(lang('no_console', 'gm'));
        }

        switch ($action) {
            case 'kick':
                $this->_kick($realm, $name, $guid);
                break;

            case 'mute':
                $this->_mute($realm, $name, $guid, false);
                break;

            case 'unmute':
                $this->_mute($realm, $name, $guid, true);
                break;

            case 'freeze':
                $this->_freeze($realm, $name, $guid, false);
                break;

            case 'unfreeze':
                $this->_freeze($realm, $name, $guid, true);
                break;

            case 'revive':
                $this->_revive($realm, $name, $guid);
                break;

            case 'summon':
                $this->_summon($realm, $name, $guid);
                break;

            case 'goto':
                $this->_goto($realm, $character, $name);
                break;

            case 'teleport':
                $this->_teleport($realm, $name, $guid);
                break;

            case 'level':
                $this->_setLevel($realm, $name, $guid);
                break;

            case 'money':
                $this->_setMoney($realm, $character);
                break;

            case 'gold':
                $this->_sendGold($realm, $name, $guid);
                break;

            case 'mail':
                $this->_sendMail($realm, $name, $guid);
                break;

            case 'item':
                $this->_sendItem($realm, $name, $guid);
                break;

            case 'ban':
                $this->_banAccount($realm, $character);
                break;

            case 'unban':
                $this->_unbanAccount($realm, $character);
                break;

            default:
                $this->_error(lang('invalid_action', 'gm'));
        }
    }

    /**
     * Name and icon of an item, used by the item preview of the dialogs.
     */
    public function itemInfo(): void
    {
        $this->_requirePost();

        if (!hasPermission('sendItem') && !hasPermission('players')) {
            $this->_error(lang('permission_denied', 'error'));
        }

        $itemId  = (int) $this->input->post('item');
        $realmId = (int) $this->input->post('realm');

        if ($itemId <= 0 || $realmId <= 0) {
            $this->_error(lang('invalid_item', 'gm'));
        }

        $icon    = 'inv_misc_questionmark';
        $name    = '';
        $quality = 0;

        // Only the cache of the CMS is used here, a lookup at Wowhead would
        // block the dialog.
        try {
            $cached = $this->items->getItemFusionDB($itemId, $realmId, 'all', false);

            if (is_array($cached)) {
                $icon    = $cached['icon'] ?? $icon;
                $name    = (string) ($cached['name'] ?? '');
                $quality = (int) ($cached['Quality'] ?? 0);
            }
        } catch (Throwable $e) {
            // unknown item, the preview falls back to the question mark
        }

        die(json_encode([
            'success' => true,
            'item'    => $itemId,
            'name'    => $name !== '' ? $name : lang('unknown_item', 'gm'),
            'quality' => $quality,
            'icon'    => rtrim((string) $this->config->item('api_item_icons'), '/') . '/small/' . $icon . '.jpg',
        ]));
    }

    /**
     * Add or remove a private note about a character.
     */
    public function note(): void
    {
        $this->_requirePost();

        requirePermission('notes');

        $realmId = (int) $this->input->post('realm');
        $guid    = (int) $this->input->post('guid');
        $userId  = (int) $this->user->getId();

        if (!$this->gm_model->tablesReady()) {
            $this->_error(lang('tables_missing', 'gm'));
        }

        if (!$this->_realm($realmId) || $guid <= 0) {
            $this->_error(lang('invalid', 'gm'));
        }

        if ($this->input->post('delete')) {
            if (!$this->gm_model->deleteCharacterNote((int) $this->input->post('delete'), $userId)) {
                $this->_error(lang('note_not_yours', 'gm'));
            }

            $this->_success(lang('note_deleted', 'gm'));
        }

        $note = trim((string) $this->input->post('note'));

        if ($note === '') {
            $this->_error(lang('note_empty', 'gm'));
        }

        if (!$this->gm_model->addCharacterNote($realmId, $guid, $note, $userId)) {
            $this->_error(lang('save_failed', 'gm'));
        }

        $this->_success(lang('note_saved', 'gm'));
    }

    /* ---------------------------------------------------------------------
     |  Actions
     * ------------------------------------------------------------------ */

    private function _kick($realm, string $name, int $guid): void
    {
        requirePermission('kick');

        $this->gm_model->runCommand($realm, 'kick', ['character' => $name]);

        $this->dblogger->createGMLog('Kicked ' . $name, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('character_has_been_kicked', 'gm'));
    }

    private function _mute($realm, string $name, int $guid, bool $unmute): void
    {
        requirePermission('mute');

        if ($unmute) {
            $this->gm_model->runCommand($realm, 'unmute', ['character' => $name]);
            $this->dblogger->createGMLog('Unmuted ' . $name, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

            $this->_success(lang('character_unmuted', 'gm'));
        }

        $minutes = (int) $this->input->post('minutes') ?: (int) $this->config->item('gm_mute_default_minutes');
        $minutes = max(1, min((int) $this->config->item('gm_mute_max_minutes'), $minutes));
        $reason  = Gm_model::cleanArgument((string) $this->input->post('reason'));

        if ($reason === '') {
            $reason = lang('no_reason', 'gm');
        }

        $this->gm_model->runCommand($realm, 'mute', [
            'character' => $name,
            'minutes'   => $minutes,
            'reason'    => '"' . $reason . '"',
        ]);

        $this->dblogger->createGMLog('Muted ' . $name . ' for ' . $minutes . ' minute(s) - ' . $reason, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('character_muted', 'gm'), ['minutes' => $minutes]);
    }

    private function _freeze($realm, string $name, int $guid, bool $unfreeze): void
    {
        requirePermission('freeze');

        $this->gm_model->runCommand($realm, $unfreeze ? 'unfreeze' : 'freeze', ['character' => $name]);

        $this->dblogger->createGMLog(($unfreeze ? 'Unfroze ' : 'Froze ') . $name, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang($unfreeze ? 'character_unfrozen' : 'character_frozen', 'gm'));
    }

    private function _revive($realm, string $name, int $guid): void
    {
        requirePermission('revive');

        $this->gm_model->runCommand($realm, 'revive', ['character' => $name]);

        $this->dblogger->createGMLog('Revived ' . $name, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('character_revived', 'gm'));
    }

    private function _summon($realm, string $name, int $guid): void
    {
        requirePermission('summon');

        // Summoning only works while the player is online
        if (!$this->_isOnline($realm, $guid)) {
            $this->_error(lang('must_be_online', 'gm'));
        }

        $this->gm_model->runCommand($realm, 'summon', ['character' => $name]);

        $this->dblogger->createGMLog('Summoned ' . $name, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('character_summoned', 'gm'));
    }

    /**
     * Jump to the position of the character.
     */
    private function _goto($realm, array $character, string $name): void
    {
        requirePermission('summon');

        $x = $character['position_x'] ?? null;
        $y = $character['position_y'] ?? null;
        $z = $character['position_z'] ?? null;
        $map = $character['map'] ?? null;

        if ($x === null || $y === null || $z === null || $map === null) {
            $this->_error(lang('no_position', 'gm'));
        }

        $this->gm_model->runCommand($realm, 'goto', [
            'x' => round((float) $x, 2),
            'y' => round((float) $y, 2),
            'z' => round((float) $z, 2),
            'map' => (int) $map,
        ]);

        $this->dblogger->createGMLog('Jumped to ' . $name, (int) $character['guid'], Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('jumped_to_character', 'gm'));
    }

    private function _teleport($realm, string $name, int $guid): void
    {
        requirePermission('summon');

        $x   = round((float) $this->input->post('x'), 2);
        $y   = round((float) $this->input->post('y'), 2);
        $z   = round((float) $this->input->post('z'), 2);
        $map = (int) $this->input->post('map');

        if (!$x && !$y && !$z) {
            $this->_error(lang('invalid', 'gm'));
        }

        // Without a map id the character keeps its own map
        $map = $map > 0 ? $map : (int) ($this->gm_model->getCharacter((int) $realm->getId(), $guid)['map'] ?? 0);

        $this->gm_model->runCommand($realm, 'teleport', [
            'character' => $name,
            'x'         => $x,
            'y'         => $y,
            'z'         => $z,
            'map'       => $map,
        ]);

        $this->dblogger->createGMLog('Teleported ' . $name . ' to ' . $x . ' ' . $y . ' ' . $z . ' (map ' . $map . ')', $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('character_teleported', 'gm'));
    }

    private function _setLevel($realm, string $name, int $guid): void
    {
        requirePermission('setLevel');

        $level = (int) $this->input->post('level');
        $max   = max(1, (int) $this->config->item('gm_max_level'));

        if ($level < 1 || $level > $max) {
            $this->_error(str_replace('%s', (string) $max, lang('invalid_level', 'gm')));
        }

        $this->gm_model->runCommand($realm, 'level', ['character' => $name, 'level' => $level]);

        $this->dblogger->createGMLog('Set level of ' . $name . ' to ' . $level, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('level_changed', 'gm'), ['level' => $level]);
    }

    private function _setMoney($realm, array $character): void
    {
        requirePermission('setMoney');

        $gold  = (int) $this->input->post('gold');
        $max   = max(0, (int) $this->config->item('gm_max_gold'));
        $guid  = (int) $character['guid'];

        if ($gold < 0 || $gold > $max) {
            $this->_error(str_replace('%s', (string) $max, lang('invalid_gold', 'gm')));
        }

        // One gold coin is 10000 copper
        if (!$this->gm_model->setCharacterMoney((int) $realm->getId(), $guid, $gold * 10000)) {
            $this->_error(lang('save_failed', 'gm'));
        }

        $this->dblogger->createGMLog('Set gold of ' . $character['name'] . ' to ' . $gold, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('gold_changed', 'gm'), ['gold' => $gold]);
    }

    private function _sendGold($realm, string $name, int $guid): void
    {
        requirePermission('sendMail');

        $gold = (int) $this->input->post('gold');
        $max  = max(0, (int) $this->config->item('gm_max_gold'));

        if ($gold < 1 || $gold > $max) {
            $this->_error(str_replace('%s', (string) $max, lang('invalid_gold', 'gm')));
        }

        // Instead of overwriting the money of the character the gold is sent
        // by mail, so nothing of the player is lost.
        $realm->getEmulator()->sendMoney(
            $name,
            (string) $this->config->item('gm_goldmailtitle'),
            str_replace('%s', (string) $gold, lang('gold_mail_body', 'gm')),
            $gold * 10000
        );

        $this->dblogger->createGMLog('Sent ' . $gold . ' gold to ' . $name, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('gold_sent', 'gm'), ['gold' => $gold]);
    }

    private function _sendMail($realm, string $name, int $guid): void
    {
        requirePermission('sendMail');

        $subject = Gm_model::cleanArgument((string) $this->input->post('subject'), 120);
        $body    = trim((string) $this->input->post('body'));

        if ($subject === '' || $body === '') {
            $this->_error(lang('mail_incomplete', 'gm'));
        }

        if (strlen($body) >= 8000) {
            $this->_error(lang('message_too_long', 'gm'));
        }

        $realm->getEmulator()->sendMail($name, Gm_model::cleanArgument($subject), $body);

        $this->dblogger->createGMLog('Mail to ' . $name . ': ' . $subject, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('mail_sent', 'gm'));
    }

    private function _sendItem($realm, string $name, int $guid): void
    {
        requirePermission('sendItem');

        if ($this->config->item('gm_disable_send_item')) {
            $this->_error(lang('send_item_disabled', 'gm'));
        }

        $itemId = (int) $this->input->post('item');
        $count  = min(20, max(1, (int) $this->input->post('count')));

        if ($itemId <= 0) {
            $this->_error(lang('invalid_item', 'gm'));
        }

        $realm->getEmulator()->sendItems(
            $name,
            (string) $this->config->item('gm_senditemtitle'),
            (string) $this->config->item('gm_senditembody'),
            array_fill(0, $count, ['id' => $itemId])
        );

        $this->dblogger->createGMLog('Sent item ' . $itemId . ' x' . $count . ' to ' . $name, $guid, Gm_model::TYPE_CHARACTER, (int) $realm->getId());

        $this->_success(lang('item_sent', 'gm'));
    }

    /**
     * Ban the account of a character and kick everything that is online.
     */
    private function _banAccount($realm, array $character): void
    {
        requirePermission('ban');

        $accountId = (int) $character['account'];
        $username  = $this->external_account_model->getUsername($accountId);

        if (!$username || $username === 'Unknown') {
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

        // 0 hours means permanent: the emulators use the bandate for that
        $seconds = $hours > 0 ? $hours * 3600 : (time() * -1);

        if ($existing && (int) $existing['banCount'] > 0) {
            $this->gm_model->updateBan($connection, $accountId, $bannedBy, $reason, $seconds);
        } else {
            $this->gm_model->setBan($connection, $accountId, $bannedBy, $reason, $seconds);
        }

        $kicked = $this->_kickOnlineCharacters($realm, $accountId);

        $this->dblogger->createGMLog('Banned account ' . $username . ' (' . ($hours > 0 ? $hours . 'h' : 'permanent') . ') - ' . $reason, $accountId, Gm_model::TYPE_ACCOUNT, 1);

        $this->_success(lang('account_has_been_banned', 'gm'), [
            'account' => $username,
            'kicked'  => $kicked,
        ]);
    }

    private function _unbanAccount($realm, array $character): void
    {
        requirePermission('unban');

        $accountId = (int) $character['account'];

        $this->gm_model->setUnBanAccount($this->external_account_model->getConnection(), $accountId);

        $this->dblogger->createGMLog('Unbanned account ' . $this->external_account_model->getUsername($accountId), $accountId, Gm_model::TYPE_ACCOUNT, 1);

        $this->_success(lang('account_has_been_unbanned', 'gm'));
    }

    /* ---------------------------------------------------------------------
     |  Helpers
     * ------------------------------------------------------------------ */

    /**
     * Kick every online character of an account, a banned account should not
     * stay in the world until it logs out by itself.
     */
    private function _kickOnlineCharacters($realm, int $accountId): int
    {
        $kicked = 0;

        foreach ($this->gm_model->getCharactersByAccount((int) $realm->getId(), $accountId) as $character) {
            if (empty($character['online'])) {
                continue;
            }

            $name = Gm_model::cleanName((string) $character['name']);

            if ($name !== '' && $this->gm_model->runCommand($realm, 'kick', ['character' => $name])) {
                $kicked++;
            }
        }

        return $kicked;
    }

    private function _isOnline($realm, int $guid): bool
    {
        $character = $this->gm_model->getCharacter((int) $realm->getId(), $guid);

        return $character && !empty($character['online']);
    }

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
