{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm">

    <div class="gm-bar">
        <div class="gm-tabs">
            <a class="gm-tab {if $status == 'active'}active{/if}" href="{$url}gm/account_banned">
                <i class="fa-solid fa-user-lock"></i> {lang("banned_account_list_active", "gm")}
                <span class="gm-tab-count">{$active_count}</span>
            </a>
            <a class="gm-tab {if $status == 'expired'}active{/if}" href="{$url}gm/account_banned/index/expired">
                <i class="fa-solid fa-clock-rotate-left"></i> {lang("banned_account_list_expired", "gm")}
                <span class="gm-tab-count">{$permanent_count}</span>
            </a>
        </div>

        <div class="gm-bar-tools">
            <input type="text" class="gm-input gm-input-sm" id="gm-ban-search" placeholder="{lang("search", "gm")}"
                   onkeyup="Gm.filterRows(this, '#gm-ban-table', '.gm-filter-empty')" />
            {if $can_ban}
                <button type="button" class="gm-btn gm-btn-warning" onclick="Gm.banAccount()">
                    <i class="fa-solid fa-gavel"></i> {lang("ban_account_short", "gm")}
                </button>
            {/if}
        </div>
    </div>

    {if $bans}
        <div class="gm-table-wrap gm-table-card">
            <table class="gm-table" id="gm-ban-table">
                <thead>
                    <tr>
                        <th>{lang("account", "gm")}</th>
                        <th>{lang("banned_at", "gm")}</th>
                        <th>{lang("unbanned_at", "gm")}</th>
                        <th>{lang("remaining", "gm")}</th>
                        <th>{lang("ban_reason", "gm")}</th>
                        <th>{lang("banned_by", "gm")}</th>
                        <th class="gm-right">{lang("action", "gm")}</th>
                    </tr>
                </thead>
                <tbody>
                    {foreach from=$bans item=ban}
                        <tr>
                            <td>
                                <a href="{$url}profile/{$ban.account_id}" target="_blank">{$ban.username|escape}</a>
                                <span class="gm-muted gm-small">#{$ban.account_id}</span>
                            </td>
                            <td class="gm-muted">{if $ban.bandate}{date("Y-m-d H:i", $ban.bandate)}{else}-{/if}</td>
                            <td class="gm-muted">
                                {if $ban.permanent}
                                    <span class="gm-badge gm-badge-permanent">{lang("permanent", "gm")}</span>
                                {else}
                                    {date("Y-m-d H:i", $ban.unbandate)}
                                {/if}
                            </td>
                            <td>
                                <span class="gm-age {if $ban.remaining == 0}age-ok{elseif $ban.remaining < 86400}age-warning{else}age-high{/if}">
                                    {$ban.remaining_text|escape}
                                </span>
                            </td>
                            <td class="gm-quote">{$ban.banreason|escape|default:"-"}</td>
                            <td class="gm-muted">{$ban.bannedby|escape|default:"-"}</td>
                            <td class="gm-right">
                                {if $can_unban}
                                    <button type="button" class="gm-btn gm-btn-primary gm-btn-sm"
                                            onclick="Gm.unbanAccount({$ban.account_id}, '{$ban.username|escape:"javascript"}')">
                                        <i class="fa-solid fa-lock-open"></i> {lang("unban", "gm")}
                                    </button>
                                {/if}
                            </td>
                        </tr>
                    {/foreach}
                </tbody>
            </table>

            <div class="gm-empty gm-filter-empty" hidden>
                <i class="fa-solid fa-magnifying-glass"></i>
                <span>{lang("no_match", "gm")}</span>
            </div>
        </div>
    {else}
        <div class="gm-empty gm-empty-lg">
            <i class="fa-solid fa-shield-halved"></i>
            <span>{lang("no_data", "gm")}</span>
        </div>
    {/if}

    {if $can_unban}
        <p class="gm-hint">
            <i class="fa-solid fa-circle-info"></i> {lang("unban_hint", "gm")}
        </p>
    {/if}
</div>

<div class="gm-data" hidden>
    <select id="gm-ban-durations">
        {foreach from=$ban_durations item=label key=hours}
            <option value="{$hours}">{$label|escape}</option>
        {/foreach}
    </select>

    <select id="gm-ban-reasons">
        {foreach from=$reasons item=reason key=key}
            <option value="{$key}">{$reason|escape}</option>
        {/foreach}
    </select>
</div>
