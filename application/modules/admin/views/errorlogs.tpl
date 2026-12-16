<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-bug"></i> {lang('admin_error_logs', 'admin')}</span>
		<h2>{lang('admin_error_logs', 'admin')}</h2>
	</div>
	<div class="acp-toolbar">
		<span class="acp-badge acp-badge-primary"><i class="fa-duotone fa-file-lines"></i> {$files|count} files</span>
		{if $logs}<span class="acp-badge"><i class="fa-duotone fa-list"></i> {$logs|count} entries</span>{/if}
	</div>
</div>

<div class="acp-errorlogs-layout">
	<aside class="acp-panel acp-errorlogs-files">
		<div class="acp-panel-head">
			<h3 class="acp-panel-title"><i class="fa-duotone fa-folder-open"></i> {lang('admin_error_logs', 'admin')}</h3>
		</div>
		<div class="acp-errorlogs-file-list">
			{if $logs && $files}
				{foreach from=$files item=file}
				<a href="?f={base64_encode($file)}" class="acp-errorlogs-file {if $currentFile == $file}is-active{/if}" title="{$file}">
					<i class="fa-duotone fa-file-lines"></i>
					<span>{$file}</span>
				</a>
				{/foreach}
			{else}
				<span class="acp-empty" style="padding:18px 8px"><i class="fa-duotone fa-folder-open"></i>{lang('no_log_files_found', 'admin')}</span>
			{/if}
		</div>
	</aside>

	<section class="acp-panel acp-panel-flush acp-errorlogs-main">
		<div class="acp-panel-head">
			<h3 class="acp-panel-title"><i class="fa-duotone fa-terminal"></i> {$currentFile|default:'Error log'}</h3>
		</div>
		{if $logs}
		<div class="acp-table-wrap" style="border:0;border-radius:0">
			<table id="table-log" class="table table-striped acp-errorlog-table">
				<thead>
					<tr>
						<th style="width:120px">{lang('level', 'admin')}</th>
						<th style="width:190px">{lang('date', 'admin')}</th>
						<th>{lang('content', 'admin')}</th>
					</tr>
				</thead>
				<tbody>
					{foreach from=$logs key=key item=log}
					<tr>
						<td>
							<span class="acp-log-level acp-log-{$log.class}">
								<i class="{$log.icon}" aria-hidden="true"></i> {$log.level}
							</span>
						</td>
						<td class="acp-mono" style="white-space:nowrap">{$log.date}</td>
						<td class="acp-log-content">
							{if array_key_exists('extra', $log)}
							<button type="button" class="btn btn-secondary btn-sm acp-log-expand" data-target="stack{$key}" title="Show details">
								<i class="fa-duotone fa-angles-down"></i>
							</button>
							{/if}
							<span class="acp-log-text">{$log.content}</span>
							{if array_key_exists('extra', $log)}
							<div class="acp-log-extra" id="stack{$key}" style="display:none">{$log.extra}</div>
							{/if}
						</td>
					</tr>
					{/foreach}
				</tbody>
			</table>
		</div>
		{else}
		<div class="acp-empty">
			<i class="fa-duotone fa-file-circle-check"></i>
			{lang('no_log_files_found', 'admin')}
		</div>
		{/if}
	</section>
</div>

<script>
$(document).ready(function () {
	$('#table-log').DataTable({
		"order": [],
		"pageLength": 10,
		"stateSave": true,
		"stateSaveCallback": function (settings, data) {
			try { window.localStorage.setItem("acp_errorlogs_dt", JSON.stringify(data)); } catch (e) {}
		},
		"stateLoadCallback": function (settings) {
			try {
				var data = JSON.parse(window.localStorage.getItem("acp_errorlogs_dt"));
				if (data) data.start = 0;
				return data;
			} catch (e) { return null; }
		}
	});

	$('#table-log').on('click', '.acp-log-expand', function () {
		var $btn = $(this);
		$('#' + $btn.data('target')).slideToggle(150, function () {
			$btn.find('i').toggleClass('fa-angles-down fa-angles-up');
		});
	});
});
</script>
