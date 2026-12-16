<div class="acp-cache-grid">
	<article class="acp-cache-card">
		<div class="acp-cache-icon acp-cache-icon-item"><i class="fa-duotone fa-box"></i></div>
		<div class="acp-cache-info">
			<span class="acp-cache-label">{lang('item_cache', 'admin')}</span>
			<span class="acp-cache-value" id="row_item">{lang('files_count', 'admin', [$item.files])} ({$item.sizeString})</span>
		</div>
		<button type="button" class="btn btn-secondary btn-sm" onClick="Fusion_Cache.clear('item')" title="{lang('clear_item_cache', 'admin')}">
			<i class="fa-duotone fa-broom"></i>
		</button>
	</article>

	<article class="acp-cache-card">
		<div class="acp-cache-icon acp-cache-icon-website"><i class="fa-duotone fa-globe"></i></div>
		<div class="acp-cache-info">
			<span class="acp-cache-label">{lang('website_cache', 'admin')}</span>
			<span class="acp-cache-value" id="row_website">{lang('files_count', 'admin', [$website.files])} ({$website.sizeString})</span>
		</div>
		<button type="button" class="btn btn-secondary btn-sm" onClick="Fusion_Cache.clear('website')" title="{lang('clear_website_cache', 'admin')}">
			<i class="fa-duotone fa-broom"></i>
		</button>
	</article>

	<article class="acp-cache-card">
		<div class="acp-cache-icon acp-cache-icon-theme"><i class="fa-duotone fa-brush"></i></div>
		<div class="acp-cache-info">
			<span class="acp-cache-label">{lang('theme_minify_cache', 'admin')}</span>
			<span class="acp-cache-value" id="row_theme">{lang('files_count', 'admin', [$theme.files])} ({$theme.sizeString})</span>
		</div>
		<button type="button" class="btn btn-secondary btn-sm" onClick="Fusion_Cache.clear('theme')" title="{lang('clear_theme_cache', 'admin')}">
			<i class="fa-duotone fa-broom"></i>
		</button>
	</article>
</div>

<div class="acp-cache-total">
	<div class="acp-cache-total-info">
		<i class="fa-duotone fa-chart-pie-simple"></i>
		<span>{lang('total', 'admin')}</span>
	</div>
	<div class="acp-cache-total-value" id="row_total"><b>{lang('files_count', 'admin', [$total.files])} ({$total.size})</b></div>
	<div class="acp-cache-total-actions">
		<button type="button" class="btn btn-secondary btn-sm" onClick="Fusion_Cache.clear('all')">
			<i class="fa-duotone fa-trash-can"></i> {lang('clear_all_cache', 'admin')}
		</button>
	</div>
</div>
