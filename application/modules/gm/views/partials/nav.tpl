{* Header and tab bar of the GM dashboard, included by every page of the module *}
<div class="gm-head">
    <div class="gm-head-text">
        <h1 class="gm-title">
            <i class="fa-solid fa-shield-halved"></i>
            {lang("gm_panel", "gm")}
        </h1>
        <p class="gm-subtitle">{lang("gm_subtitle", "gm")}</p>
    </div>

    <div class="gm-head-side">
        <span class="gm-staff" title="{lang("signed_in_as", "gm")}">
            <i class="fa-solid fa-user-shield"></i>
            {$CI->user->getNickname()|escape}
        </span>
        <span class="gm-clock" id="gm-clock" data-label="{lang("server_time", "gm")}">--:--:--</span>
    </div>
</div>

<ul class="gm-nav">
    <li>
        <a class="gm-nav-link {if $nav_active == 'dashboard'}active{/if}" href="{$url}gm">
            <i class="fa-solid fa-gauge-high"></i> {lang("dashboard", "gm")}
        </a>
    </li>

    {if $can.tickets}
        <li>
            <a class="gm-nav-link {if $nav_active == 'tickets'}active{/if}" href="{$url}gm/tickets">
                <i class="fa-solid fa-ticket"></i> {lang("ticket_list", "gm")}
                {if isset($summary.open) && $summary.open > 0}
                    <span class="gm-nav-count">{$summary.open}</span>
                {/if}
            </a>
        </li>
    {/if}

    {if $can.players}
        <li>
            <a class="gm-nav-link {if $nav_active == 'players'}active{/if}" href="{$url}gm/players">
                <i class="fa-solid fa-users"></i> {lang("players", "gm")}
            </a>
        </li>
    {/if}

    {if $can.ban || $can.unban}
        <li>
            <a class="gm-nav-link {if $nav_active == 'account_banned'}active{/if}" href="{$url}gm/account_banned">
                <i class="fa-solid fa-user-lock"></i> {lang("banned_account_list", "gm")}
            </a>
        </li>
        <li>
            <a class="gm-nav-link {if $nav_active == 'ip_banned'}active{/if}" href="{$url}gm/ip_banned">
                <i class="fa-solid fa-network-wired"></i> {lang("banned_ip_list", "gm")}
            </a>
        </li>
    {/if}

    {if $can.announce}
        <li>
            <a class="gm-nav-link {if $nav_active == 'announce'}active{/if}" href="{$url}gm/announce">
                <i class="fa-solid fa-bullhorn"></i> {lang("announcements", "gm")}
            </a>
        </li>
    {/if}

    {if $can.history}
        <li>
            <a class="gm-nav-link {if $nav_active == 'history'}active{/if}" href="{$url}gm/history">
                <i class="fa-solid fa-clock-rotate-left"></i> {lang("history_list", "gm")}
            </a>
        </li>
    {/if}
</ul>
