<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-database"></i> {lang('admin_manage_cache', 'admin')}</span>
		<h2>{lang('admin_manage_cache', 'admin')}</h2>
		<p>{lang('cache_description', 'admin')}</p>
	</div>
	{if hasPermission("emptyCache")}
	<div class="acp-toolbar">
		<button type="button" class="btn btn-secondary" onClick="Fusion_Cache.clear('item')"><i class="fa-duotone fa-box"></i> {lang('clear_item_cache', 'admin')}</button>
		<button type="button" class="btn btn-secondary" onClick="Fusion_Cache.clear('website')"><i class="fa-duotone fa-globe"></i> {lang('clear_website_cache', 'admin')}</button>
		<button type="button" class="btn btn-secondary" onClick="Fusion_Cache.clear('theme')"><i class="fa-duotone fa-brush"></i> {lang('clear_theme_cache', 'admin')}</button>
		<button type="button" class="btn btn-primary" onClick="Fusion_Cache.clear('all')"><i class="fa-duotone fa-trash-can"></i> {lang('clear_all_cache', 'admin')}</button>
	</div>
	{/if}
</div>

<section class="acp-panel acp-cache-panel">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-boxes-stacked"></i> {lang('cache', 'admin')}</h3>
		<span class="acp-badge acp-badge-primary"><i class="fa-duotone fa-bolt"></i> Live</span>
	</div>
	<div id="cache_data" class="acp-cache-data">
		<div class="acp-cache-loading">
			<i class="fa-duotone fa-spinner fa-spin fa-2x"></i>
			<span>{lang('loading_cache', 'admin')}<span id="loading_dots">...</span></span>
		</div>
	</div>
</section>

<script type="text/javascript">
	$(document).ready(function()
	{
		function checkIfLoaded()
		{
			if(typeof Fusion_Cache != "undefined")
			{
				Fusion_Cache.load();
			}
			else
			{
				setTimeout(checkIfLoaded, 50);
			}
		}
		checkIfLoaded();
	});
</script>
