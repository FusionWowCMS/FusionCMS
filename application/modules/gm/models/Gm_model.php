<?php

use CodeIgniter\Database\BaseConnection;

/**
 * Game Master - model
 *
 * The module talks to three different databases:
 *
 *  - the characters database of a realm (tickets, characters, bans),
 *  - the login/auth database (accounts),
 *  - the CMS database, for the data a realm database can not hold: the
 *    priority of a ticket, private notes about a character and the
 *    announcements that were already sent.
 *
 * Everything that needs the realm database goes through the emulator helper
 * functions (table(), column()) so the same code works on the emulators that
 * do not remap their columns.
 */
class Gm_model extends CI_Model
{
    /** Priorities a ticket can have */
    public const array PRIORITIES = ['low', 'normal', 'high', 'urgent'];

    /** Values of gm_log.type */
    public const TYPE_CHARACTER    = 'characters';
    public const TYPE_ACCOUNT      = 'account';
    public const TYPE_IP           = 'ip';
    public const TYPE_TICKET       = 'ticket';
    public const TYPE_ANNOUNCEMENT = 'announce';

    /** Connection of the realm that is currently being worked on */
    private BaseConnection $connection;

    /** Cached result of the module table check */
    private ?bool $tablesReady = null;

    /** Ticket meta rows of the current request, grouped by realm */
    private array $ticketMetaCache = [];

    public function __construct()
    {
        parent::__construct();

        $this->load->config('gm_config');
    }

    /* ---------------------------------------------------------------------
     |  Console
     * ------------------------------------------------------------------ */

    /**
     * Build a console command out of one of the templates of gm_config.php.
     * Returns null when the realm has no remote console or the template is
     * unknown.
     *
     * @param array<string,string> $replace Placeholder without the % signs
     */
    public function buildCommand(object $realm, string $key, array $replace = []): ?string
    {
        if (!$this->canUseConsole($realm)) {
            return null;
        }

        $template = $this->config->item('gm_' . $key . '_command');

        if (!$template) {
            return null;
        }

        foreach ($replace as $name => $value) {
            $template = str_replace('%' . $name . '%', (string) $value, $template);
        }

        return $template;
    }

    /**
     * Send one of the configured commands to a realm. The emulator layer
     * takes care of the blacklisted commands.
     *
     * @param array<string,string> $replace
     */
    public function runCommand(object $realm, string $key, array $replace = []): bool
    {
        $command = $this->buildCommand($realm, $key, $replace);

        if ($command === null) {
            return false;
        }

        $realm->getEmulator()->sendCommand($command);

        return true;
    }

    /**
     * Whether the realm accepts console commands at all.
     */
    public function canUseConsole(object $realm): bool
    {
        try {
            return (bool) $realm->getEmulator()->hasConsole();
        } catch (Throwable $e) {
            return false;
        }
    }

    /**
     * Arguments end up inside a console line. Everything that could break out
     * of that line (quotes, line breaks) is removed before it is sent.
     */
    public static function cleanArgument(string $value, int $maxLength = 255): string
    {
        $value = str_replace(['"', "\r", "\n", "\t"], ["'", ' ', ' ', ' '], $value);

        return trim(mb_substr($value, 0, $maxLength));
    }

    /**
     * A character name, reduced to the characters the game itself allows.
     */
    public static function cleanName(string $name): string
    {
        return preg_replace('/[^A-Za-z\x{00C0}-\x{024F}]/u', '', $name) ?? '';
    }

    /**
     * Durations offered by the ban dialogs, in hours => label.
     *
     * @return array<int,string>
     */
    public function banDurations(): array
    {
        $durations = [];

        foreach ((array) $this->config->item('gm_ban_presets') as $hours) {
            $hours = (int) $hours;

            if ($hours === 0) {
                $durations[0] = lang('permanent', 'gm');
            } elseif ($hours % 24 === 0) {
                $days = $hours / 24;
                $durations[$hours] = $days . ' ' . lang($days > 1 ? 'days' : 'day');
            } else {
                $durations[$hours] = $hours . ' ' . lang($hours > 1 ? 'hours' : 'hour');
            }
        }

        return $durations;
    }

    /**
     * Reasons offered by the ban dialogs, key => translated label.
     *
     * @return array<string,string>
     */
    public function banReasons(): array
    {
        $reasons = [];

        foreach ((array) $this->config->item('gm_ban_reasons') as $key) {
            $reasons[$key] = lang('ban_reason_' . $key, 'gm');
        }

        return $reasons;
    }

    /**
     * Quick answers of the ticket reply box.
     *
     * @return array<string,string>
     */
    public function cannedReplies(): array
    {
        $replies = [];

        foreach ((array) $this->config->item('gm_canned_responses') as $key) {
            $replies[$key] = lang('canned_' . $key, 'gm');
        }

        return $replies;
    }

    /**
     * Every permission of the module, so the views do not have to ask the
     * ACL over and over again.
     *
     * @return array<string,bool>
     */
    public function permissionMap(): array
    {
        $map = [];

        foreach ([
            'tickets', 'answer', 'unstuck', 'sendItem', 'sendMail', 'kick', 'ban', 'unban', 'players',
            'mute', 'freeze', 'summon', 'revive', 'setLevel', 'setMoney', 'notes', 'ticketPriority',
            'announce', 'history', 'exportHistory',
        ] as $permission) {
            $map[$permission] = hasPermission($permission);
        }

        return $map;
    }

    /* ---------------------------------------------------------------------
     |  Module tables
     * ------------------------------------------------------------------ */

    /**
     * Whether every table of the module exists.
     */
    public function tablesReady(): bool
    {
        if ($this->tablesReady === null) {
            try {
                $this->tablesReady = $this->db->tableExists('gm_ticket_meta')
                    && $this->db->tableExists('gm_character_notes')
                    && $this->db->tableExists('gm_announcements');
            } catch (Throwable $e) {
                $this->tablesReady = false;
            }
        }

        return $this->tablesReady;
    }

    /* ---------------------------------------------------------------------
     |  Helpers
     * ------------------------------------------------------------------ */

    /**
     * Name of a column inside one realm. Emulators without a column map
     * (mangos-zero, skyfire, ...) fall back to the name that was asked for.
     */
    private function col(int $realmId, string $table, string $name): string
    {
        $column = column($table, $name, false, $realmId);

        return $column ?: $name;
    }

    /**
     * Names of the ticket columns of a realm.
     *
     * @return array<string,string>
     */
    private function ticketColumns(int $realmId): array
    {
        return [
            'ticketId'   => $this->col($realmId, 'gm_tickets', 'ticketId'),
            'guid'       => $this->col($realmId, 'gm_tickets', 'guid'),
            'name'       => $this->col($realmId, 'gm_tickets', 'name'),
            'message'    => $this->col($realmId, 'gm_tickets', 'message'),
            'createTime' => $this->col($realmId, 'gm_tickets', 'createTime'),
            'completed'  => $this->col($realmId, 'gm_tickets', 'completed'),
            'closedBy'   => $this->col($realmId, 'gm_tickets', 'closedBy'),
        ];
    }

    /**
     * Turn logical column names into a select list that keeps the logical
     * names, whatever the emulator calls the column.
     *
     * @param array<string,string> $columns logical name => physical name
     */
    private function selectList(array $columns): string
    {
        $select = [];

        foreach ($columns as $logical => $physical) {
            $select[] = $physical === $logical ? $physical : $physical . ' AS ' . $logical;
        }

        return implode(', ', $select);
    }

    /**
     * Connection of a realm, connected on demand.
     */
    private function realmConnection(object $realm): BaseConnection
    {
        $realm->getCharacters()->connect();

        return $realm->getCharacters()->getConnection();
    }

    /**
     * Characters connection of a realm. The CMS database and the realm
     * databases are two different servers, so every character query has to
     * go through this one.
     */
    private function charactersConnection(int $realmId): ?BaseConnection
    {
        if (!$this->realmExists($realmId)) {
            return null;
        }

        try {
            return $this->realmConnection($this->realms->getRealm($realmId));
        } catch (Throwable $e) {
            log_message('error', 'GM panel: unable to reach realm #' . $realmId . ' - ' . $e->getMessage());
            return null;
        }
    }

    /* ---------------------------------------------------------------------
     |  Tickets
     * ------------------------------------------------------------------ */

    /**
     * All open tickets of a realm, oldest first - that is the order a queue
     * has to be worked off in.
     *
     * @param object $realm
     * @return bool|array
     */
    public function getTickets(object $realm): bool|array
    {
        if (!$realm) {
            return false;
        }

        $realmId = (int) $realm->getId();
        $columns = $this->ticketColumns($realmId);
        $this->connection = $this->realmConnection($realm);

        $builder = $this->connection->table(table('gm_tickets', $realmId))->select($this->selectList($columns));

        // Both the completed flag and closedBy exist on most emulators, a
        // ticket is only open while both of them are empty.
        if (column('gm_tickets', 'closedBy', $realmId)) {
            $builder->where("{$columns['closedBy']} = 0");
        }

        if (column('gm_tickets', 'completed', $realmId)) {
            $builder->where("{$columns['completed']} = 0");
        }

        $query = $builder->orderBy($columns['createTime'], 'ASC')->get();

        if ($this->connection->error() && $this->connection->error()['code'] > 0) {
            return false;
        }

        return $query->getNumRows() > 0 ? $query->getResultArray() : false;
    }

    /**
     * Number of open tickets of a realm.
     */
    public function countTickets(object $realm): int
    {
        $tickets = $this->getTickets($realm);

        return $tickets ? count($tickets) : 0;
    }

    /**
     * A single ticket of a realm.
     */
    public function getTicket(object $realm, bool|int $ticketId = false): bool|array
    {
        if (!$ticketId || !$realm) {
            return false;
        }

        $realmId = (int) $realm->getId();
        $columns = $this->ticketColumns($realmId);
        $this->connection = $this->realmConnection($realm);

        $query = $this->connection->table(table('gm_tickets', $realmId))
            ->select($this->selectList($columns))
            ->where($columns['ticketId'], $ticketId)
            ->get();

        if ($this->connection->error() && $this->connection->error()['code'] > 0) {
            return false;
        }

        if ($query->getNumRows() < 1) {
            return false;
        }

        $result = $query->getResultArray();

        return $result[0];
    }

    /**
     * Check whether a character exists and is offline.
     */
    public function characterExists(int $guid, object $realmConnection, int $realmId): bool
    {
        $query = $realmConnection->query(
            "SELECT COUNT(*) AS `total` FROM " . table('characters', $realmId)
            . " WHERE " . $this->col($realmId, 'characters', 'guid') . " = ?"
            . " AND " . $this->col($realmId, 'characters', 'online') . " = 0",
            [$guid]
        );

        if (!$query) {
            return false;
        }

        $result = $query->getResultArray();

        return $result && (int) $result[0]['total'] > 0;
    }

    /**
     * Move a character to the configured unstuck position.
     */
    public function setLocation($x, $y, $z, $o, $mapId, $characterGuid, $realmConnection, $realmId): void
    {
        $realmConnection->query(
            "UPDATE " . table('characters', $realmId) . " SET "
            . $this->col($realmId, 'characters', 'position_x') . " = ?, "
            . $this->col($realmId, 'characters', 'position_y') . " = ?, "
            . $this->col($realmId, 'characters', 'position_z') . " = ?, "
            . $this->col($realmId, 'characters', 'orientation') . " = ?, "
            . $this->col($realmId, 'characters', 'map') . " = ? WHERE "
            . $this->col($realmId, 'characters', 'guid') . " = ?",
            [$x, $y, $z, $o, $mapId, $characterGuid]
        );
    }

    /* ---------------------------------------------------------------------
     |  Ticket meta (priority, assignee, internal note)
     * ------------------------------------------------------------------ */

    /**
     * Priority, assignee and note of the given tickets, keyed by ticket id.
     *
     * @param int[] $ticketIds
     * @return array<int,array>
     */
    public function getTicketMeta(int $realmId, array $ticketIds): array
    {
        $ticketIds = array_values(array_unique(array_filter(array_map('intval', $ticketIds))));

        if (!$ticketIds || !$this->tablesReady()) {
            return [];
        }

        $missing = array_diff($ticketIds, array_keys($this->ticketMetaCache));

        if ($missing) {
            try {
                $rows = $this->db->table('gm_ticket_meta')
                    ->where('realm_id', $realmId)
                    ->whereIn('ticket_id', array_values($missing))
                    ->get()
                    ->getResultArray();

                foreach ($rows as $row) {
                    $this->ticketMetaCache[(int) $row['ticket_id']] = $row;
                }
            } catch (Throwable $e) {
                log_message('error', 'GM panel: unable to load the ticket meta - ' . $e->getMessage());
            }
        }

        $meta = [];

        foreach ($ticketIds as $ticketId) {
            $meta[$ticketId] = $this->ticketMetaCache[$ticketId] ?? [
                'priority'    => 'normal',
                'assigned_to' => 0,
                'note'        => '',
            ];
        }

        return $meta;
    }

    /**
     * Store the priority, the assignee and the note of one ticket.
     */
    public function saveTicketMeta(int $realmId, int $ticketId, array $data): bool
    {
        if (!$this->tablesReady() || $realmId <= 0 || $ticketId <= 0) {
            return false;
        }

        $priority = in_array($data['priority'] ?? '', self::PRIORITIES, true) ? $data['priority'] : 'normal';

        $row = [
            'priority'    => $priority,
            'assigned_to' => max(0, (int) ($data['assigned_to'] ?? 0)),
            'note'        => mb_substr((string) ($data['note'] ?? ''), 0, 2000),
            'updated_by'  => max(0, (int) ($data['updated_by'] ?? 0)),
            'updated_at'  => time(),
        ];

        try {
            $existing = $this->db->table('gm_ticket_meta')
                ->where('realm_id', $realmId)
                ->where('ticket_id', $ticketId)
                ->get()
                ->getRowArray();

            if ($existing) {
                $this->db->table('gm_ticket_meta')->where('id', (int) $existing['id'])->update($row);
            } else {
                $this->db->table('gm_ticket_meta')->insert($row + ['realm_id' => $realmId, 'ticket_id' => $ticketId]);
            }
        } catch (Throwable $e) {
            log_message('error', 'GM panel: unable to save the ticket meta - ' . $e->getMessage());
            return false;
        }

        unset($this->ticketMetaCache[$ticketId]);

        return true;
    }

    /**
     * How many open tickets wait for how long, plus the priority counters.
     * Used by the tiles of the dashboard.
     *
     * @param array<string,array> $ticketsPerRealm Open tickets, keyed by realm id
     * @return array<string,int>
     */
    public function summariseTickets(array $ticketsPerRealm): array
    {
        $summary = [
            'open'       => 0,
            'unassigned' => 0,
            'urgent'     => 0,
            'oldest'     => 0,
        ];

        foreach ($ticketsPerRealm as $realmId => $tickets) {
            foreach ($tickets as $ticket) {
                $summary['open']++;

                $age = time() - (int) $ticket['createTime'];

                if ($age > $summary['oldest']) {
                    $summary['oldest'] = $age;
                }

                $meta = $this->getTicketMeta((int) $realmId, [(int) $ticket['ticketId']])[(int) $ticket['ticketId']] ?? null;

                if (!$meta || empty($meta['assigned_to'])) {
                    $summary['unassigned']++;
                }

                if ($meta && $meta['priority'] === 'urgent') {
                    $summary['urgent']++;
                }
            }
        }

        return $summary;
    }

    /* ---------------------------------------------------------------------
     |  Characters
     * ------------------------------------------------------------------ */

    /**
     * Characters of a realm, with the filters of the player browser.
     *
     * Supported filters: q (name or guid), online, min_level, max_level,
     * class, race, order (name, level, online).
     *
     * @return array<int,array>
     */
    public function findCharacters(int $realmId, array $filters, int $limit = 25, int $offset = 0): array
    {
        $connection = $this->charactersConnection($realmId);

        if (!$connection) {
            return [];
        }

        try {
            $builder = $connection->table(table('characters', $realmId))
                ->select($this->characterColumns($realmId))
                ->limit($limit, max(0, $offset));

            $this->applyCharacterFilters($builder, $realmId, $filters);

            $order = $filters['order'] ?? 'level';

            switch ($order) {
                case 'name':
                    $builder->orderBy($this->col($realmId, 'characters', 'name'), 'ASC');
                    break;
                case 'online':
                    $builder->orderBy($this->col($realmId, 'characters', 'online'), 'DESC')
                        ->orderBy($this->col($realmId, 'characters', 'level'), 'DESC');
                    break;
                default:
                    $builder->orderBy($this->col($realmId, 'characters', 'level'), 'DESC')
                        ->orderBy($this->col($realmId, 'characters', 'name'), 'ASC');
            }

            return $builder->get()->getResultArray();
        } catch (Throwable $e) {
            log_message('error', 'GM panel: unable to search characters - ' . $e->getMessage());
            return [];
        }
    }

    /**
     * Number of characters the filters match, for the pagination.
     */
    public function countCharacters(int $realmId, array $filters): int
    {
        $connection = $this->charactersConnection($realmId);

        if (!$connection) {
            return 0;
        }

        try {
            $builder = $connection->table(table('characters', $realmId));

            $this->applyCharacterFilters($builder, $realmId, $filters);

            return (int) $builder->countAllResults();
        } catch (Throwable $e) {
            return 0;
        }
    }

    /**
     * Select list of the characters table, with the columns that not every
     * emulator has.
     */
    private function characterColumns(int $realmId): string
    {
        $columns = [];

        foreach (['guid', 'account', 'name', 'race', 'class', 'gender', 'level', 'zone', 'online', 'money', 'totalKills', 'totalHonorPoints', 'arenaPoints'] as $name) {
            $column = column('characters', $name, false, $realmId);

            if ($column) {
                $columns[$name] = $column;
            }
        }

        return $this->selectList($columns);
    }

    /**
     * Apply the player browser filters to a query builder.
     */
    private function applyCharacterFilters($builder, int $realmId, array $filters): void
    {
        $search = trim((string) ($filters['q'] ?? ''));

        if ($search !== '') {
            if (ctype_digit($search)) {
                $builder->groupStart()
                    ->where($this->col($realmId, 'characters', 'guid'), (int) $search)
                    ->orLike($this->col($realmId, 'characters', 'name'), $search, 'both')
                    ->groupEnd();
            } else {
                $builder->like($this->col($realmId, 'characters', 'name'), $search, 'both');
            }
        }

        if (($filters['online'] ?? '') !== '' && ($filters['online'] ?? null) !== null) {
            $builder->where($this->col($realmId, 'characters', 'online'), (int) $filters['online'] ? 1 : 0);
        }

        if (!empty($filters['min_level'])) {
            $builder->where($this->col($realmId, 'characters', 'level') . ' >=', (int) $filters['min_level']);
        }

        if (!empty($filters['max_level'])) {
            $builder->where($this->col($realmId, 'characters', 'level') . ' <=', (int) $filters['max_level']);
        }

        if (!empty($filters['class'])) {
            $builder->where($this->col($realmId, 'characters', 'class'), (int) $filters['class']);
        }

        if (!empty($filters['race'])) {
            $builder->where($this->col($realmId, 'characters', 'race'), (int) $filters['race']);
        }

        if (!empty($filters['account'])) {
            $builder->where($this->col($realmId, 'characters', 'account'), (int) $filters['account']);
        }
    }

    /**
     * Guid of a character that is looked up by its name, 0 when it is gone.
     */
    public function getGuidByName(object $realm, string $name): int
    {
        $realmId    = (int) $realm->getId();
        $connection = $this->charactersConnection($realmId);

        if (!$connection || $name === '') {
            return 0;
        }

        try {
            $row = $connection->table(table('characters', $realmId))
                ->select($this->col($realmId, 'characters', 'guid'))
                ->where($this->col($realmId, 'characters', 'name'), $name)
                ->get()
                ->getRowArray();
        } catch (Throwable $e) {
            return 0;
        }

        return $row ? (int) reset($row) : 0;
    }

    /**
     * Every row of one character.
     */
    public function getCharacter(int $realmId, int $guid): array|false
    {
        $connection = $this->charactersConnection($realmId);

        if (!$connection || $guid <= 0) {
            return false;
        }

        try {
            $row = $connection->table(table('characters', $realmId))
                ->where($this->col($realmId, 'characters', 'guid'), $guid)
                ->get()
                ->getRowArray();
        } catch (Throwable $e) {
            return false;
        }

        return $row ?: false;
    }

    /**
     * Characters of one account on one realm.
     *
     * @return array<int,array>
     */
    public function getCharactersByAccount(int $realmId, int $accountId): array
    {
        $connection = $this->charactersConnection($realmId);

        if (!$connection || $accountId <= 0) {
            return [];
        }

        try {
            return $connection->table(table('characters', $realmId))
                ->select($this->characterColumns($realmId))
                ->where($this->col($realmId, 'characters', 'account'), $accountId)
                ->orderBy($this->col($realmId, 'characters', 'level'), 'DESC')
                ->get()
                ->getResultArray();
        } catch (Throwable $e) {
            return [];
        }
    }

    /**
     * The guild a character belongs to, or an empty string.
     */
    public function getGuildName(int $realmId, int $guid): string
    {
        $connection = $this->charactersConnection($realmId);

        if (!$connection || $guid <= 0) {
            return '';
        }

        try {
            $row = $connection->table(table('guild_member', $realmId))
                ->select('guildid')
                ->where($this->col($realmId, 'guild_member', 'guid'), $guid)
                ->get()
                ->getRowArray();

            if (!$row) {
                return '';
            }

            $guild = $connection->table(table('guild', $realmId))
                ->select('name')
                ->where($this->col($realmId, 'guild', 'guildid'), (int) $row['guildid'])
                ->get()
                ->getRowArray();

            return $guild ? (string) $guild['name'] : '';
        } catch (Throwable $e) {
            return '';
        }
    }

    /**
     * Overwrite the gold of a character (counted in copper, like the game).
     */
    public function setCharacterMoney(int $realmId, int $guid, int $copper): bool
    {
        $connection = $this->charactersConnection($realmId);

        if (!$connection || $guid <= 0) {
            return false;
        }

        try {
            return (bool) $connection->table(table('characters', $realmId))
                ->where($this->col($realmId, 'characters', 'guid'), $guid)
                ->update([$this->col($realmId, 'characters', 'money') => max(0, $copper)]);
        } catch (Throwable $e) {
            log_message('error', 'GM panel: unable to set the character money - ' . $e->getMessage());
            return false;
        }
    }

    /**
     * Usernames of several accounts at once, keyed by account id.
     *
     * @param int[] $accountIds
     * @return array<int,array>
     */
    public function getAccounts(array $accountIds): array
    {
        $accountIds = array_values(array_unique(array_filter(array_map('intval', $accountIds))));

        if (!$accountIds) {
            return [];
        }

        try {
            $rows = $this->external_account_model->getConnection()
                ->table(table('account'))
                ->select(implode(', ', array_filter([
                    column('account', 'id', true),
                    column('account', 'username', true),
                    column('account', 'email', true),
                    column('account', 'last_ip', true),
                    column('account', 'last_login', true),
                    column('account', 'joindate', true),
                ])))
                ->whereIn(column('account', 'id'), $accountIds)
                ->get()
                ->getResultArray();
        } catch (Throwable $e) {
            log_message('error', 'GM panel: unable to load the accounts - ' . $e->getMessage());
            return [];
        }

        $accounts = [];

        foreach ($rows as $row) {
            $accounts[(int) $row['id']] = $row;
        }

        return $accounts;
    }

    /* ---------------------------------------------------------------------
     |  Private notes about a character
     * ------------------------------------------------------------------ */

    /**
     * @return array<int,array>
     */
    public function getCharacterNotes(int $realmId, int $guid): array
    {
        if (!$this->tablesReady()) {
            return [];
        }

        try {
            return $this->db->table('gm_character_notes')
                ->where('realm_id', $realmId)
                ->where('guid', $guid)
                ->orderBy('created_at', 'DESC')
                ->get()
                ->getResultArray();
        } catch (Throwable $e) {
            return [];
        }
    }

    public function addCharacterNote(int $realmId, int $guid, string $note, int $userId): bool
    {
        if (!$this->tablesReady() || $note === '') {
            return false;
        }

        try {
            $this->db->table('gm_character_notes')->insert([
                'realm_id'   => $realmId,
                'guid'       => $guid,
                'note'       => mb_substr($note, 0, (int) $this->config->item('gm_note_max_length')),
                'created_by' => $userId,
                'created_at' => time(),
            ]);
        } catch (Throwable $e) {
            return false;
        }

        return true;
    }

    public function deleteCharacterNote(int $id, int $userId): bool
    {
        if (!$this->tablesReady()) {
            return false;
        }

        try {
            $note = $this->db->table('gm_character_notes')->where('id', $id)->get()->getRowArray();

            // Everybody may remove their own note, the notes of the others
            // stay untouched.
            if (!$note || (int) $note['created_by'] !== $userId) {
                return false;
            }

            return (bool) $this->db->table('gm_character_notes')->where('id', $id)->delete();
        } catch (Throwable $e) {
            return false;
        }
    }

    /* ---------------------------------------------------------------------
     |  Account bans
     * ------------------------------------------------------------------ */

    public function getBan($realmConnection, $accountId)
    {
        if (!$realmConnection || !$accountId) {
            return false;
        }

        $query = $realmConnection->query("SELECT COUNT(*) banCount FROM " . table('account_banned') . " WHERE " . column('account_banned', 'id') . " = ?", [$accountId]);

        if ($query->getNumRows() > 0) {
            $result = $query->getResultArray();

            return $result[0];
        }

        return false;
    }

    public function setBan($realmConnection, $accountId, $bannedBy, $banReason, $banTimeInDays)
    {
        if ($realmConnection && $accountId && $bannedBy && $banReason) {
            if (column('account_banned', 'banreason') && column('account_banned', 'bandate')) {
                $realmConnection->query(
                    "INSERT INTO " . table('account_banned') . " (`" . column('account_banned', 'id') . "`, `" . column('account_banned', 'bandate')
                    . "`, `" . column('account_banned', 'unbandate') . "`, `" . column('account_banned', 'bannedby') . "`, `" . column('account_banned', 'banreason')
                    . "`, `" . column('account_banned', 'active') . "`) VALUES (?, ?, ?, ?, ?, 1)",
                    [$accountId, time(), time() + $banTimeInDays, $bannedBy, $banReason]
                );
            } elseif (column('account_banned', 'banreason') && !column('account_banned', 'bandate')) {
                $realmConnection->query(
                    "INSERT INTO " . table('account_banned') . " (`" . column('account_banned', 'id') . "`, `" . column('account_banned', 'banreason')
                    . "`, `" . column('account_banned', 'active') . "`) VALUES (?, ?, 1)",
                    [$accountId, $banReason]
                );
            } else {
                $realmConnection->query(
                    "INSERT INTO " . table('account_banned') . " (`" . column('account_banned', 'id') . "`, `" . column('account_banned', 'active') . "`) VALUES (?, 1)",
                    [$accountId]
                );
            }
        }

        return false;
    }

    public function updateBan($realmConnection, $accountId, $bannedBy, $banReason, $banTimeInDays)
    {
        if ($realmConnection && $accountId && $bannedBy && $banReason) {
            if (column('account_banned', 'banreason') && column('account_banned', 'bandate')) {
                $realmConnection->query(
                    "UPDATE " . table('account_banned') . " SET " . column('account_banned', 'bandate') . " = ?, " . column('account_banned', 'unbandate')
                    . " = ?, " . column('account_banned', 'bannedby') . " = ?, " . column('account_banned', 'banreason') . " = ?, "
                    . column('account_banned', 'active') . " = 1 WHERE " . column('account_banned', 'id') . " = ?",
                    [time(), time() + $banTimeInDays, $bannedBy, $banReason, $accountId]
                );
            } elseif (column('account_banned', 'banreason') && !column('account_banned', 'bandate')) {
                $realmConnection->query(
                    "UPDATE " . table('account_banned') . " SET " . column('account_banned', 'banreason') . " = ?, " . column('account_banned', 'active')
                    . " = 1 WHERE " . column('account_banned', 'id') . " = ?",
                    [$banReason, $accountId]
                );
            } else {
                $realmConnection->query(
                    "UPDATE " . table('account_banned') . " SET " . column('account_banned', 'active') . " = 1 WHERE " . column('account_banned', 'id') . " = ?",
                    [$accountId]
                );
            }
        }

        return false;
    }

    /**
     * Banned accounts, active or expired.
     *
     * @return array<int,array>
     */
    public function getAccountsBan($realmConnection, $status): array
    {
        $query = $realmConnection->query(
            "SELECT " . column('account_banned', 'id') . " AS id, " . column('account_banned', 'bandate') . " AS bandate, "
            . column('account_banned', 'unbandate') . " AS unbandate, " . column('account_banned', 'bannedby') . " AS bannedby, "
            . column('account_banned', 'banreason') . " AS banreason, " . column('account_banned', 'active') . " AS active FROM "
            . table('account_banned')
            . (column('account_banned', 'active') ? " WHERE " . column('account_banned', 'active') . " = ?" : ""),
            column('account_banned', 'active') ? [$status] : []
        );

        return $query->getNumRows() > 0 ? $query->getResultArray() : [];
    }

    /**
     * Active bans of an account, used before a new ban is written so an old
     * ban can be extended instead of stacked.
     */
    public function isAccountBanned($realmConnection, int $accountId): bool
    {
        $query = $realmConnection->query(
            "SELECT COUNT(*) AS `total` FROM " . table('account_banned') . " WHERE " . column('account_banned', 'id') . " = ? AND "
            . column('account_banned', 'active') . " = 1 AND (" . column('account_banned', 'unbandate') . " > ? OR "
            . column('account_banned', 'unbandate') . " = " . column('account_banned', 'bandate') . ")",
            [$accountId, time()]
        );

        $row = $query->getResultArray();

        return $row && (int) $row[0]['total'] > 0;
    }

    public function setUnBanAccount($realmConnection, $accountId)
    {
        if ($realmConnection && $accountId) {
            $realmConnection->query(
                "UPDATE " . table('account_banned') . " SET " . column('account_banned', 'active') . " = 0 WHERE "
                . column('account_banned', 'id') . " = ?",
                [$accountId]
            );
        }

        return false;
    }

    /* ---------------------------------------------------------------------
     |  IP bans
     * ------------------------------------------------------------------ */

    /**
     * @return array<int,array>
     */
    public function getIPsBan($realmConnection): array
    {
        if (!$realmConnection) {
            return [];
        }

        $order = column('ip_banned', 'bandate') ? " ORDER BY " . column('ip_banned', 'bandate') . " DESC" : '';

        $query = $realmConnection->query(
            "SELECT " . column('ip_banned', 'ip') . " AS ip, " . column('ip_banned', 'bandate') . " AS bandate, "
            . column('ip_banned', 'unbandate') . " AS unbandate, " . column('ip_banned', 'bannedby') . " AS bannedby, "
            . column('ip_banned', 'banreason') . " AS banreason FROM " . table('ip_banned') . $order
        );

        return $query->getNumRows() > 0 ? $query->getResultArray() : [];
    }

    public function setBanIP($realmConnection, $ip, $bannedBy, $banReason, $banDay)
    {
        if ($realmConnection && $ip && $bannedBy && $banReason) {
            if (column('ip_banned', 'banreason') && column('ip_banned', 'bandate')) {
                $realmConnection->query(
                    "INSERT INTO " . table('ip_banned') . " (`" . column('ip_banned', 'ip') . "`, `" . column('ip_banned', 'bandate')
                    . "`, `" . column('ip_banned', 'unbandate') . "`, `" . column('ip_banned', 'bannedby') . "`, `" . column('ip_banned', 'banreason')
                    . "`) VALUES (?, ?, ?, ?, ?)",
                    [$ip, time(), time() + ($banDay * 3600), $bannedBy, $banReason]
                );
            } elseif (column('ip_banned', 'banreason') && !column('ip_banned', 'bandate')) {
                $realmConnection->query(
                    "INSERT INTO " . table('ip_banned') . " (`" . column('ip_banned', 'ip') . "`, `" . column('ip_banned', 'banreason') . "`) VALUES (?, ?)",
                    [$ip, $banReason]
                );
            } else {
                $realmConnection->query(
                    "INSERT INTO " . table('ip_banned') . " (`" . column('ip_banned', 'ip') . "`) VALUES (?)",
                    [$ip]
                );
            }
        }

        return false;
    }

    public function setUnBanIP($realmConnection, $ip)
    {
        if ($realmConnection && $ip) {
            $realmConnection->query(
                "DELETE FROM " . table('ip_banned') . " WHERE " . column('ip_banned', 'ip') . " = ?",
                [$ip]
            );
        }

        return false;
    }

    /* ---------------------------------------------------------------------
     |  GM activity log
     * ------------------------------------------------------------------ */

    /**
     * GM log rows, filtered and paginated.
     *
     * Supported filters: q (action or affected), type, gm, realm, from, to.
     *
     * @return array<int,array>
     */
    public function getGmLogs(array $filters = [], int $limit = 50, int $offset = 0): array
    {
        try {
            $builder = $this->db->table('gm_log')->select('*');

            $this->applyLogFilters($builder, $filters);

            $rows = $builder->orderBy('time', 'DESC')->limit($limit, max(0, $offset))->get()->getResultArray();
        } catch (Throwable $e) {
            log_message('error', 'GM panel: unable to load the GM log - ' . $e->getMessage());
            return [];
        }

        return $this->enrichLogs($rows);
    }

    /**
     * Number of log rows the filters match.
     */
    public function countGmLogs(array $filters = []): int
    {
        try {
            $builder = $this->db->table('gm_log');

            $this->applyLogFilters($builder, $filters);

            return (int) $builder->countAllResults();
        } catch (Throwable $e) {
            return 0;
        }
    }

    private function applyLogFilters($builder, array $filters): void
    {
        if (!empty($filters['type'])) {
            $builder->where('type', $filters['type']);
        }

        if (!empty($filters['gm'])) {
            $builder->where('gm_id', (int) $filters['gm']);
        }

        if (!empty($filters['realm'])) {
            $builder->where('realm', (int) $filters['realm']);
        }

        if (!empty($filters['affected'])) {
            $builder->where('affected', (string) $filters['affected']);
        }

        if (!empty($filters['from'])) {
            $builder->where('time >=', (int) $filters['from']);
        }

        if (!empty($filters['to'])) {
            $builder->where('time <=', (int) $filters['to']);
        }

        if (!empty($filters['q'])) {
            $search = trim((string) $filters['q']);

            $builder->groupStart()
                ->like('action', $search, 'both')
                ->orLike('affected', $search, 'both')
                ->groupEnd();
        }
    }

    /**
     * Add the character name and the GM name to a set of log rows.
     *
     * @param array<int,array> $rows
     * @return array<int,array>
     */
    private function enrichLogs(array $rows): array
    {
        if (!$rows) {
            return [];
        }

        // Names of the GMs, one query for all of them
        $gmIds = array_filter(array_column($rows, 'gm_id'));
        $gmNames = [];

        foreach ($this->getAccounts($gmIds) as $id => $account) {
            $gmNames[$id] = $account['username'] ?? ('#' . $id);
        }

        // Character names, grouped by realm
        $charactersByRealm = [];

        foreach ($rows as $index => $row) {
            if ($row['type'] !== self::TYPE_CHARACTER) {
                continue;
            }

            $charactersByRealm[(int) $row['realm']][] = (int) $row['affected'];
        }

        $charNames = [];

        foreach ($charactersByRealm as $realmId => $guids) {
            foreach (array_unique($guids) as $guid) {
                $charNames[$realmId . '|' . $guid] = $this->getNameByGuid((int) $realmId, (int) $guid);
            }
        }

        foreach ($rows as $index => $row) {
            $rows[$index]['gmName'] = $gmNames[(int) $row['gm_id']] ?? '';

            $rows[$index]['charName'] = $row['type'] === self::TYPE_CHARACTER
                ? ($charNames[(int) $row['realm'] . '|' . (int) $row['affected']] ?: lang('character_not_found', 'gm'))
                : '';
        }

        return $rows;
    }

    /**
     * Character name inside one realm, an empty string when it is gone.
     */
    public function getNameByGuid(int $realmId, int $guid): string
    {
        $connection = $this->charactersConnection($realmId);

        if (!$connection || $guid <= 0) {
            return '';
        }

        try {
            $row = $connection->table(table('characters', $realmId))
                ->select($this->col($realmId, 'characters', 'name'))
                ->where($this->col($realmId, 'characters', 'guid'), $guid)
                ->get()
                ->getRowArray();
        } catch (Throwable $e) {
            return '';
        }

        return $row ? (string) reset($row) : '';
    }

    /**
     * The last GM actions, for the dashboard feed.
     *
     * @return array<int,array>
     */
    public function getRecentGmLogs(int $limit = 8): array
    {
        return $this->getGmLogs([], $limit, 0);
    }

    /* ---------------------------------------------------------------------
     |  Announcements
     * ------------------------------------------------------------------ */

    public function logAnnouncement(int $realmId, string $message, int $userId): void
    {
        if (!$this->tablesReady()) {
            return;
        }

        try {
            $this->db->table('gm_announcements')->insert([
                'realm_id' => $realmId,
                'message'  => $message,
                'sent_by'  => $userId,
                'sent_at'  => time(),
            ]);
        } catch (Throwable $e) {
            log_message('error', 'GM panel: unable to store the announcement - ' . $e->getMessage());
        }
    }

    /**
     * @return array<int,array>
     */
    public function getAnnouncements(int $limit = 20): array
    {
        if (!$this->tablesReady()) {
            return [];
        }

        try {
            return $this->db->table('gm_announcements')
                ->orderBy('sent_at', 'DESC')
                ->limit($limit)
                ->get()
                ->getResultArray();
        } catch (Throwable $e) {
            return [];
        }
    }

    /* ---------------------------------------------------------------------
     |  Counters
     * ------------------------------------------------------------------ */

    /**
     * Number of accounts that are banned right now.
     */
    public function countActiveAccountBans(): int
    {
        try {
            return (int) $this->external_account_model->getConnection()
                ->table(table('account_banned'))
                ->where(column('account_banned', 'active'), 1)
                ->countAllResults();
        } catch (Throwable $e) {
            return 0;
        }
    }

    /**
     * Number of banned IP addresses.
     */
    public function countBannedIps(): int
    {
        try {
            return (int) $this->external_account_model->getConnection()
                ->table(table('ip_banned'))
                ->countAllResults();
        } catch (Throwable $e) {
            return 0;
        }
    }

    /* ---------------------------------------------------------------------
     |  Client side strings
     * ------------------------------------------------------------------ */

    /**
     * Register the language strings that gm.js needs.
     *
     * The client side lang() helper only knows the strings the controller
     * forwarded, so every key used by the scripts is listed here once instead
     * of in each controller.
     */
    public function registerClientLang(): void
    {
        $keys = [
            // Shared
            'js_yes', 'js_cancel', 'js_close', 'js_save', 'js_saved', 'js_send', 'js_loading',
            'js_error', 'js_request_failed', 'js_realm', 'js_character', 'js_account', 'js_reason',
            'js_select_realm',

            // Dashboard
            'js_canned',

            // Tickets
            'js_answer_title', 'js_answer_hint', 'js_confirm_close_title', 'js_confirm_close_text',
            'js_unstuck_title', 'js_unstuck_text',

            // Bans
            'js_ban_title', 'js_ban_duration', 'js_ban_confirm', 'js_ban_reason_hint',
            'js_ban_ip_title', 'js_ip', 'js_unban', 'js_unban_title', 'js_unban_text',
            'js_unban_ip_title', 'js_unban_ip_text',

            // Character tools
            'js_kick_title', 'js_kick_text', 'js_kick_confirm', 'js_mute_title', 'js_mute_confirm',
            'js_mute_minutes', 'js_unmute_title', 'js_unmute_text', 'js_freeze_title',
            'js_freeze_text', 'js_unfreeze_title', 'js_unfreeze_text', 'js_revive_title',
            'js_revive_text', 'js_summon_title', 'js_summon_text', 'js_goto_title', 'js_goto_text',
            'js_teleport_title', 'js_teleport_text', 'js_teleport_confirm', 'js_map',
            'js_level_title', 'js_level_text', 'js_level_hint', 'js_money_title', 'js_money_text',
            'js_money_hint', 'js_mail_title', 'js_mail_subject', 'js_mail_body', 'js_mail_hint',
            'js_item_title', 'js_item_id', 'js_item_count', 'js_item_preview',

            // Staff notes
            'js_note_title', 'js_note_delete', 'js_note_empty',

            // Announcements
            'js_announce_title', 'js_announce_text', 'js_announce_confirm', 'js_announce_empty',
        ];

        foreach ($keys as $key) {
            clientLang($key, 'gm');
        }
    }

    /**
     * A realm exists and its characters database can be reached.
     */
    private function realmExists(int $realmId): bool
    {
        try {
            return $realmId > 0 && $this->realms->realmExists($realmId);
        } catch (Throwable $e) {
            return false;
        }
    }
}
