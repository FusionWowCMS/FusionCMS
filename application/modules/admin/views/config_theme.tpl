{foreach from=$configs item=config key=title}
<section class="acp-panel">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-file-code"></i> {$title}.php</h3>
	</div>

	{if array_key_exists('force_code_editor', $config) && $config['force_code_editor']}
		<form role="form" onSubmit="Settings.submitThemeConfigSource('{$themeName}', '{$title}');return false" id="advanced_{$title}">
			<div class="acp-field" style="margin-bottom:14px">
				<label for="source_{$title}">{lang('source_code', 'admin')}</label>
				<textarea class="form-control acp-input w-full" id="source_{$title}" name="source_{$title}" rows="15" spellcheck="false">{$config.source}</textarea>
			</div>
			<button type="submit" class="btn btn-primary"><i class="fa-duotone fa-floppy-disk"></i> {lang('save_config', 'admin')}</button>
		</form>
	{else}
		<div class="acp-toolbar" style="margin-bottom:16px">
			<button class="btn btn-secondary" href="javascript:void(0)" onClick="Settings.toggleSource('{$title}', this)"><i class="fa-duotone fa-code"></i> {lang('edit_source_code_advanced', 'admin')}</button>
		</div>

		<form role="form" onSubmit="Settings.submitThemeConfigSource('{$themeName}', '{$title}');return false" id="advanced_{$title}" style="display:none;">
			<div class="acp-field" style="margin-bottom:14px">
				<label for="source_{$title}">{lang('source_code', 'admin')}</label>
				<textarea class="form-control acp-input w-full" id="source_{$title}" name="source_{$title}" rows="15" spellcheck="false">{$config.source}</textarea>
			</div>
			<button type="submit" class="btn btn-primary"><i class="fa-duotone fa-floppy-disk"></i> {lang('save_config', 'admin')}</button>
		</form>

		<form role="form" onSubmit="Settings.submitThemeConfig(this, '{$themeName}', '{$title}');return false" id="gui_{$title}">
			<div class="acp-form-grid">
				{foreach from=$config item=option key=label}
					{if $label != "source" && $label != "__comments"}
					<div class="acp-field">
						<label for="{$label}">
							{ucfirst(preg_replace("/_/", " ", $label))}
							{if isset($config.__comments[$label])}
								<i class="fa fa-question-circle text-muted" data-toggle="tooltip" title="{$config.__comments[$label]|escape}"></i>
							{/if}
						</label>
						{if $option|is_array}
							<div class="chip-input-wrapper" data-name="{$label}" style="display:flex;flex-wrap:wrap;gap:6px;padding:8px;border:1px solid var(--acp-border-strong);border-radius:10px;background:var(--acp-surface-2)">
								{foreach from=$option item=item}
									{if !$item|is_array}
									<div class="chip">
										<span>{$item}</span>
										<button type="button" class="remove-chip" onclick="this.parentElement.remove()">×</button>
										<input type="hidden" name="{$label}[]" value="{$item}" />
									</div>
									{/if}
								{/foreach}
								<input type="text" class="chip-input form-control acp-input" placeholder="{lang('type_press_enter', 'admin')}" onkeydown="ChipInput.handleKey(event, this, '{$label}')" />
							</div>
						{elseif $option === true || $option === false}
							<select class="form-select acp-select" id="{$label}" name="{$label}">
								<option value="true" {if $option === true}selected{/if}>{lang('yes', 'admin')}</option>
								<option value="false" {if $option === false}selected{/if}>{lang('no', 'admin')}</option>
							</select>
						{else}
							<input class="form-control acp-input" {if $option|is_numeric}type="number" step="any" {else}type="text"{/if} id="{$label}" name="{$label}" value="{$option}" />
						{/if}
					</div>
					{/if}
				{/foreach}
			</div>

			<div class="acp-toolbar" style="margin-top:18px">
				<button type="submit" class="btn btn-primary"><i class="fa-duotone fa-floppy-disk"></i> {lang('save_config_titlecase', 'admin')}</button>
			</div>
		</form>
	{/if}
</section>
{/foreach}
