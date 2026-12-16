<section class="acp-hero">
	<div class="acp-hero-user">
		<img src="{$avatar}" alt="{$nickname}" class="acp-hero-avatar">
		<div>
			<h2>{lang('welcome_back', 'admin', [$nickname])}</h2>
			<p>{$email} &middot; {$register_date}</p>
		</div>
	</div>
	<div class="acp-hero-chips">
		<a href="{$url}news/admin/new" class="acp-hero-chip"><i class="fa-duotone fa-plus"></i> {lang('dashboard_create_article', 'admin')}</a>
		<a href="{$url}admin/cachemanager" class="acp-hero-chip"><i class="fa-duotone fa-database"></i> {lang('manage_cache', 'admin')}</a>
		<a href="{$url}admin/settings" class="acp-hero-chip"><i class="fa-duotone fa-cog"></i> {lang('admin_settings', 'admin')}</a>
		<a href="{$url}admin/modules" class="acp-hero-chip"><i class="fa-duotone fa-square-this-way-up"></i> {lang('modules', 'admin')}</a>
		<a href="{$url}admin/theme" class="acp-hero-chip"><i class="fa-duotone fa-palette"></i> {lang('change_theme', 'admin')}</a>
	</div>
</section>

<div class="acp-panel" id="soapcheck" style="display:none;margin-bottom:22px"></div>

{if $latestVersion}
<div class="acp-notice is-warning" style="margin-bottom:14px">
	<i class="fa-duotone fa-bell"></i>
	<div>
		<strong>{lang('important', 'dashboard')} !</strong>
		<span class="acp-badge acp-badge-danger" style="margin-inline-start:6px">{lang('new', 'dashboard')}</span><br>
		{lang('update_available', 'dashboard')}<br>
		{lang('update_download', 'dashboard')} <a href="{$url}admin/updater" class="alert-link">{lang('here', 'dashboard')}</a>
	</div>
</div>
{/if}

{if $isOldTheme}
<div class="acp-notice is-danger" style="margin-bottom:14px">
	<i class="fa-duotone fa-triangle-exclamation"></i>
	<div>
		<strong>{lang('important', 'dashboard')} !</strong>
		<span class="acp-badge acp-badge-danger" style="margin-inline-start:6px">{lang('new', 'dashboard')}</span><br>
		{lang('theme_old', 'dashboard')}<br>
		{lang('theme_old_detail', 'dashboard')}
	</div>
</div>
{/if}

<div class="acp-grid acp-grid-stats" style="margin-bottom:22px">
	<div class="acp-stat is-success">
		<div class="acp-stat-top">
			<span class="acp-stat-label">{lang('income_this_month', 'admin')}</span>
			<span class="acp-stat-icon"><i class="fa-duotone fa-sack-dollar"></i></span>
		</div>
		<h4 class="acp-stat-value">{$income.this}</h4>
		<div class="acp-stat-foot {if $income.growth >= 0}is-up{else}is-down{/if}">
			<i class="fa-duotone {if $income.growth >= 0}fa-arrow-trend-up{else}fa-arrow-trend-down{/if}"></i>
			<span>{$income.growth}%</span>
			<span>{lang('since_last_month', 'admin')}</span>
		</div>
	</div>

	<div class="acp-stat is-warning">
		<div class="acp-stat-top">
			<span class="acp-stat-label">{lang('votes_this_month', 'admin')}</span>
			<span class="acp-stat-icon"><i class="fa-duotone fa-award"></i></span>
		</div>
		<h4 class="acp-stat-value">{$votes.this}</h4>
		<div class="acp-stat-foot {if $votes.growth >= 0}is-up{else}is-down{/if}">
			<i class="fa-duotone {if $votes.growth >= 0}fa-arrow-trend-up{else}fa-arrow-trend-down{/if}"></i>
			<span>{$votes.growth}%</span>
			<span>{lang('since_last_month', 'admin')}</span>
		</div>
	</div>

	<div class="acp-stat is-primary">
		<div class="acp-stat-top">
			<span class="acp-stat-label">{lang('registrations_this_month', 'admin')}</span>
			<span class="acp-stat-icon"><i class="fa-duotone fa-user-plus"></i></span>
		</div>
		<h4 class="acp-stat-value">{$signups.month}</h4>
		<div class="acp-stat-foot {if $signups.growth >= 0}is-up{else}is-down{/if}">
			<i class="fa-duotone {if $signups.growth >= 0}fa-arrow-trend-up{else}fa-arrow-trend-down{/if}"></i>
			<span>{$signups.growth}%</span>
			<span>{lang('since_last_month', 'admin')}</span>
		</div>
	</div>

	<div class="acp-stat is-info">
		<div class="acp-stat-top">
			<span class="acp-stat-label">{lang('dashboard_total_accounts', 'admin')}</span>
			<span class="acp-stat-icon"><i class="fa-duotone fa-users"></i></span>
		</div>
		<h4 class="acp-stat-value">{$signups.total}</h4>
		<div class="acp-stat-foot is-up">
			<i class="fa-duotone fa-user-check"></i>
			<span>{$signups.today}</span>
			<span>{lang('dashboard_today', 'admin')}</span>
		</div>
	</div>
</div>

{if $graphMonthly}
<section class="acp-panel" id="graphSelectorWrapper" style="margin-bottom:22px">
	<div class="acp-panel-head">
		<div>
			<h3 class="acp-panel-title"><i class="fa-duotone fa-chart-area"></i> {lang('visitors', 'admin')}</h3>
			<p class="acp-panel-sub">
				{lang('unique_this_month', 'admin')}: <strong>{$unique.month}</strong> &middot;
				{lang('views_today', 'admin')}: <strong>{$views.today}</strong> &middot;
				{lang('views_this_month', 'admin')}: <strong>{$views.month}</strong>
			</p>
		</div>
		<select class="form-select acp-select" id="graphSelector" style="width:auto;min-width:140px">
			<option value="Monthly">{lang('monthly', 'admin')}</option>
			<option value="Daily" selected>{lang('daily', 'admin')}</option>
		</select>
	</div>

	<div id="visitorsSelectorItems" class="chart-data-selector-items mt-3">
		<div class="chart chart-hidden" data-graph-rel="Monthly" id="graphMonthly" style="height: 340px;"></div>
		<div class="chart chart-active" data-graph-rel="Daily" id="graphDaily" style="height: 340px;"></div>
	</div>
</section>
<script>
(function($) {
	'use strict';
	$('#graphSelector').themePluginMultiSelect().on('change', function() {
		var rel = $(this).val();
		$('#visitorsSelectorItems .chart').removeClass('chart-active').addClass('chart-hidden');
		$('#visitorsSelectorItems .chart[data-graph-rel="' + rel + '"]').addClass('chart-active').removeClass('chart-hidden');
	});
	$('#graphSelector').trigger('change');
	$('#graphSelectorWrapper').addClass('ready');
})(jQuery);

const thisYearMonthlyData = [
	{foreach from=$graphMonthly[0] item=data key=key}
		{if isset($data["month"])}
			{foreach from=$data["month"] item=month key=keyMonth}
				{if isset($month) && !is_array($month)}{$month},{else}0,{/if}
			{/foreach}
		{else}
			{$month},
		{/if}
	{/foreach}];
const lastYearMonthData = [
	{foreach from=$graphMonthly[1] item=data key=key}
		{if isset($data["month"])}
			{foreach from=$data["month"] item=month key=keyMonth}
				{if isset($month) && !is_array($month)}{$month},{else}0,{/if}
			{/foreach}
		{else}
			{$month},
		{/if}
	{/foreach}];
const options = {
	series: [{
		name: '{lang('views_of_this_year', 'admin')}',
		data: thisYearMonthlyData
	},{
		name: '{lang('views_of_last_year', 'admin')}',
		data: lastYearMonthData
	}],
	colors: ['#8b5cf6', '#0ea5e9'],
	chart: { height: 340, type: 'area', toolbar: { show: false } },
	yaxis: { min: 0, floating: false, decimalsInFloat: false, tickAmount: 6 },
	dataLabels: { enabled: false },
	stroke: { curve: 'smooth', width: 3 },
	fill: { type: 'gradient', gradient: { shadeIntensity: 1, opacityFrom: 0.35, opacityTo: 0.05 } },
	xaxis: { categories: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"] },
	legend: { position: 'top' },
	grid: { borderColor: 'rgba(148,163,184,0.2)' }
};

const thisMonthDailyData = [
	{foreach from=$graphDaily[0] item=day key=key}[{$key}, {$day}],{/foreach}];
const lastMonthDailyData = [
	{foreach from=$graphDaily[1] item=day key=key}[{$key}, {$day}],{/foreach}];
const twoMonthAgoDailyData = [
	{foreach from=$graphDaily[2] item=day key=key}[{$key}, {$day}],{/foreach}];
const chart = new ApexCharts(document.querySelector("#graphMonthly"), options);
chart.render();

const options2 = {
	series: [{
		name: '{lang('views_of_this_month', 'admin')}',
		data: thisMonthDailyData
	},{
		name: '{lang('views_of_last_month', 'admin')}',
		data: lastMonthDailyData
	},{
		name: '{lang('views_of_two_month_ago', 'admin')}',
		data: twoMonthAgoDailyData
	}],
	colors: ['#8b5cf6', '#0ea5e9', '#14b8a6'],
	chart: { height: 340, type: 'area', toolbar: { show: false } },
	yaxis: { min: 0, type: 'numeric' },
	dataLabels: { enabled: false },
	stroke: { curve: 'smooth', width: 3 },
	fill: { type: 'gradient', gradient: { shadeIntensity: 1, opacityFrom: 0.35, opacityTo: 0.05 } },
	legend: { position: 'top' },
	grid: { borderColor: 'rgba(148,163,184,0.2)' }
};

const chart2 = new ApexCharts(document.querySelector("#graphDaily"), options2);
chart2.render();
</script>
{/if}

{if !$realm_status}
<section class="acp-panel acp-realms-panel">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-tower-broadcast"></i> {lang('realms', 'admin')}</h3>
	</div>
	<div id="realms-container" class="acp-realms-grid">
		<div id="realms-loading" class="acp-realms-loading">
			<i class="fa-solid fa-spinner-third fa-spin fa-2xl"></i>
		</div>
	</div>
	<script>
		document.addEventListener("DOMContentLoaded", function() {
			fetch(Config.URL + "admin/realmstatus")
				.then(function(response) { return response.json(); })
				.then(function(data) {
					const container = document.getElementById('realms-container');
					const loader = document.getElementById('realms-loading');
					if (loader) loader.remove();
					if (!data.realms || !data.realms.length) {
						container.innerHTML = '<div class="acp-empty"><i class="fa-duotone fa-server"></i><p>{lang("dashboard_no_data", "admin")}</p></div>';
						return;
					}
					data.realms.forEach(function(realm) {
						const card = document.createElement('div');
						card.className = "acp-realm";
						card.innerHTML = `
							<div class="acp-realm-head">
								<h4 class="acp-realm-name"><i class="fa-duotone fa-server"></i> ${ realm.name }</h4>
								<span class="acp-badge ${ realm.is_online ? 'acp-badge-success' : 'acp-badge-danger' }">${ realm.is_online ? 'Online' : 'Offline' }</span>
							</div>
							<div class="acp-realm-bar"><span style="width:${ Number(realm.percentage) || 0 }%"></span></div>
							<div class="acp-realm-meta">
								<div><small>{lang('total_players_online', 'admin')}</small><strong>${ realm.online_players }</strong></div>
								<div><small>{lang('uptime', 'admin')}</small><strong>${ realm.uptime }</strong></div>
								<div><small>Load</small><strong>${ realm.percentage }%</strong></div>
							</div>
						`;
						container.appendChild(card);
					});
				})
				.catch(function(error) {
					const loader = document.getElementById('realms-loading');
					if (loader) loader.remove();
					const container = document.getElementById('realms-container');
					if (container) container.innerHTML = '<div class="acp-empty"><i class="fa-duotone fa-plug-circle-xmark"></i><p>{lang("dashboard_no_data", "admin")}</p></div>';
					console.error('Error loading realms:', error);
				});
		});
	</script>
</section>
{/if}

<div class="acp-dash-cols">
	<div class="acp-dash-main">
		<section class="acp-panel">
			<div class="acp-panel-head">
				<h3 class="acp-panel-title"><i class="fa-duotone fa-newspaper"></i> {lang('dashboard_recent_articles', 'admin')}</h3>
				<a href="{$url}news/admin" class="btn btn-secondary btn-sm"><i class="fa-duotone fa-arrow-left"></i> {lang('dashboard_view_all', 'admin')}</a>
			</div>
			{if $extras.articles}
			<div class="acp-list">
				{foreach from=$extras.articles item=article}
				<a href="{$url}news/admin/edit/{$article.id}" class="acp-list-item">
					<span class="acp-list-icon"><i class="fa-duotone fa-file-lines"></i></span>
					<span class="acp-list-main">
						<strong>{$article.headline_text|escape}</strong>
						<small>{$article.author} &middot; {date("Y/m/d", $article.timestamp)}</small>
					</span>
					<span class="acp-badge acp-badge-info"><i class="fa-duotone fa-comment"></i> {if $article.comments != -1}{$article.comments}{else}Off{/if}</span>
				</a>
				{/foreach}
			</div>
			{else}
			<div class="acp-empty"><i class="fa-duotone fa-newspaper"></i><p>{lang('dashboard_no_data', 'admin')}</p></div>
			{/if}
		</section>

		<section class="acp-panel">
			<div class="acp-panel-head">
				<h3 class="acp-panel-title"><i class="fa-duotone fa-list-check"></i> {lang('dashboard_pending', 'admin')}</h3>
			</div>
			<div class="acp-mini-grid">
				<a href="{$url}admin/accounts" class="acp-mini">
					<span class="acp-mini-icon is-info"><i class="fa-duotone fa-user-clock"></i></span>
					<span><b>{$extras.counts.pending_accounts}</b><small>{lang('dashboard_pending_accounts', 'admin')}</small></span>
				</a>
				{if $extras.modules.cash_withdraw}
				<a href="{$url}cash_withdraw/admin" class="acp-mini">
					<span class="acp-mini-icon is-warning"><i class="fa-duotone fa-money-bill-transfer"></i></span>
					<span><b>{$extras.counts.withdrawals}</b><small>{lang('dashboard_withdrawals', 'admin')}</small></span>
				</a>
				{/if}
				{if $extras.modules.tickets}
				<a href="{$url}tickets/admin_tickets" class="acp-mini">
					<span class="acp-mini-icon is-danger"><i class="fa-duotone fa-headset"></i></span>
					<span><b>{$extras.counts.tickets}</b><small>{lang('dashboard_tickets', 'admin')}</small></span>
				</a>
				{/if}
				<a href="{$url}news/admin" class="acp-mini">
					<span class="acp-mini-icon is-primary"><i class="fa-duotone fa-messages"></i></span>
					<span><b>{$extras.counts.comments}</b><small>{lang('dashboard_comments', 'admin')}</small></span>
				</a>
			</div>
		</section>
	</div>

	<div class="acp-dash-side">
		<section class="acp-panel">
			<div class="acp-panel-head">
				<h3 class="acp-panel-title"><i class="fa-duotone fa-id-badge"></i> {$nickname}</h3>
				<img src="{$avatar}" alt="{$nickname}" style="width:44px;height:44px;border-radius:50%;object-fit:cover">
			</div>
			<p class="acp-panel-sub" style="color:var(--acp-primary-600);margin-bottom:12px">{$email}</p>
			<div class="acp-kv"><span><i class="fa-duotone fa-location-dot"></i> {lang('location', 'admin')}</span><span>{$location}</span></div>
			<div class="acp-kv"><span><i class="fa-duotone fa-calendar-days"></i> {$register_date}</span><span></span></div>
			<div class="acp-toolbar" style="margin-top:14px">
				{foreach from=$groups item=group}
				<span class="acp-badge acp-badge-primary" {if $group.color}style="background:{$group.color}22;color:{$group.color}"{/if}>{$group.name}</span>
				{/foreach}
			</div>
		</section>

		<section class="acp-panel">
			<div class="acp-panel-head">
				<h3 class="acp-panel-title"><i class="fa-duotone fa-clock-rotate-left"></i> {lang('dashboard_recent_activity', 'admin')}</h3>
			</div>
			{if $extras.logs}
			<div class="acp-activity">
				{foreach from=$extras.logs item=log}
				<div class="acp-activity-item">
					<span class="acp-activity-dot {if $log.status == 'succeed' || $log.status == 'success'}is-ok{else}is-bad{/if}"></span>
					<div>
						<strong>{$log.message|escape}</strong>
						<small>{$log.user} &middot; {$log.module} &middot; {date("Y/m/d H:i", $log.time)}</small>
					</div>
				</div>
				{/foreach}
			</div>
			{else}
			<div class="acp-empty"><i class="fa-duotone fa-clock-rotate-left"></i><p>{lang('dashboard_no_data', 'admin')}</p></div>
			{/if}
		</section>

		<section class="acp-panel">
			<div class="acp-panel-head">
				<h3 class="acp-panel-title"><i class="fa-duotone fa-server"></i> {lang('system_information', 'admin')}</h3>
			</div>
			<div class="acp-kv"><span>{lang('php_version_label', 'admin')}</span><span>{$php_version}</span></div>
			<div class="acp-kv"><span>{lang('codeigniter_version', 'admin')}</span><span>{$ci_version}</span></div>
			<div class="acp-kv"><span>{lang('smarty_version_label', 'admin')}</span><span>{$smarty_version}</span></div>
			<div class="acp-kv"><span>{lang('cms_version', 'admin')}</span><span>{$version}</span></div>
			<div class="acp-kv"><span>{lang('os_label', 'admin')}</span><span>{$os}</span></div>
			<div class="acp-kv"><span>{lang('php_sapi_label', 'admin')}</span><span>{$php_sapi}</span></div>
			<div class="acp-kv"><span>{lang('server_software_label', 'admin')}</span><span>{$server_software}</span></div>
			<div class="acp-kv"><span>{lang('page_speed', 'admin')}</span><span>{$benchmark}</span></div>
			<div class="acp-kv"><span>{lang('memory_usage', 'admin')}</span><span>{$memory_usage}</span></div>
		</section>

		<section class="acp-panel">
			<div class="acp-panel-head">
				<h3 class="acp-panel-title"><i class="fa-duotone fa-brush"></i> {lang('theme_information', 'admin')}</h3>
			</div>
			<div class="acp-kv"><span>{lang('name', 'admin')}</span><span>{$theme.name}</span></div>
			<div class="acp-kv"><span>{lang('author', 'admin')}</span><span>{$theme.author}</span></div>
			{if hasPermission("changeTheme")}
			<div style="margin-top:14px">
				<a href="{$url}admin/theme" class="btn btn-primary btn-sm"><i class="fa-duotone fa-palette"></i> {lang('change_theme', 'admin')}</a>
			</div>
			{/if}
		</section>
	</div>
</div>

<script type="text/javascript">
    var checkSoap = {
        check: function() {
            $.get(Config.URL + "admin/checkSoap", function(data) {
                try {
                    if(data.includes("Something")) {
                        var box = $("#soapcheck");
                        box.show().html('<div class="acp-notice is-danger"><i class="fa-duotone fa-circle-exclamation"></i><div><strong>{lang('oh_no', 'admin')}</strong> &mdash; {lang('realm_has_soap_problem', 'admin')} <a href="' + Config.URL + 'admin/checkSoap" class="alert-link">{lang('details', 'admin')}</a></div></div>');
                    }
                } catch(e) {
                    console.log(e);
                }
            });
        }
    }

    checkSoap.check();
</script>
