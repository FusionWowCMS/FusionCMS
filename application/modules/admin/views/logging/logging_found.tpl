<div class="acp-table-wrap mt-3">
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
					<span class="text-success"><i class="fa-regular fa-circle-check fa-xl"></i></span>
				{else}
					<span class="text-danger"><i class="fa-regular fa-circle-xmark fa-xl"></i></span>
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
<span id="show_more_count" {if $show_more <= 0}style="display:none;"{/if}>
	<a id="button_log_count" class="btn btn-secondary w-full mt-3" onClick="Logging.loadMore(); return false;">{lang('show_more_count', 'admin', [$show_more])}</a>
	<input type="hidden" id="js_load_more" value="{$show_more}">
</span>
