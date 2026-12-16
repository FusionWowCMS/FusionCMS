<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-palette"></i> {lang('change_theme', 'admin')}</span>
		<h2>{lang('change_theme', 'admin')}</h2>
	</div>
</div>

<section class="acp-panel acp-theme-banner-panel">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-images"></i> {lang('change_theme', 'admin')}</h3>
		<span class="acp-badge acp-badge-primary"><i class="fa-duotone fa-layer-group"></i> {count($themes)} themes</span>
	</div>
	<div class="acp-theme-strip" id="theme_list">
		{foreach from=$themes item=manifest key=id}
		<div class="acp-theme-slide {if $manifest.folderName == $current_theme}is-current{/if}" onClick="Theme.select('{strtolower($manifest.folderName)}')">
			<div class="acp-theme-slide-shot">
				<img src="{$url}application/themes/{$manifest.folderName}/{$manifest.screenshot}" alt="{ucfirst($manifest.name)}" loading="lazy" onerror="this.style.display='none';this.parentNode.classList.add('is-empty');">
				<span class="acp-theme-slide-name">{ucfirst($manifest.name)}</span>
				{if $manifest.folderName == $current_theme}
					<span class="acp-badge acp-badge-success acp-theme-slide-badge"><i class="fa-duotone fa-circle-check"></i> {lang('current', 'admin')}</span>
				{/if}
			</div>
		</div>
		{/foreach}
	</div>
</section>

<div class="acp-grid acp-grid-3">
	{foreach from=$themes item=manifest key=id}
	<article class="acp-theme-card">
		<div class="acp-theme-shot">
			<img src="{$url}application/themes/{$manifest.folderName}/{$manifest.screenshot}" alt="{ucfirst($manifest.name)}" loading="lazy" onClick="Theme.select('{strtolower($manifest.folderName)}')" style="cursor:pointer" onerror="this.style.display='none';this.parentNode.classList.add('is-empty');"/>
			{if $manifest.folderName == $current_theme}
				<span class="acp-badge acp-badge-success" style="position:absolute;top:12px;inset-inline-start:12px"><i class="fa-duotone fa-circle-check"></i> {lang('current', 'admin')}</span>
			{/if}
		</div>
		<div class="acp-theme-body">
			<div>
				<h4 class="acp-module-name">{ucfirst($manifest.name)}</h4>
				<p class="acp-module-meta">{lang('author', 'admin')}: {$manifest.author} &middot; {lang('version', 'admin')}: {if isset($manifest.version)} {$manifest.version} {else} 1.0.0 {/if} &middot; {lang('date', 'admin')}: {if isset($manifest.date)} {$manifest.date} {else} 2023-01-01 {/if}</p>
			</div>
			<div class="acp-toolbar">
				{if $manifest.website}
				<a target="_blank" rel="noopener" href="{$manifest.website}" class="btn btn-secondary btn-sm"><i class="fa-duotone fa-globe"></i> {lang('website', 'admin')}</a>
				{/if}
				{if $manifest.folderName == $current_theme}
					<button type="button" class="btn btn-primary btn-sm" disabled><i class="fa-duotone fa-check"></i> {lang('current', 'admin')}</button>
				{else}
					<button type="button" onClick="Theme.select('{strtolower($manifest.folderName)}');" class="btn btn-primary btn-sm"><i class="fa-duotone fa-wand-magic-sparkles"></i> {lang('enable', 'admin')}</button>
				{/if}
				{if $manifest.has_configs}
					<a href="theme/edit/{$manifest.folderName}" class="btn btn-secondary btn-sm"><i class="fa-duotone fa-sliders"></i> {lang('edit_config', 'admin')}</a>
				{/if}
			</div>
		</div>
	</article>
	{/foreach}
</div>
