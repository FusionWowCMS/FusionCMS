{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm">

    <form class="gm-filters" method="get" action="{$url}gm/players">
        <div class="gm-filter">
            <label class="gm-label" for="gm-player-realm">{lang("realm", "gm")}</label>
            <select class="gm-input" id="gm-player-realm" name="realm" onchange="this.form.submit()">
                {foreach from=$realm_options item=realmName key=id}
                    <option value="{$id}" {if $realm_id == $id}selected{/if}>{$realmName|escape}</option>
                {/foreach}
            </select>
        </div>

        <div class="gm-filter gm-filter-grow">
            <label class="gm-label" for="gm-player-q">{lang("search", "gm")}</label>
            <input type="text" class="gm-input" id="gm-player-q" name="q" value="{$filters.q|escape}"
                   placeholder="{lang("search_player", "gm")}" />
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-player-online">{lang("status", "gm")}</label>
            <select class="gm-input" id="gm-player-online" name="online">
                <option value="">{lang("all", "gm")}</option>
                <option value="1" {if $filters.online === '1'}selected{/if}>{lang("online", "gm")}</option>
                <option value="0" {if $filters.online === '0'}selected{/if}>{lang("offline", "gm")}</option>
            </select>
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-player-min">{lang("level", "gm")}</label>
            <div class="gm-range">
                <input type="number" class="gm-input gm-input-sm" id="gm-player-min" name="min_level" min="1"
                       placeholder="1" value="{if $filters.min_level > 0}{$filters.min_level}{/if}" />
                <span class="gm-range-sep">&ndash;</span>
                <input type="number" class="gm-input gm-input-sm" name="max_level" min="1"
                       placeholder="{$max_level}" value="{if $filters.max_level > 0}{$filters.max_level}{/if}" />
            </div>
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-player-class">{lang("class", "gm")}</label>
            <select class="gm-input" id="gm-player-class" name="class">
                <option value="">{lang("all", "gm")}</option>
                {foreach from=$classes item=className key=classId}
                    <option value="{$classId}" {if $filters.class == $classId}selected{/if}>{$className|escape}</option>
                {/foreach}
            </select>
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-player-order">{lang("sort", "gm")}</label>
            <select class="gm-input" id="gm-player-order" name="order">
                <option value="level" {if $filters.order == 'level' || $filters.order == ''}selected{/if}>{lang("sort_level", "gm")}</option>
                <option value="name" {if $filters.order == 'name'}selected{/if}>{lang("sort_name", "gm")}</option>
                <option value="online" {if $filters.order == 'online'}selected{/if}>{lang("sort_online", "gm")}</option>
            </select>
        </div>

        <div class="gm-filter gm-filter-actions">
            <button type="submit" class="gm-btn gm-btn-primary">
                <i class="fa-solid fa-magnifying-glass"></i> {lang("search", "gm")}
            </button>
            <a class="gm-btn gm-btn-ghost" href="{$url}gm/players/{$realm_id}">
                <i class="fa-solid fa-rotate-left"></i> {lang("reset", "gm")}
            </a>
        </div>
    </form>

    <div class="gm-bar">
        <span class="gm-bar-text">
            {$realm_name|escape} &middot; {lang("players_found", "gm")}: <b>{$total|number_format}</b>
            &middot; {lang("stat_online", "gm")}: <b>{$online|number_format}</b>
        </span>
        {if !$has_console}
            <span class="gm-badge gm-badge-offline"><i class="fa-solid fa-plug-circle-xmark"></i> {lang("console_off", "gm")}</span>
        {/if}
    </div>

    {if $characters}
        <div class="gm-table-wrap gm-table-card">
            <table class="gm-table gm-table-players">
                <thead>
                    <tr>
                        <th>{lang("character", "gm")}</th>
                        <th>{lang("account", "gm")}</th>
                        <th>{lang("level", "gm")}</th>
                        <th>{lang("class", "gm")}</th>
                        <th>{lang("zone", "gm")}</th>
                        <th>{lang("gold", "gm")}</th>
                        <th>{lang("status", "gm")}</th>
                        <th></th>
                    </tr>
                </thead>
                <tbody>
                    {foreach from=$characters item=character}
                        <tr>
                            <td>
                                <a class="gm-player color-c{$character.class}" href="{$url}gm/players/{$realm_id}/{$character.guid}">
                                    {$character.name|escape}
                                </a>
                            </td>
                            <td class="gm-muted">{$character.username|escape}</td>
                            <td><b>{$character.level}</b></td>
                            <td class="gm-muted">{$CI->realms->getClass($character.class)}</td>
                            <td class="gm-muted">{$CI->realms->getZone($character.zone)}</td>
                            <td class="gm-gold">
                                {($character.money / 10000)|number_format}
                            </td>
                            <td>
                                {if $character.online}
                                    <span class="gm-badge gm-badge-online"><i class="fa-solid fa-circle"></i> {lang("online", "gm")}</span>
                                {else}
                                    <span class="gm-badge gm-badge-offline">{lang("offline", "gm")}</span>
                                {/if}
                            </td>
                            <td class="gm-right">
                                <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$url}gm/players/{$realm_id}/{$character.guid}">
                                    <i class="fa-solid fa-screwdriver-wrench"></i> {lang("tools", "gm")}
                                </a>
                            </td>
                        </tr>
                    {/foreach}
                </tbody>
            </table>
        </div>

        {if $pages > 1}
            <nav class="gm-pagination">
                {if $page > 1}
                    <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$page_prev}">
                        <i class="fa-solid fa-chevron-left"></i> {lang("previous", "gm")}
                    </a>
                {/if}

                <span class="gm-page-info">{lang("page", "gm")} {$page} / {$pages}</span>

                {if $page < $pages}
                    <a class="gm-btn gm-btn-ghost gm-btn-sm" href="{$page_next}">
                        {lang("next", "gm")} <i class="fa-solid fa-chevron-right"></i>
                    </a>
                {/if}
            </nav>
        {/if}
    {else}
        <div class="gm-empty gm-empty-lg">
            <i class="fa-solid fa-user-slash"></i>
            <span>{lang("no_players_found", "gm")}</span>
        </div>
    {/if}
</div>
