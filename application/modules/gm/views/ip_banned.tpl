{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm">

    <div class="gm-tiles gm-tiles-compact">
        <div class="gm-tile">
            <span class="gm-tile-icon gm-tile-icon-ip"><i class="fa-solid fa-network-wired"></i></span>
            <div class="gm-tile-body">
                <span class="gm-tile-label">{lang("stat_banned_ips", "gm")}</span>
                <span class="gm-tile-value">{$total|number_format}</span>
            </div>
        </div>

        <div class="gm-tile">
            <span class="gm-tile-icon gm-tile-icon-urgent"><i class="fa-solid fa-hourglass-half"></i></span>
            <div class="gm-tile-body">
                <span class="gm-tile-label">{lang("still_banned", "gm")}</span>
                <span class="gm-tile-value">{$active_count|number_format}</span>
            </div>
        </div>

        {if $top_reasons}
            <div class="gm-tile gm-tile-wide">
                <span class="gm-tile-icon gm-tile-icon-tickets"><i class="fa-solid fa-chart-pie"></i></span>
                <div class="gm-tile-body">
                    <span class="gm-tile-label">{lang("top_reasons", "gm")}</span>
                    <span class="gm-tile-hint">
                        {foreach from=$top_reasons item=count key=reason name=reasonLoop}
                            <span class="gm-chip">{$reason|escape|truncate:32} <b>{$count}</b></span>
                        {/foreach}
                    </span>
                </div>
            </div>
        {/if}
    </div>

    <div class="gm-bar">
        <span class="gm-bar-text">{lang("ip_hint", "gm")}</span>

        <div class="gm-bar-tools">
            <input type="text" class="gm-input gm-input-sm" id="gm-ip-search" placeholder="{lang("search", "gm")}"
                   onkeyup="Gm.filterRows(this, '#gm-ip-table', '.gm-filter-empty')" />
            {if $can_ban}
                <button type="button" class="gm-btn gm-btn-warning" onclick="Gm.banIp()">
                    <i class="fa-solid fa-network-wired"></i> {lang("ban_ip", "gm")}
                </button>
            {/if}
        </div>
    </div>

    {if $bans}
        <div class="gm-table-wrap gm-table-card">
            <table class="gm-table" id="gm-ip-table">
                <thead>
                    <tr>
                        <th>{lang("ip", "gm")}</th>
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
                            <td><span class="gm-mono">{$ban.ip|escape}</span></td>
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
                                            onclick="Gm.unbanIp('{$ban.ip|escape:"javascript"}')">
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
</div>

<div class="gm-data" hidden>
    <select id="gm-ban-durations">
        {foreach from=$durations item=label key=hours}
            <option value="{$hours}">{$label|escape}</option>
        {/foreach}
    </select>

    <select id="gm-ban-reasons">
        {foreach from=$reasons item=reason key=key}
            <option value="{$key}">{$reason|escape}</option>
        {/foreach}
    </select>
</div>
