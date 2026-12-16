{if hasPermission("toggleMessage")}
<section class="acp-panel">
	<div class="acp-panel-head">
		<div>
			<h3 class="acp-panel-title"><i class="fa-duotone fa-bullhorn"></i> {lang('message', 'admin')}</h3>
			<p class="acp-panel-sub">{lang('message_help', 'admin')}</p>
		</div>
	</div>

	<form onSubmit="Settings.submitMessage(this);return false">
		<div class="acp-form-grid">
			<div class="acp-field">
				<label for="message_enabled">{lang('global_maintenance_message', 'admin')}</label>
				<select class="form-select acp-select" id="message_enabled" name="message_enabled">
					<option value="true" {if $message_enabled}selected{/if}>{lang('enabled', 'admin')}</option>
					<option value="false" {if !$message_enabled}selected{/if}>{lang('disabled', 'admin')}</option>
				</select>
			</div>

			<div class="acp-field">
				<label for="message_headline_size">{lang('headline_size_default', 'admin')}</label>
				<input class="form-control acp-input" type="text" id="message_headline_size" name="message_headline_size" value="56" onKeyUp="Settings.liveUpdate(this, 'headline_size')">
			</div>

			<div class="acp-field acp-span-2">
				<label for="message_headline">{lang('headline', 'admin')}</label>
				<input class="form-control acp-input" type="text" id="message_headline" name="message_headline" value="{lang('maintenance', 'admin')}" onKeyUp="Settings.liveUpdate(this, 'headline')">
			</div>

			<div class="acp-field acp-span-2">
				<label for="message_text">{lang('message', 'admin')}</label>
				<textarea class="form-control acp-input" id="message_text" name="message_text" rows="8" onKeyUp="Settings.liveUpdate(this, 'text')">{lang('maintenance_message', 'admin')}</textarea>
			</div>
		</div>

		<div class="acp-toolbar" style="margin-top:18px">
			<button type="submit" class="btn btn-primary"><i class="fa-duotone fa-floppy-disk"></i> {lang('save_message', 'admin')}</button>
		</div>
	</form>
</section>
{/if}

<section class="acp-panel">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-eye"></i> {lang('preview', 'admin')}</h3>
	</div>
	<div style="text-align:center;padding:10px 0">
		<h3 id="live_headline" style="font-size:56px;font-weight:800;color:var(--acp-text)">{lang('maintenance', 'admin')}</h3>
		<p id="live_text" style="color:var(--acp-text-soft)">{lang('maintenance_message', 'admin')}</p>
	</div>
</section>
