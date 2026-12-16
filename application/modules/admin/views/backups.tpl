<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-hard-drive"></i> {lang('backups', 'admin')}</span>
		<h2>{lang('backups', 'admin')}</h2>
	</div>
</div>

<div class="acp-grid acp-grid-2" style="align-items:start">
	<section class="acp-panel" style="margin-bottom:0">
		<div class="acp-panel-head">
			<h3 class="acp-panel-title"><i class="fa-duotone fa-sliders"></i> {lang('general', 'admin')}</h3>
		</div>

		<form onSubmit="Backups.saveSettings(); return false">
			<div class="acp-form-grid">
				<div class="acp-field">
					<label for="auto_backups">{lang('auto_generate', 'admin')}</label>
					<select class="form-select acp-select" id="auto_backups" name="auto_backups" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}>
						<option value="true" {if $config.auto_backups}selected{/if}>{lang('yes', 'admin')}</option>
						<option value="false" {if !$config.auto_backups}selected{/if}>{lang('no', 'admin')}</option>
					</select>
				</div>

				<div class="acp-field">
					<label for="backups_max_keep">{lang('max_keep', 'admin')}</label>
					<div data-plugin-spinner>
						<div class="input-group">
							<input class="spinner-input form-control acp-input" type="text" id="backups_max_keep" name="backups_max_keep" value="{$config.backups_max_keep}" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}>
							<div class="spinner-buttons btn-group-vertical">
								<button type="button" class="btn spinner-up btn-xs btn-default" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}><i class="fa-duotone fa-angle-up"></i></button>
								<button type="button" class="btn spinner-down btn-xs btn-default" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}><i class="fa-duotone fa-angle-down"></i></button>
							</div>
						</div>
					</div>
				</div>

				<div class="acp-field">
					<label for="backups_interval">{lang('interval', 'admin')}</label>
					<div data-plugin-spinner>
						<div class="input-group">
							<input class="spinner-input form-control acp-input" type="text" id="backups_interval" name="backups_interval" value="{$config.backups_interval}" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}>
							<div class="spinner-buttons btn-group-vertical">
								<button type="button" class="btn spinner-up btn-xs btn-default" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}><i class="fa-duotone fa-angle-up"></i></button>
								<button type="button" class="btn spinner-down btn-xs btn-default" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}><i class="fa-duotone fa-angle-down"></i></button>
							</div>
						</div>
					</div>
				</div>

				<div class="acp-field">
					<label for="backups_time">{lang('interval', 'admin')}</label>
					<select class="form-select acp-select" id="backups_time" name="backups_time" {if !hasPermission("editBackupSettings", "admin")}disabled{/if}>
						<option value="hour" {if $config.backups_time == "hour"}selected{/if}>{lang('hours', 'admin')}</option>
						<option value="day" {if $config.backups_time == "day"}selected{/if}>{lang('days', 'admin')}</option>
					</select>
				</div>
			</div>

			<div class="acp-toolbar" style="margin-top:18px">
				{if hasPermission("editBackupSettings", "admin")}
					<button type="submit" class="btn btn-primary"><i class="fa-duotone fa-floppy-disk"></i> {lang('save', 'admin')}</button>
				{/if}
				{if hasPermission("generateBackup", "admin")}
					<a href="javascript:void(0)" onClick="Backups.generate(this);" class="btn btn-success ms-auto"><i class="fa-duotone fa-database"></i> {lang('generate_backup', 'admin')}</a>
				{/if}
			</div>
		</form>
	</section>

	<section class="acp-panel" style="margin-bottom:0">
		<div class="acp-panel-head">
			<h3 class="acp-panel-title"><i class="fa-duotone fa-box-archive"></i> {lang('backups', 'admin')}</h3>
			<span class="acp-badge">{if $backups}{count($backups)}{else}0{/if}</span>
		</div>

		{if $backups}
		<div class="acp-table-wrap">
			<table class="table table-hover">
				<thead>
					<tr>
						<th>{lang('backup_id', 'admin')}</th>
						<th>{lang('name', 'admin')}</th>
						<th>{lang('date', 'admin')}</th>
						<th style="text-align:center">{lang('action', 'admin')}</th>
					</tr>
				</thead>
				<tbody>
				{foreach from=$backups item=backup}
					<tr>
						<td><span class="acp-badge acp-badge-primary">#{$backup.id}</span></td>
						<td><strong>{$backup.backup_name}.zip</strong></td>
						<td>{$backup.created_date}</td>
						<td style="text-align:center">
							<div class="acp-toolbar" style="justify-content:center">
								<a class="btn btn-success btn-sm {if !hasPermission("executeBackupActions", "admin")}disabled{/if}" href="{$url}admin/backups/download/{$backup.id}"><i class="fa-duotone fa-download"></i> {lang('download', 'admin')}</a>
								<a class="btn btn-secondary btn-sm {if !hasPermission("executeBackupActions", "admin")}disabled{/if}" href="javascript:void(0)" onClick="Backups.restore({$backup.id})"><i class="fa-duotone fa-rotate-left"></i> {lang('restore', 'admin')}</a>
								<a class="btn btn-danger btn-sm {if !hasPermission("executeBackupActions", "admin")}disabled{/if}" href="javascript:void(0)" onClick="Backups.remove({$backup.id}, this)"><i class="fa-duotone fa-trash"></i> {lang('delete', 'admin')}</a>
							</div>
						</td>
					</tr>
				{/foreach}
				</tbody>
			</table>
		</div>
		{else}
		<div class="acp-empty">
			<i class="fa-duotone fa-box-open"></i>
			<span>{lang('backups', 'admin')}</span>
		</div>
		{/if}
	</section>
</div>
