<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-puzzle-piece"></i> {lang('modules', 'admin')}</span>
		<h2>{lang('modules', 'admin')}</h2>
		<p>{lang('third_party_modules_warning', 'admin', ["<a href=\"https://github.com/FusionWowCMS/Modules\" target=\"_blank\">{lang('here', 'admin')}</a>"])}</p>
	</div>
</div>

{if hasPermission('uploadModules', 'admin')}
<section class="acp-panel">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-cloud-arrow-up"></i> {lang('uploaded', 'admin')} {lang('module', 'admin')}</h3>
	</div>

	<form class="dropzone files-container acp-dropzone">
		<div class="fallback">
			<i class="fa-duotone fa-cloud-arrow-up fa-3x"></i>
			<input name="module" id="module" type="file">
		</div>
	</form>

	<p class="acp-panel-sub" style="margin-top:14px">{lang('zip_only_supported', 'admin')}</p>
	<p class="acp-panel-sub">{lang('module_zip_structure', 'admin')}</p>

	<div class="preview-container dz-preview uploaded-files">
		<div id="previews">
			<div id="UploaderModule-dropzone-template">
				<div class="UploaderModule-dropzone-info">
					<div class="details">
						<div>
							<span data-dz-name></span> <span data-dz-size></span>
						</div>
						<div class="dz-progress"><span class="dz-upload" data-dz-uploadprogress></span></div>
						<div class="dz-error-message"><span data-dz-errormessage></span></div>
					</div>
				</div>
			</div>
		</div>
	</div>
	<div class="no-files-uploaded acp-empty" style="padding:18px 0 0">
		<i class="fa-duotone fa-box-open"></i>
		<span>{lang('no_modules_uploaded', 'admin')}</span>
	</div>
</section>
{/if}

<div class="acp-grid acp-grid-2">
	<section class="acp-panel" style="margin-bottom:0">
		<div class="acp-panel-head">
			<h3 class="acp-panel-title"><i class="fa-duotone fa-circle-check"></i> {lang('installed_modules', 'admin')}</h3>
			<span class="acp-badge acp-badge-success" id="enabled_count">{count($enabled_modules)}</span>
		</div>

		<div id="enabled_modules" class="acp-grid" style="gap:14px">
			{foreach from=$enabled_modules item=module key=key}
			<article class="acp-module-card">
				<div class="acp-module-head">
					<span class="acp-module-icon"><i class="fa-duotone fa-cube"></i></span>
					<div>
						<h4 class="acp-module-name">{ucfirst($module.name)}</h4>
						<p class="acp-module-meta">{lang('by', 'admin')} <a href="{$module.author.website}" target="_blank">{$module.author.name}</a></p>
					</div>
				</div>
				<p class="acp-module-desc">{$module.description}</p>
				<div class="acp-module-foot">
					<span class="acp-module-meta">{lang('version', 'admin')}: {if isset($module.version)} {$module.version} {else} 1.0.0 {/if} &middot; {lang('date', 'admin')}: {if isset($module.date)} {$module.date} {else} 1.0.0 {/if}</span>
					<div class="pull-right acp-toolbar">
						{if $module.has_configs && hasPermission("editModuleConfigs")}
							<a class="btn btn-secondary btn-sm" href="{$url}admin/edit/{$key}"><i class="fa-duotone fa-sliders"></i> {lang('edit_configs', 'admin')}</a>
						{/if}
						{if hasPermission("toggleModules")}
							<a href="javascript:void(0)" onClick="Modules.disableModule('{$key}', this);" class="btn btn-danger btn-sm"><i class="fa-duotone fa-power-off"></i> {lang('disable', 'admin')}</a>
						{/if}
					</div>
				</div>
			</article>
			{/foreach}
		</div>
	</section>

	<section class="acp-panel" style="margin-bottom:0">
		<div class="acp-panel-head">
			<h3 class="acp-panel-title"><i class="fa-duotone fa-circle-pause"></i> {lang('disabled_modules', 'admin')}</h3>
			<span class="acp-badge acp-badge-danger" id="disabled_count">{count($disabled_modules)}</span>
		</div>

		<div id="disabled_modules" class="acp-grid" style="gap:14px">
			{foreach from=$disabled_modules item=module key=key}
			<article class="acp-module-card">
				<div class="acp-module-head">
					<span class="acp-module-icon" style="background:var(--acp-surface-3);color:var(--acp-text-soft);box-shadow:none"><i class="fa-duotone fa-cube"></i></span>
					<div>
						<h4 class="acp-module-name">{ucfirst($module.name)}</h4>
						<p class="acp-module-meta">{lang('by', 'admin')} <a href="{$module.author.website}" target="_blank">{$module.author.name}</a></p>
					</div>
				</div>
				<p class="acp-module-desc">{$module.description}</p>
				<div class="acp-module-foot">
					<span class="acp-module-meta">{lang('version', 'admin')}: {if isset($module.version)} {$module.version} {else} 1.0.0 {/if} &middot; {lang('date', 'admin')}: {if isset($module.date)} {$module.date} {else} 2023.01.01 {/if}</span>
					<div class="pull-right acp-toolbar">
						{if $module.has_configs && hasPermission("editModuleConfigs")}
							<a class="btn btn-secondary btn-sm" href="{$url}admin/edit/{$key}"><i class="fa-duotone fa-sliders"></i> {lang('edit_configs', 'admin')}</a>
						{/if}
						{if hasPermission("toggleModules")}
							<a href="javascript:void(0)" onClick="Modules.enableModule('{$key}', this);" class="btn btn-success btn-sm"><i class="fa-duotone fa-power-off"></i> {lang('enable', 'admin')}</a>
						{/if}
					</div>
				</div>
			</article>
			{/foreach}
		</div>
	</section>
</div>

<script>
    Dropzone.autoDiscover = false;
	$(window).on('load', function() {
		UploaderModule.init();
	});
</script>
