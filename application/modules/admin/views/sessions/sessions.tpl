{if $sessions}
	{assign var=session_count value=$sessions|count}
{else}
	{assign var=session_count value=0}
{/if}

<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-users-viewfinder"></i> {lang('admin_active_sessions', 'admin')}</span>
		<h2>{lang('admin_active_sessions', 'admin')}</h2>
		<p>{lang('users_past_30_minutes', 'admin', [$session_count])}</p>
	</div>
	<div class="acp-toolbar">
		<button type="button" class="btn btn-secondary" onClick="Session.delete()">
			<i class="fa-duotone fa-trash-can"></i> {lang('clear_sessions', 'admin')}
		</button>
	</div>
</div>

<section class="acp-panel acp-panel-flush">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-users-viewfinder"></i> {lang('admin_active_sessions', 'admin')}</h3>
		<span class="acp-badge acp-badge-primary">{$session_count}</span>
	</div>
	<div class="acp-panel-body">
		<table class="table table-hover" id="sessions_table" style="width:100%">
			<thead>
				<tr>
					<th scope="col">{lang('time', 'admin')}</th>
					<th scope="col">{lang('name', 'admin')}</th>
					<th scope="col">{lang('ip', 'admin')}</th>
					<th scope="col">{lang('browser', 'admin')}</th>
					<th scope="col">{lang('os', 'admin')}</th>
				</tr>
			</thead>
			<tbody>
				{if $sessions}
					{foreach from=$sessions item=visitor}
						<tr>
							<td>{$visitor.date}</td>
							<td>
								{if isset($visitor.nickname)}
									<a href="{$url}profile/{$visitor.uid}" target="_blank">{$visitor.nickname}</a>
								{else}
									<span class="acp-badge">{lang('guest', 'admin')}</span>
								{/if}
							</td>
							<td><code class="acp-mono">{$visitor.ip_address}</code></td>
							<td>
								<span class="acp-session-cell">
									<img src="{$url}application/images/browsers/{$visitor.browser}.png" alt="" onerror="this.style.display='none'">
									{ucfirst($visitor.browserName)}
								</span>
							</td>
							<td>
								<span class="acp-session-cell">
									<img src="{$url}application/images/platforms/{$visitor.os}.png" alt="" onerror="this.style.display='none'">
									{ucfirst($visitor.osName)}
								</span>
							</td>
						</tr>
					{/foreach}
				{/if}
			</tbody>
		</table>
	</div>
</section>

<script>
$(document).ready(function() {
	$('#sessions_table').DataTable({
		"order": [[0, "desc"]],
		"pageLength": 10,
		"language": {
			"search": "",
			"searchPlaceholder": "Search sessions..."
		}
	});
});
</script>
