{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm" data-icon-path="{$icon_path}">

    <form class="gm-filters" method="get" action="{$url}gm/tickets">
        <div class="gm-filter">
            <label class="gm-label" for="gm-filter-realm">{lang("realm", "gm")}</label>
            <select class="gm-input" id="gm-filter-realm" name="realm" onchange="this.form.submit()">
                <option value="0">{lang("all_realms", "gm")}</option>
                {foreach from=$realm_options item=realmName key=id}
                    <option value="{$id}" {if $realm_id == $id}selected{/if}>{$realmName|escape}</option>
                {/foreach}
            </select>
        </div>

        {if $can.ticketPriority}
            <div class="gm-filter">
                <label class="gm-label" for="gm-filter-priority">{lang("priority", "gm")}</label>
                <select class="gm-input" id="gm-filter-priority" name="priority" onchange="this.form.submit()">
                    <option value="">{lang("all", "gm")}</option>
                    {foreach from=$priorities item=priority}
                        {assign var="priorityKey" value="priority_`$priority`"}
                        <option value="{$priority}" {if $filters.priority == $priority}selected{/if}>{lang($priorityKey, "gm")}</option>
                    {/foreach}
                </select>
            </div>

            <div class="gm-filter">
                <label class="gm-label" for="gm-filter-assigned">{lang("assigned", "gm")}</label>
                <select class="gm-input" id="gm-filter-assigned" name="assigned" onchange="this.form.submit()">
                    <option value="">{lang("all", "gm")}</option>
                    <option value="me" {if $filters.assigned == 'me'}selected{/if}>{lang("assigned_me", "gm")}</option>
                    <option value="free" {if $filters.assigned == 'free'}selected{/if}>{lang("assigned_free", "gm")}</option>
                    <option value="taken" {if $filters.assigned == 'taken'}selected{/if}>{lang("assigned_taken", "gm")}</option>
                </select>
            </div>
        {/if}

        <div class="gm-filter gm-filter-grow">
            <label class="gm-label" for="gm-filter-q">{lang("search", "gm")}</label>
            <input type="text" class="gm-input" id="gm-filter-q" name="q" value="{$filters.q|escape}" placeholder="{lang("search_ticket", "gm")}" />
        </div>

        <div class="gm-filter gm-filter-actions">
            <button type="submit" class="gm-btn gm-btn-primary">
                <i class="fa-solid fa-filter"></i> {lang("filter", "gm")}
            </button>
            <a class="gm-btn gm-btn-ghost" href="{$url}gm/tickets">
                <i class="fa-solid fa-rotate-left"></i> {lang("reset", "gm")}
            </a>
        </div>
    </form>

    {if !$tables_ready}
        <div class="gm-notice gm-notice-info">
            <div class="gm-notice-text">
                <span>{lang("tables_missing", "gm")}</span>
            </div>
        </div>
    {/if}

    <div class="gm-bar">
        <span class="gm-bar-text">
            {lang("tickets_found", "gm")}: <b>{$total}</b>
        </span>
    </div>

    {if $tickets}
        <div class="gm-tickets">
            {foreach from=$tickets item=ticket}
                {assign var="priorityKey" value="priority_`$ticket.priority`"}
                <article class="gm-ticket" id="ticket-{$ticket.ticketId}" data-realm="{$ticket.realm_id}" data-ticket="{$ticket.ticketId}">
                    <header class="gm-ticket-head" onclick="Gm.toggleTicket(this)">
                        <span class="gm-ticket-id">#{$ticket.ticketId}</span>

                        <span class="gm-ticket-who">
                            {if $can.players}
                                <a href="{$url}gm/players/{$ticket.realm_id}/{$ticket.guid}" onclick="event.stopPropagation()">
                                    {$ticket.name|escape}
                                </a>
                            {else}
                                {$ticket.name|escape}
                            {/if}
                            {if $realm_id == 0}
                                <span class="gm-ticket-realm">{$ticket.realm_name|escape}</span>
                            {/if}
                        </span>

                        <span class="gm-age {$ticket.age_class}"><i class="fa-regular fa-clock"></i> {$ticket.ago}</span>

                        <span class="gm-badge gm-badge-{$ticket.priority}" id="gm-priority-badge-{$ticket.realm_id}-{$ticket.ticketId}">
                            {lang($priorityKey, "gm")}
                        </span>

                        {if $ticket.assigned_to > 0}
                            <span class="gm-badge gm-badge-staff" id="gm-assignee-{$ticket.realm_id}-{$ticket.ticketId}">
                                <i class="fa-solid fa-user-shield"></i> {$ticket.assigned_name|escape}
                            </span>
                        {else}
                            <span class="gm-badge gm-badge-staff-empty" id="gm-assignee-{$ticket.realm_id}-{$ticket.ticketId}">
                                {lang("unassigned", "gm")}
                            </span>
                        {/if}

                        <span class="gm-ticket-msg">{$ticket.message_short|escape}</span>
                        <span class="gm-ticket-chevron"><i class="fa-solid fa-chevron-down"></i></span>
                    </header>

                    <div class="gm-ticket-body">
                        <div class="gm-ticket-message">{$ticket.message|escape|nl2br}</div>

                        {if $can.ticketPriority}
                            <div class="gm-ticket-meta">
                                <div class="gm-field">
                                    <label class="gm-label">{lang("priority", "gm")}</label>
                                    <select class="gm-input" id="gm-priority-{$ticket.realm_id}-{$ticket.ticketId}">
                                        {foreach from=$priorities item=priority}
                                            {assign var="priorityKey" value="priority_`$priority`"}
                                            <option value="{$priority}" {if $ticket.priority == $priority}selected{/if}>{lang($priorityKey, "gm")}</option>
                                        {/foreach}
                                    </select>
                                </div>

                                <div class="gm-field gm-field-grow">
                                    <label class="gm-label">{lang("internal_note", "gm")}</label>
                                    <input type="text" class="gm-input" id="gm-note-{$ticket.realm_id}-{$ticket.ticketId}"
                                           value="{$ticket.note|escape}" placeholder="{lang("note_placeholder", "gm")}" />
                                </div>

                                <div class="gm-field gm-field-actions">
                                    <button type="button" class="gm-btn gm-btn-primary"
                                            onclick="Gm.ticketMeta({$ticket.realm_id}, {$ticket.ticketId})">
                                        <i class="fa-solid fa-floppy-disk"></i> {lang("save", "gm")}
                                    </button>
                                    <button type="button" class="gm-btn gm-btn-ghost"
                                            onclick="Gm.ticketAssign({$ticket.realm_id}, {$ticket.ticketId}, {$ticket.assigned_to})">
                                        <i class="fa-solid fa-hand"></i>
                                        {if $ticket.assigned_to > 0}{lang("release", "gm")}{else}{lang("assign_me", "gm")}{/if}
                                    </button>
                                </div>
                            </div>
                        {/if}

                        <div class="gm-ticket-actions">
                            {if $can.answer}
                                <button type="button" class="gm-btn gm-btn-primary" onclick="Gm.ticketAnswer({$ticket.realm_id}, {$ticket.ticketId})">
                                    <i class="fa-solid fa-reply"></i> {lang("answer", "gm")}
                                </button>
                                <button type="button" class="gm-btn gm-btn-warning" onclick="Gm.ticketClose({$ticket.realm_id}, {$ticket.ticketId}, this)">
                                    <i class="fa-solid fa-check"></i> {lang("close", "gm")}
                                </button>
                            {/if}

                            {if $can.unstuck}
                                <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.ticketUnstuck({$ticket.realm_id}, {$ticket.ticketId})">
                                    <i class="fa-solid fa-wand-magic-sparkles"></i> {lang("unstuck", "gm")}
                                </button>
                            {/if}

                            {if $can.sendItem && !$disable_items}
                                <button type="button" class="gm-btn gm-btn-ghost" onclick="Gm.ticketSendItem({$ticket.realm_id}, {$ticket.ticketId})">
                                    <i class="fa-solid fa-gift"></i> {lang("send_item", "gm")}
                                </button>
                            {/if}

                            {if $can.players}
                                <a class="gm-btn gm-btn-ghost" href="{$url}gm/players/{$ticket.realm_id}/{$ticket.guid}">
                                    <i class="fa-solid fa-user"></i> {lang("profile", "gm")}
                                </a>
                            {/if}
                        </div>
                    </div>
                </article>
            {/foreach}
        </div>
    {else}
        <div class="gm-empty gm-empty-lg">
            <i class="fa-solid fa-mug-hot"></i>
            <span>{lang("no_tickets_found", "gm")}</span>
        </div>
    {/if}
</div>

{* Everything the dialogs need, rendered as hidden selects *}
<div class="gm-data" hidden>
    <select id="gm-canned-replies">
        {foreach from=$canned_replies item=reply key=key}
            <option value="{$key}">{$reply|escape}</option>
        {/foreach}
    </select>
</div>
