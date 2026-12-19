{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm">

    <div class="gm-hero">
        <img class="gm-hero-faction" src="{$url}application/images/factions/{$faction}.png" alt="" />

        <div class="gm-hero-body">
            <h2 class="gm-hero-name color-c{$character.class}">{$character.name|escape}</h2>
            <div class="gm-hero-meta">
                <span>{lang("level", "gm")} <b>{$character.level}</b></span>
                <span class="gm-dot"></span>
                <span>{$race_name|escape} {$class_name|escape}</span>
                <span class="gm-dot"></span>
                <span>{if $character.gender == 0}<i class="fa-solid fa-mars"></i>{else}<i class="fa-solid fa-venus"></i>{/if}</span>
                {if $guild}
                    <span class="gm-dot"></span>
                    <span><i class="fa-solid fa-flag"></i> {$guild|escape}</span>
                {/if}
                <span class="gm-dot"></span>
                <span>{$zone_name|escape}</span>
            </div>
            {if $character.position_x is defined}
                <div class="gm-hero-coords">
                    <i class="fa-solid fa-location-dot"></i>
                    {$character.position_x|string_format:"%.1f"} {$character.position_y|string_format:"%.1f"} {$character.position_z|string_format:"%.1f"}
                    &middot; {lang("map", "gm")}: {$map_name|escape} ({$character.map})
                </div>
            {/if}
        </div>

        <div class="gm-hero-side">
            {if $character.online}
                <span class="gm-badge gm-badge-online"><i class="fa-solid fa-circle"></i> {lang("online", "gm")}</span>
            {else}
                <span class="gm-badge gm-badge-offline">{lang("offline", "gm")}</span>
            {/if}
            {if $account_ban}
                <span class="gm-badge gm-badge-banned"><i class="fa-solid fa-ban"></i> {lang("banned", "gm")}</span>
            {/if}
            <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/players/{$realm_id}">
                <i class="fa-solid fa-arrow-left"></i> {lang("back_to_players", "gm")}
            </a>
        </div>
    </div>

    <div class="gm-grid">
        <div class="gm-col gm-col-main">
            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-screwdriver-wrench"></i> {lang("tools", "gm")}</span>
                    {if !$has_console}
                        <span class="gm-badge gm-badge-offline">{lang("console_off", "gm")}</span>
                    {/if}
                </header>

                <div class="gm-tool-groups">
                    {if $can.kick || $can.mute || $can.freeze}
                        <div class="gm-tool-group">
                            <span class="gm-tool-title">{lang("group_dicipline", "gm")}</span>
                            <div class="gm-tool-buttons">
                                {if $can.kick}
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.kick({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-door-open"></i> {lang("kick", "gm")}
                                    </button>
                                {/if}
                                {if $can.mute}
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.mute({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}', {$mute_minutes}, {$mute_max})">
                                        <i class="fa-solid fa-microphone-slash"></i> {lang("mute", "gm")}
                                    </button>
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.unmute({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-microphone"></i> {lang("unmute", "gm")}
                                    </button>
                                {/if}
                                {if $can.freeze}
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.freeze({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-snowflake"></i> {lang("freeze", "gm")}
                                    </button>
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.unfreeze({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-fire-flame-simple"></i> {lang("unfreeze", "gm")}
                                    </button>
                                {/if}
                            </div>
                        </div>
                    {/if}

                    {if $can.revive || $can.summon || $can.setLevel}
                        <div class="gm-tool-group">
                            <span class="gm-tool-title">{lang("group_character", "gm")}</span>
                            <div class="gm-tool-buttons">
                                {if $can.revive}
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.revive({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-heart-pulse"></i> {lang("revive", "gm")}
                                    </button>
                                {/if}
                                {if $can.summon}
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.summon({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-arrow-right-arrow-left"></i> {lang("summon", "gm")}
                                    </button>
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.jumpTo({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-crosshairs"></i> {lang("jump_to", "gm")}
                                    </button>
                                    <button type="button" class="gm-btn gm-btn-ghost"
                                            onclick="Gm.teleport({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}', {$character.position_x|default:0}, {$character.position_y|default:0}, {$character.position_z|default:0}, {$character.map|default:0})">
                                        <i class="fa-solid fa-location-crosshairs"></i> {lang("teleport", "gm")}
                                    </button>
                                {/if}
                                {if $can.setLevel}
                                    <button type="button" class="gm-btn gm-btn-ghost"
                                            onclick="Gm.setLevel({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}', {$character.level}, {$max_level})">
                                        <i class="fa-solid fa-stairs"></i> {lang("set_level", "gm")}
                                    </button>
                                {/if}
                            </div>
                        </div>
                    {/if}

                    {if $can.sendItem || $can.sendMail || $can.setMoney}
                        <div class="gm-tool-group">
                            <span class="gm-tool-title">{lang("group_delivery", "gm")}</span>
                            <div class="gm-tool-buttons">
                                {if $can.sendMail}
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.sendMail({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-envelope"></i> {lang("send_mail", "gm")}
                                    </button>
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.sendGold({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}', {$max_gold})">
                                        <i class="fa-solid fa-sack-dollar"></i> {lang("send_gold", "gm")}
                                    </button>
                                {/if}
                                {if $can.sendItem}
                                    <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.sendItemTo({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                        <i class="fa-solid fa-gift"></i> {lang("send_item", "gm")}
                                    </button>
                                {/if}
                                {if $can.setMoney}
                                    <button type="button" class="gm-btn gm-btn-warning"
                                            onclick="Gm.setGold({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}', {($character.money / 10000)|string_format:"%.0f"}, {$max_gold})">
                                        <i class="fa-solid fa-coins"></i> {lang("set_gold", "gm")}
                                    </button>
                                {/if}
                            </div>
                        </div>
                    {/if}
                </div>
            </div>

            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-chart-simple"></i> {lang("character", "gm")}</span>
                </header>

                <div class="gm-stats">
                    <div class="gm-stat">
                        <span class="gm-stat-label">{lang("gold", "gm")}</span>
                        <span class="gm-stat-value gm-gold">{($character.money / 10000)|number_format}</span>
                    </div>
                    {if $character.totalHonorPoints is defined}
                        <div class="gm-stat">
                            <span class="gm-stat-label">{lang("honor", "gm")}</span>
                            <span class="gm-stat-value">{$character.totalHonorPoints|number_format}</span>
                        </div>
                    {/if}
                    {if $character.totalKills is defined}
                        <div class="gm-stat">
                            <span class="gm-stat-label">{lang("kills", "gm")}</span>
                            <span class="gm-stat-value">{$character.totalKills|number_format}</span>
                        </div>
                    {/if}
                    {if $character.arenaPoints is defined}
                        <div class="gm-stat">
                            <span class="gm-stat-label">{lang("arena_points", "gm")}</span>
                            <span class="gm-stat-value">{$character.arenaPoints|number_format}</span>
                        </div>
                    {/if}
                    <div class="gm-stat">
                        <span class="gm-stat-label">{lang("guid", "gm")}</span>
                        <span class="gm-stat-value">{$character.guid}</span>
                    </div>
                </div>
            </div>

            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-note-sticky"></i> {lang("notes", "gm")}</span>
                    {if !$tables_ready}
                        <span class="gm-badge gm-badge-offline">{lang("tables_missing_short", "gm")}</span>
                    {/if}
                </header>

                {if $can.notes && $tables_ready}
                    <div class="gm-note-form">
                        <textarea class="gm-input gm-textarea" id="gm-note-text" maxlength="{$note_max}"
                                  placeholder="{lang("note_placeholder", "gm")}"></textarea>
                        <button type="button" class="gm-btn gm-btn-primary" onclick="Gm.saveNote({$realm_id}, {$character.guid})">
                            <i class="fa-solid fa-plus"></i> {lang("add_note", "gm")}
                        </button>
                    </div>
                {/if}

                {if $notes}
                    <ul class="gm-notes">
                        {foreach from=$notes item=note}
                            <li class="gm-note">
                                <p class="gm-note-text">{$note.note|escape|nl2br}</p>
                                <span class="gm-note-meta">
                                    {$CI->user->getUsername($note.created_by)|escape}
                                    <span class="gm-dot"></span>
                                    {$CI->template->formatTime($smarty.now - $note.created_at)} {lang("ago", "gm")}
                                    {if $can.notes && $note.created_by == $CI->user->getId()}
                                        <button type="button" class="gm-note-remove" title="{lang("delete", "gm")}"
                                                onclick="Gm.deleteNote({$note.id}, this)">
                                            <i class="fa-solid fa-trash"></i>
                                        </button>
                                    {/if}
                                </span>
                            </li>
                        {/foreach}
                    </ul>
                {else}
                    <div class="gm-empty">
                        <i class="fa-solid fa-note-sticky"></i>
                        <span>{lang("no_notes", "gm")}</span>
                    </div>
                {/if}
            </div>

            {if $can.history}
                <div class="gm-card">
                    <header class="gm-card-head">
                        <span><i class="fa-solid fa-clock-rotate-left"></i> {lang("character_activity", "gm")}</span>
                        <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/history?realm={$realm_id}&q={$character.name|escape:"url"}">
                            {lang("view_all", "gm")}
                        </a>
                    </header>

                    {if $logs}
                        <ul class="gm-feed">
                            {foreach from=$logs item=log}
                                <li class="gm-feed-item">
                                    <span class="gm-feed-icon gm-feed-{$log.type}"><i class="fa-solid fa-user"></i></span>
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
                </div>
            {/if}
        </div>

        <div class="gm-col gm-col-side">
            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-id-card"></i> {lang("account", "gm")}</span>
                    {if $account_rank > 0}
                        <span class="gm-badge gm-badge-staff">{lang("staff", "gm")}</span>
                    {/if}
                </header>

                <ul class="gm-account">
                    <li>
                        <span class="gm-account-label">{lang("account_name", "gm")}</span>
                        <span class="gm-account-value">
                            {if $account.username}
                                <a href="{$url}profile/{$account_id}" target="_blank">{$account.username|escape}</a>
                            {else}
                                #{$account_id}
                            {/if}
                        </span>
                    </li>
                    <li>
                        <span class="gm-account-label">{lang("email", "gm")}</span>
                        <span class="gm-account-value">{$account.email|escape|default:"-"}</span>
                    </li>
                    <li>
                        <span class="gm-account-label">{lang("last_ip", "gm")}</span>
                        <span class="gm-account-value">
                            {$account.last_ip|escape|default:"-"}
                            {if $account.last_ip && $can.ban}
                                <button type="button" class="gm-link-btn" onclick="Gm.banIp('{$account.last_ip|escape:"javascript"}', {$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                                    {lang("ban", "gm")}
                                </button>
                            {/if}
                        </span>
                    </li>
                    <li>
                        <span class="gm-account-label">{lang("last_login", "gm")}</span>
                        <span class="gm-account-value">{$account.last_login|escape|default:"-"}</span>
                    </li>
                    <li>
                        <span class="gm-account-label">{lang("registered", "gm")}</span>
                        <span class="gm-account-value">{$account.joindate|escape|default:"-"}</span>
                    </li>
                    <li>
                        <span class="gm-account-label">{lang("banned", "gm")}</span>
                        <span class="gm-account-value">
                            {if $account_ban}
                                <span class="gm-badge gm-badge-banned">
                                    {$account_ban.banreason|escape|default:{lang("permanent", "gm")}}
                                </span>
                            {else}
                                <span class="gm-badge gm-badge-online">{lang("not_banned", "gm")}</span>
                            {/if}
                        </span>
                    </li>
                </ul>

                <footer class="gm-card-foot">
                    {if $can.ban}
                        <button type="button" class="gm-btn gm-btn-warning"
                                onclick="Gm.banCharacter({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}', '{$account.username|escape:"javascript"}')">
                            <i class="fa-solid fa-gavel"></i> {lang("ban_account_short", "gm")}
                        </button>
                    {/if}
                    {if $can.unban && $account_ban}
                        <button type="button" class="gm-btn gm-btn-primary"
                                onclick="Gm.unbanCharacter({$realm_id}, {$character.guid}, '{$character.name|escape:"javascript"}')">
                            <i class="fa-solid fa-unlock"></i> {lang("unban", "gm")}
                        </button>
                    {/if}
                </footer>
            </div>

            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-users"></i> {lang("characters_on_account", "gm")}</span>
                </header>

                <ul class="gm-charlist">
                    {foreach from=$characters item=entry}
                        <li class="{if $entry.guid == $character.guid}active{/if}">
                            <a href="{$url}gm/players/{$realm_id}/{$entry.guid}">
                                <span class="color-c{$entry.class}">{$entry.name|escape}</span>
                                <span class="gm-charlist-meta">
                                    {$entry.level} {$CI->realms->getClass($entry.class)}
                                    {if $entry.online}<span class="gm-charlist-online" title="{lang("online", "gm")}"></span>{/if}
                                </span>
                            </a>
                        </li>
                    {/foreach}
                </ul>
            </div>
        </div>
    </div>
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

    <input type="hidden" id="gm-realm" value="{$realm_id}" />
    <input type="hidden" id="gm-guid" value="{$character.guid}" />
    <input type="hidden" id="gm-name" value="{$character.name|escape}" />
</div>
