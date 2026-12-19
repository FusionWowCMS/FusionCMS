{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm">

    <div class="gm-tiles">
        <div class="gm-tile">
            <span class="gm-tile-icon gm-tile-icon-tickets"><i class="fa-solid fa-ticket"></i></span>
            <div class="gm-tile-body">
                <span class="gm-tile-label">{lang("stat_open_tickets", "gm")}</span>
                <span class="gm-tile-value">{$summary.open}</span>
                <span class="gm-tile-hint">{lang("stat_unassigned", "gm")}: <b>{$summary.unassigned}</b></span>
            </div>
        </div>

        <div class="gm-tile">
            <span class="gm-tile-icon gm-tile-icon-urgent"><i class="fa-solid fa-fire"></i></span>
            <div class="gm-tile-body">
                <span class="gm-tile-label">{lang("ticket_urgent", "gm")}</span>
                <span class="gm-tile-value">{$summary.urgent}</span>
                <span class="gm-tile-hint">
                    {lang("stat_oldest", "gm")}:
                    <b>{if $summary.oldest > 0}{$CI->template->formatTime($summary.oldest)}{else}-{/if}</b>
                </span>
            </div>
        </div>

        <div class="gm-tile">
            <span class="gm-tile-icon gm-tile-icon-online"><i class="fa-solid fa-users"></i></span>
            <div class="gm-tile-body">
                <span class="gm-tile-label">{lang("stat_online", "gm")}</span>
                <span class="gm-tile-value">{$online_total|number_format}</span>
                <span class="gm-tile-hint">{lang("stat_online_hint", "gm")}</span>
            </div>
        </div>

        <div class="gm-tile">
            <span class="gm-tile-icon gm-tile-icon-ban"><i class="fa-solid fa-user-lock"></i></span>
            <div class="gm-tile-body">
                <span class="gm-tile-label">{lang("stat_banned_accounts", "gm")}</span>
                <span class="gm-tile-value">{$banned_accounts|number_format}</span>
                {if $can.ban || $can.unban}
                    <span class="gm-tile-hint">
                        <a href="{$url}gm/account_banned">{lang("banned_account_list", "gm")}</a>
                    </span>
                {/if}
            </div>
        </div>

        <div class="gm-tile">
            <span class="gm-tile-icon gm-tile-icon-ip"><i class="fa-solid fa-network-wired"></i></span>
            <div class="gm-tile-body">
                <span class="gm-tile-label">{lang("stat_banned_ips", "gm")}</span>
                <span class="gm-tile-value">{$banned_ips|number_format}</span>
                {if $can.ban || $can.unban}
                    <span class="gm-tile-hint">
                        <a href="{$url}gm/ip_banned">{lang("banned_ip_list", "gm")}</a>
                    </span>
                {/if}
            </div>
        </div>
    </div>

    <div class="gm-grid">
        <div class="gm-col gm-col-main">
            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-ticket"></i> {lang("ticket_queue", "gm")}</span>
                    {if $can.tickets}
                        <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/tickets">
                            {lang("view_all", "gm")} <i class="fa-solid fa-arrow-right"></i>
                        </a>
                    {/if}
                </header>

                {if $queue}
                    <div class="gm-table-wrap">
                        <table class="gm-table">
                            <thead>
                                <tr>
                                    <th>{lang("ticket", "gm")}</th>
                                    <th>{lang("realm", "gm")}</th>
                                    <th>{lang("character", "gm")}</th>
                                    <th>{lang("waiting", "gm")}</th>
                                    <th>{lang("priority", "gm")}</th>
                                    <th>{lang("message", "gm")}</th>
                                </tr>
                            </thead>
                            <tbody>
                                {foreach from=$queue item=ticket}
                                    {assign var="priorityKey" value="priority_`$ticket.priority`"}
                                    <tr>
                                        <td>
                                            {if $can.tickets}
                                                <a href="{$url}gm/tickets/{$ticket.realm_id}#ticket-{$ticket.ticketId}">#{$ticket.ticketId}</a>
                                            {else}
                                                #{$ticket.ticketId}
                                            {/if}
                                        </td>
                                        <td class="gm-muted">{$ticket.realm_name|escape}</td>
                                        <td><span class="gm-player">{$ticket.name|escape}</span></td>
                                        <td><span class="gm-age {$ticket.age_class}">{$ticket.ago}</span></td>
                                        <td><span class="gm-badge gm-badge-{$ticket.priority}">{lang($priorityKey, "gm")}</span></td>
                                        <td class="gm-muted gm-quote">{$ticket.message_short|escape}</td>
                                    </tr>
                                {/foreach}
                            </tbody>
                        </table>
                    </div>
                {else}
                    <div class="gm-empty">
                        <i class="fa-solid fa-mug-hot"></i>
                        <span>{lang("no_tickets", "gm")}</span>
                    </div>
                {/if}
            </div>

            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-server"></i> {lang("realm_status", "gm")}</span>
                </header>

                <div class="gm-realms">
                    {foreach from=$realms item=realm}
                        <div class="gm-realm">
                            <div class="gm-realm-head">
                                <span class="gm-realm-name">{$realm.name|escape}</span>
                                <span class="gm-realm-state {if $realm.hasConsole}on{else}off{/if}">
                                    {if $realm.hasConsole}{lang("console_on", "gm")}{else}{lang("console_off", "gm")}{/if}
                                </span>
                            </div>

                            <div class="gm-realm-bar">
                                <div class="gm-realm-bar-fill" style="width: {$realm.percentage}%;"></div>
                            </div>

                            <div class="gm-realm-stats">
                                <span><b>{$realm.online|number_format}</b> / {$realm.cap|number_format} {lang("online", "gm")}</span>
                                <span class="gm-realm-tickets {if $realm.ticketCount > 0}has{/if}">
                                    <i class="fa-solid fa-ticket"></i> {$realm.ticketCount}
                                </span>
                            </div>

                            <div class="gm-realm-links">
                                {if $can.tickets}
                                    <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/tickets/{$realm.id}">
                                        {lang("tickets", "gm")}
                                    </a>
                                {/if}
                                {if $can.players}
                                    <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/players/{$realm.id}">
                                        {lang("players", "gm")}
                                    </a>
                                {/if}
                                {if $can.announce}
                                    <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/announce">
                                        {lang("announce", "gm")}
                                    </a>
                                {/if}
                            </div>
                        </div>
                    {foreachelse}
                        <div class="gm-empty"><span>{lang("no_realms", "gm")}</span></div>
                    {/foreach}
                </div>
            </div>
        </div>

        <div class="gm-col gm-col-side">
            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-bolt"></i> {lang("quick_actions", "gm")}</span>
                </header>

                <div class="gm-quick">
                    {if $can.ban}
                        <button type="button" class="gm-quick-item gm-danger" onclick="Gm.banAccount()">
                            <i class="fa-solid fa-gavel"></i>
                            <span>{lang("ban_account_short", "gm")}</span>
                        </button>
                    {/if}

                    {if $can.kick}
                        <button type="button" class="gm-quick-item" onclick="Gm.kickPlayer({$default_realm_id})">
                            <i class="fa-solid fa-door-open"></i>
                            <span>{lang("kick_short", "gm")}</span>
                        </button>
                    {/if}

                    {if $can.announce}
                        <a class="gm-quick-item" href="{$url}gm/announce">
                            <i class="fa-solid fa-bullhorn"></i>
                            <span>{lang("announce_short", "gm")}</span>
                        </a>
                    {/if}

                    {if $can.players}
                        <a class="gm-quick-item" href="{$url}gm/players">
                            <i class="fa-solid fa-magnifying-glass"></i>
                            <span>{lang("find_player", "gm")}</span>
                        </a>
                    {/if}

                    {if $can.history}
                        <a class="gm-quick-item" href="{$url}gm/history">
                            <i class="fa-solid fa-clock-rotate-left"></i>
                            <span>{lang("history_short", "gm")}</span>
                        </a>
                    {/if}
                </div>
            </div>

            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-clipboard-list"></i> {lang("recent_activity", "gm")}</span>
                </header>

                {if $recent_logs}
                    <ul class="gm-feed">
                        {foreach from=$recent_logs item=log}
                            <li class="gm-feed-item">
                                <span class="gm-feed-icon gm-feed-{$log.type}">
                                    {if $log.type == 'characters'}
                                        <i class="fa-solid fa-user"></i>
                                    {elseif $log.type == 'account'}
                                        <i class="fa-solid fa-id-card"></i>
                                    {elseif $log.type == 'ip'}
                                        <i class="fa-solid fa-network-wired"></i>
                                    {elseif $log.type == 'ticket'}
                                        <i class="fa-solid fa-ticket"></i>
                                    {elseif $log.type == 'announce'}
                                        <i class="fa-solid fa-bullhorn"></i>
                                    {else}
                                        <i class="fa-solid fa-circle-info"></i>
                                    {/if}
                                </span>
                                <div class="gm-feed-body">
                                    <span class="gm-feed-action">{$log.action|escape}</span>
                                    <span class="gm-feed-meta">
                                        {if $log.gmName}{$log.gmName|escape}{else}?{/if}
                                        <span class="gm-dot"></span>
                                        {$CI->template->formatTime($smarty.now - $log.time)} {lang("ago", "gm")}
                                    </span>
                                </div>
                            </li>
                        {/foreach}
                    </ul>
                {else}
                    <div class="gm-empty">
                        <i class="fa-solid fa-ghost"></i>
                        <span>{lang("no_activity", "gm")}</span>
                    </div>
                {/if}

                {if $can.history}
                    <footer class="gm-card-foot">
                        <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/history">
                            {lang("full_history", "gm")}
                        </a>
                    </footer>
                {/if}
            </div>
        </div>
    </div>
</div>

{*
    The lists of the dialogs are rendered as hidden selects and read from the
    JavaScript side, that keeps the module out of the Smarty escaping business.
*}
<div class="gm-data" hidden>
    <select id="gm-realms">
        {foreach from=$realm_options item=realmName key=realmId}
            <option value="{$realmId}">{$realmName|escape}</option>
        {/foreach}
    </select>

    <select id="gm-ban-durations">
        {foreach from=$ban_durations item=label key=hours}
            <option value="{$hours}">{$label|escape}</option>
        {/foreach}
    </select>

    <select id="gm-ban-reasons">
        {foreach from=$ban_reasons item=reason key=key}
            <option value="{$key}">{$reason|escape}</option>
        {/foreach}
    </select>
</div>
