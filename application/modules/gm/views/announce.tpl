{include file="modules/gm/views/partials/nav.tpl"}

<div class="gm">

    <div class="gm-grid">
        <div class="gm-col gm-col-main">
            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-bullhorn"></i> {lang("send_announcement", "gm")}</span>
                </header>

                <div class="gm-announce">
                    <div class="gm-field gm-field-grow">
                        <label class="gm-label" for="gm-announce-message">{lang("message", "gm")}</label>
                        <textarea class="gm-input gm-textarea" id="gm-announce-message" maxlength="{$max_length}"
                                  placeholder="{lang("announce_placeholder", "gm")}"
                                  onkeyup="Gm.previewAnnouncement()"></textarea>
                        <span class="gm-help">
                            {lang("characters_left", "gm")}: <b id="gm-announce-left">{$max_length}</b>
                            &middot; {lang("announce_hint", "gm")}
                        </span>
                    </div>

                    <div class="gm-preview">
                        <span class="gm-preview-label">{lang("preview", "gm")}</span>
                        <p class="gm-preview-text" id="gm-announce-preview">{lang("preview_empty", "gm")}</p>
                    </div>

                    <div class="gm-realmlist">
                        <span class="gm-label">{lang("realms", "gm")}</span>

                        {foreach from=$realm_status item=status key=id}
                            <label class="gm-check {if !$status.hasConsole}gm-check-disabled{/if}">
                                <input type="checkbox" name="gm-realm" value="{$id}"
                                       {if $status.hasConsole}checked{else}disabled{/if} />
                                <span class="gm-check-box"></span>
                                <span class="gm-check-text">
                                    {$realm_options[$id]|escape}
                                    <span class="gm-muted gm-small">
                                        {$status.online|number_format} {lang("online", "gm")}
                                        {if !$status.hasConsole} &middot; {lang("console_off", "gm")}{/if}
                                    </span>
                                </span>
                            </label>
                        {/foreach}

                        <div class="gm-check-actions">
                            <button type="button" class="gm-link-btn" onclick="Gm.selectRealms(true)">{lang("all", "gm")}</button>
                            <button type="button" class="gm-link-btn" onclick="Gm.selectRealms(false)">{lang("none", "gm")}</button>
                        </div>
                    </div>

                    <button type="button" class="gm-btn gm-btn-primary gm-btn-lg" onclick="Gm.sendAnnouncement()">
                        <i class="fa-solid fa-paper-plane"></i> {lang("send", "gm")}
                    </button>
                </div>
            </div>
        </div>

        <div class="gm-col gm-col-side">
            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-clock-rotate-left"></i> {lang("recent_announcements", "gm")}</span>
                </header>

                {if $history}
                    <ul class="gm-announce-list">
                        {foreach from=$history item=entry}
                            <li>
                                <p class="gm-announce-text">{$entry.message|escape}</p>
                                <span class="gm-announce-meta">
                                    <span class="gm-badge gm-badge-type-announce">{$entry.realm_name|escape}</span>
                                    {$entry.gm_name|escape|default:"?"}
                                    <span class="gm-dot"></span>
                                    {$entry.ago}
                                </span>
                            </li>
                        {/foreach}
                    </ul>
                {else}
                    <div class="gm-empty">
                        <i class="fa-solid fa-bullhorn"></i>
                        <span>{lang("no_announcements", "gm")}</span>
                    </div>
                {/if}
            </div>

            <div class="gm-card">
                <header class="gm-card-head">
                    <span><i class="fa-solid fa-circle-info"></i> {lang("tips", "gm")}</span>
                </header>

                <ul class="gm-tips">
                    <li>{lang("announce_tip_1", "gm")}</li>
                    <li>{lang("announce_tip_2", "gm")}</li>
                    <li>{lang("announce_tip_3", "gm")}</li>
                </ul>
            </div>
        </div>
    </div>
</div>
