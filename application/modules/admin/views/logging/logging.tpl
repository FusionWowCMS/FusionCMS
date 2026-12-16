<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-scroll"></i> {lang('admin_website_logs', 'admin')}</span>
		<h2>{lang('logs', 'admin')}</h2>
	</div>
</div>

<section class="acp-panel acp-panel-flush">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-scroll"></i> {lang('logs', 'admin')}</h3>
	</div>
	<div class="acp-panel-body">
		<form class="acp-log-toolbar" onSubmit="Logging.search(); return false">
			<div class="acp-log-toolbar-module">
				<select id="module" name="module" class="form-control acp-input w-full">
					<option selected="selected" value="">{lang('all_modules', 'admin')}</option>
					{foreach from=$modules item=module key=key}
						<option value="{$key}">{ucfirst($key)}</option>
					{/foreach}
				</select>
			</div>
			<div class="acp-log-toolbar-search">
				<div class="input-group">
					<input class="form-control acp-input" type="text" name="search" id="search" placeholder="{lang('search_logs_placeholder', 'admin')}">
					<button class="btn btn-primary" type="submit"><i class="fa-duotone fa-magnifying-glass"></i> {lang('search', 'admin')}</button>
				</div>
			</div>
		</form>

		<div id="log_list" class="acp-log-list">
			{if $logs}
			<div class="acp-table-wrap">
				<table class="table table-hover mb-0 acp-log-table">
					<thead>
						<tr>
							<th>{lang('module', 'admin')}</th>
							<th>{lang('date', 'admin')}</th>
							<th>{lang('ip', 'admin')}</th>
							<th>{lang('user', 'admin')}</th>
							<th class="text-center">{lang('status', 'admin')}</th>
							<th>{lang('message', 'admin')}</th>
						</tr>
					</thead>
					<tbody>
					{foreach from=$logs item=log}
						<tr>
							<td><span class="acp-badge acp-badge-primary">{ucfirst($log.module)}</span></td>
							<td style="white-space:nowrap">{date("Y-m-d H:i:s", $log.time)}</td>
							<td><code class="acp-mono">{$log.ip}</code></td>
							<td>
								{if $log.user_id == 0}
									{lang('guest', 'admin')}
								{else}
									<a data-toggle="tooltip" title="{lang('view_profile', 'admin')}" href="../profile/{$log.user_id}" target="_blank">{$CI->user->getUsername($log.user_id)}</a>
								{/if}
							</td>
							<td class="text-center">
							{if $log.status == 'succeed'}
								<span class="text-success" title="succeed"><i class="fa-regular fa-circle-check fa-xl"></i></span>
							{else}
								<span class="text-danger" title="failed"><i class="fa-regular fa-circle-xmark fa-xl"></i></span>
							{/if}
							</td>
							<td class="acp-log-message">
								{$log.message}
								{if $log.custom}
									<span class="acp-log-custom">
									{foreach $log.custom as $key => $value}
										<b>{ucfirst($key)}</b>:
										{foreach $value as $subKey => $subValue}
											{if $subKey == 'old'}
												{$subValue} &rarr;
											{elseif $subKey == 'new'}
												{$subValue}
											{else}
												{$subValue}
											{/if}
										{/foreach}<br>
									{/foreach}
									</span>
								{/if}
							</td>
						</tr>
					{/foreach}
					</tbody>
				</table>
			</div>
			<div id="show_more_count" class="mt-3" {if $show_more <= 0}style="display:none;"{/if}>
				<a id="button_log_count" class="btn btn-secondary w-full" onClick="Logging.loadMore();">{lang('show_more_count', 'admin', [$show_more])}</a>
				<input type="hidden" id="js_load_more" value="{$show_more}"/>
			</div>
			{/if}
		</div>
	</div>
</section>
