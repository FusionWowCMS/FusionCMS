<div class="acp-updater">
	<section class="acp-updater-hero">
		<div class="acp-updater-hero-text">
			<span class="acp-updater-eyebrow"><i class="fa-duotone fa-cloud-arrow-down"></i> {lang('admin_updater', 'admin')}</span>
			<h2>{lang('admin_updater', 'admin')}</h2>
			<div class="acp-updater-meta">
				<span><i class="fa-duotone fa-clock"></i> {lang('last_checked', 'admin', [$last_checked])}</span>
				<span><i class="fa-duotone fa-rotate"></i> {lang('last_updated', 'admin', [($last_updated) ? $last_updated : lang('never', 'admin')])}</span>
			</div>
		</div>
		<div class="acp-updater-hero-actions">
			<a href="{$releases_url}" target="_blank" class="btn btn-secondary">
				<i class="fa-brands fa-github"></i> {lang('view_on_github', 'admin')}
			</a>
			{if $response.available}
			<button type="button" class="btn btn-light acp-updater-install" __update_install_button__>
				<i class="fa-duotone fa-download"></i>
				<span>{lang('install_updates', 'admin')}</span>
				<span class="spinner-border spinner-border-sm" role="status" style="display: none;" __update_install_button_spinner__><span class="sr-only">{lang('loading', 'admin')}</span></span>
			</button>
			{/if}
		</div>
	</section>

	<div class="acp-updater-status {if $response.available}is-available{else}is-ok{/if}">
		<span class="acp-updater-status-icon">
			<i class="fa-duotone {if $response.available}fa-bell{else}fa-circle-check{/if}"></i>
		</span>
		<div class="acp-updater-status-text">
			{if $response.available}
			<strong>{lang('updates_available', 'admin', [count($response.packages)])}</strong>
			<p>{lang('available_updates', 'admin', [count($response.packages)])}</p>
			{else}
			<strong>{$response.message}</strong>
			{/if}
		</div>
	</div>

	<div class="acp-updater-cols">
		<div class="acp-updater-main">
			{if $response.available}
			<section class="acp-panel">
				<div class="acp-panel-head">
					<h3 class="acp-panel-title"><i class="fa-duotone fa-box-open"></i> {lang('available_updates', 'admin', [count($response.packages)])}</h3>
					<span class="acp-badge acp-badge-primary"><i class="fa-duotone fa-arrow-up"></i> {count($response.packages)}</span>
				</div>
				<div class="acp-updater-packages">
					{foreach from=$response.packages key=key item=item}
					<article class="acp-updater-package">
						<div class="acp-updater-package-head">
							<span class="acp-updater-package-icon"><i class="fa-duotone fa-cube"></i></span>
							<div class="acp-updater-package-title">
								<span class="acp-badge acp-badge-primary">v{$key}</span>
								<strong>{$item.release.name}</strong>
							</div>
							<a href="{$item.release.html_url}" target="_blank" class="btn btn-secondary btn-sm">
								<i class="fa-brands fa-github"></i> {lang('view', 'admin')}
							</a>
						</div>
						<div class="acp-updater-package-meta">
							<span><i class="fa-duotone fa-user"></i> {lang('author', 'admin')}: <a href="{$item.asset.author.html_url}" target="_blank">{$item.asset.author.name}</a></span>
							<span><i class="fa-duotone fa-calendar-plus"></i> {lang('created_at', 'admin')}: {$item.asset.created_at}</span>
							<span><i class="fa-duotone fa-calendar-check"></i> {lang('updated_at', 'admin')}: {$item.asset.updated_at}</span>
						</div>
					</article>
					{/foreach}
				</div>
			</section>
			{/if}

			<section class="acp-panel acp-updater-trace" style="display: none;" __update_trace___>
				<div class="acp-panel-head">
					<h3 class="acp-panel-title"><i class="fa-duotone fa-terminal"></i> {lang('trace_installation', 'admin')}</h3>
					<span class="acp-badge acp-badge-primary"><i class="fa-duotone fa-spinner fa-spin"></i> {lang('trace', 'admin')}</span>
				</div>
				<div class="acp-updater-trace-body">
					<textarea class="acp-updater-trace-area" rows="15" readonly __update_trace_textarea__>{lang('working', 'admin')}</textarea>
				</div>
			</section>

			<section class="acp-panel">
				<div class="acp-panel-head">
					<h3 class="acp-panel-title"><i class="fa-duotone fa-scroll"></i> {lang('update_logs', 'admin')}</h3>
					{if $logs && $logs|is_array}
					<span class="acp-badge acp-badge-info"><i class="fa-duotone fa-file-lines"></i> {count($logs)}</span>
					{/if}
				</div>
				{if $logs && $logs|is_array}
					{$first = true}
					<ul id="logs-tab" class="nav nav-tabs acp-updater-log-tabs" role="tablist">
						{foreach from=$logs key=key item=item}
						<li class="nav-item" role="presentation">
							<button class="nav-link {if $first}active{/if}" id="logs-{$key}-tab" data-bs-toggle="pill" data-bs-target="#logs-{$key}" type="button" role="tab" aria-controls="logs-{$key}" aria-selected="{if $first}true{else}false{/if}">
								<i class="fa-duotone fa-calendar-day"></i> {$key}
							</button>
						</li>
						{$first = false}
						{/foreach}
					</ul>
					{$first = true}
					<div id="logs-tabContent" class="tab-content acp-updater-log-content">
						{foreach from=$logs key=key item=item}
						<div class="tab-pane fade {if $first}show active{/if}" id="logs-{$key}" role="tabpanel" aria-labelledby="logs-{$key}-tab" tabindex="0">
							<textarea class="acp-updater-log-area" rows="20" readonly>{$item}</textarea>
						</div>
						{$first = false}
						{/foreach}
					</div>
				{else}
					<div class="acp-empty"><i class="fa-duotone fa-scroll"></i><p>{lang('no_logs_available', 'admin')}</p></div>
				{/if}
			</section>
		</div>

		<div class="acp-updater-side">
			<section class="acp-panel">
				<div class="acp-panel-head">
					<h3 class="acp-panel-title"><i class="fa-duotone fa-layer-group"></i> {lang('frameworks_info', 'admin')}</h3>
				</div>
				<div class="acp-kv"><span>{lang('fusioncms', 'admin')}</span><span>v{$cms_version}</span></div>
				<div class="acp-kv"><span>{lang('smarty', 'admin')}</span><span>v{$smarty_version}</span></div>
				<div class="acp-kv"><span>{lang('codeigniter', 'admin')}</span><span>v{$ci_version}</span></div>
			</section>

			<section class="acp-panel">
				<div class="acp-panel-head">
					<h3 class="acp-panel-title"><i class="fa-duotone fa-server"></i> {lang('server_info', 'admin')}</h3>
				</div>
				<div class="acp-kv"><span>{lang('software', 'admin')}</span><span>{$server_software}</span></div>
				<p class="acp-panel-sub acp-updater-chips-title">{lang('modules', 'admin')}</p>
				<div class="acp-updater-chips">
					{if $server_modules && $server_modules|is_array}
						{foreach from=$server_modules key=key item=item}
						<span class="acp-badge acp-badge-info">{$item}</span>
						{/foreach}
					{else}
						<span class="acp-panel-sub">{lang('unable_list_server_modules', 'admin')}</span>
					{/if}
				</div>
			</section>

			<section class="acp-panel">
				<div class="acp-panel-head">
					<h3 class="acp-panel-title"><i class="fa-brands fa-php"></i> {lang('php_info', 'admin')}</h3>
				</div>
				<div class="acp-kv"><span>{lang('version', 'admin')}</span><span>{$php_version}</span></div>
				<p class="acp-panel-sub acp-updater-chips-title">{lang('extensions', 'admin')}</p>
				<div class="acp-updater-chips">
					{if $php_extensions && $php_extensions|is_array}
						{foreach from=$php_extensions key=key item=item}
						<span class="acp-badge acp-badge-primary">{$item}</span>
						{/foreach}
					{else}
						<span class="acp-panel-sub">{lang('unable_list_php_extensions', 'admin')}</span>
					{/if}
				</div>
			</section>
		</div>
	</div>
</div>
