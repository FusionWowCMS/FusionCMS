{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm">

    <form class="gm-filters" method="get" action="{$url}gm/history">
        <div class="gm-filter">
            <label class="gm-label" for="gm-history-type">{lang("type", "gm")}</label>
            <select class="gm-input" id="gm-history-type" name="type">
                <option value="">{lang("all", "gm")}</option>
                {foreach from=$types item=type}
                    <option value="{$type}" {if $filters.type == $type}selected{/if}>{lang("type_`$type`", "gm")}</option>
                {/foreach}
            </select>
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-history-realm">{lang("realm", "gm")}</label>
            <select class="gm-input" id="gm-history-realm" name="realm">
                <option value="0">{lang("all_realms", "gm")}</option>
                {foreach from=$realm_options item=realmName key=id}
                    <option value="{$id}" {if $filters.realm == $id}selected{/if}>{$realmName|escape}</option>
                {/foreach}
            </select>
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-history-gm">{lang("gm", "gm")}</label>
            <select class="gm-input" id="gm-history-gm" name="gm">
                <option value="0">{lang("all", "gm")}</option>
                {foreach from=$testers item=gmName key=gmId}
                    <option value="{$gmId}" {if $filters.gm == $gmId}selected{/if}>{$gmName|escape}</option>
                {/foreach}
            </select>
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-history-from">{lang("from", "gm")}</label>
            <input type="date" class="gm-input" id="gm-history-from" name="from"
                   value="{if $filters.from}{date("Y-m-d", $filters.from)}{/if}" />
        </div>

        <div class="gm-filter">
            <label class="gm-label" for="gm-history-to">{lang("to", "gm")}</label>
            <input type="date" class="gm-input" id="gm-history-to" name="to"
                   value="{if $filters.to}{date("Y-m-d", $filters.to)}{/if}" />
        </div>

        <div class="gm-filter gm-filter-grow">
            <label class="gm-label" for="gm-history-q">{lang("search", "gm")}</label>
            <input type="text" class="gm-input" id="gm-history-q" name="q" value="{$filters.q|escape}"
                   placeholder="{lang("search_history", "gm")}" />
        </div>

        <div class="gm-filter gm-filter-actions">
            <button type="submit" class="gm-btn gm-btn-primary">
                <i class="fa-solid fa-filter"></i> {lang("filter", "gm")}
            </button>
            <a class="gm-btn gm-btn-ghost" href="{$url}gm/history">
                <i class="fa-solid fa-rotate-left"></i> {lang("reset", "gm")}
            </a>
            {if $can_export}
                <a class="gm-btn gm-btn-ghost" href="{$export_url}" target="_blank">
                    <i class="fa-solid fa-download"></i> {lang("export", "gm")}
                </a>
            {/if}
        </div>
    </form>

    <div class="gm-bar">
        <span class="gm-bar-text">{lang("entries", "gm")}: <b>{$total|number_format}</b></span>
        <span class="gm-bar-text gm-muted">{lang("page", "gm")} {$page} / {$pages}</span>
    </div>

    {if $logs}
        <div class="gm-table-wrap gm-table-card">
            <table class="gm-table">
                <thead>
                    <tr>
                        <th>{lang("time", "gm")}</th>
                        <th>{lang("gm", "gm")}</th>
                        <th>{lang("type", "gm")}</th>
                        <th>{lang("action", "gm")}</th>
                        <th>{lang("affected", "gm")}</th>
                        <th>{lang("ip", "gm")}</th>
                    </tr>
                </thead>
                <tbody>
                    {foreach from=$logs item=log}
                        <tr>
                            <td class="gm-muted gm-nowrap">
                                {date("Y-m-d H:i", $log.time)}
                                <span class="gm-small">({$CI->template->formatTime($smarty.now - $log.time)})</span>
                            </td>
                            <td>
                                {if $log.gm_id}
                                    <a href="{$url}profile/{$log.gm_id}" target="_blank">{$log.gmName}</a>
                                {else}
                                    <span class="gm-muted">-</span>
                                {/if}
                            </td>
                            <td><span class="gm-badge gm-badge-type-{$log.type}">{lang("type_`$log.type`", "gm")}</span></td>
                            <td class="gm-quote">{$log.action|escape}</td>
                            <td>
                                {if $log.type == 'account'}
                                    <a href="{$url}profile/{$log.affected}" target="_blank">{$CI->user->getUsername($log.affected)|escape}</a>
                                {elseif $log.type == 'characters'}
                                    {if $can.players}
                                        <a href="{$url}gm/players/{$log.realm}/{$log.affected}">{$log.charName|escape}</a>
                                    {else}
                                        {$log.charName|escape}
                                    {/if}
                                {else}
                                    <span class="gm-mono">{$log.affected|escape}</span>
                                {/if}
                            </td>
                            <td class="gm-muted gm-mono">{$log.ip|escape}</td>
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
            <i class="fa-solid fa-clock-rotate-left"></i>
            <span>{lang("no_activity", "gm")}</span>
        </div>
    {/if}
</div>
