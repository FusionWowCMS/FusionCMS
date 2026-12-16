<div class="acp-panel">
	<div class="acp-panel-head">{lang('realm_settings', 'admin')}</div>
	<div class="acp-panel-body">
	<form onSubmit="Settings.saveRealm({$realm->getId()}); return false">
		<div class="acp-field row">
		<label class="acp-label col-form-label" for="realmName">{lang('realm_name', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="realmName" name="realmName" value="{$realm->getName()}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="realmName">{lang('hostname_ip_emulator', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="hostname" value="{$realm->getConfig('hostname')}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_hostname_char">{lang('characters_db_hostname', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="override_hostname_char" value="{$hostname_char}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_username_char">{lang('characters_db_username', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="override_username_char" value="{$username_char}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_password_char">{lang('characters_db_password', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="password" id="override_password_char" value="{$password_char}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_port_char">{lang('characters_db_port', 'admin')}</label>
		<div class="acp-control">
		<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 65535 }'>
			<div class="input-group">
				<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" id="override_port_char" value="{$port_char}"/>
				<div class="spinner-buttons btn-group-vertical">
					<button type="button" class="btn spinner-up btn-xs btn-default">
						<i class="fa-duotone fa-angle-up"></i>
					</button>
					<button type="button" class="btn spinner-down btn-xs btn-default">
						<i class="fa-duotone fa-angle-down"></i>
					</button>
				</div>
			</div>
		</div>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_hostname_world">{lang('world_db_hostname', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="override_hostname_world" value="{$hostname_world}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_username_world">{lang('world_db_username', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="override_username_world" value="{$username_world}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_password_world">{lang('world_db_password', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="password" id="override_password_world" value="{$password_world}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="override_port_world">{lang('world_db_port', 'admin')}</label>
		<div class="acp-control">
		<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 65535 }'>
			<div class="input-group">
				<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" id="override_port_world" value="{$port_world}"/>
				<div class="spinner-buttons btn-group-vertical">
					<button type="button" class="btn spinner-up btn-xs btn-default">
						<i class="fa-duotone fa-angle-up"></i>
					</button>
					<button type="button" class="btn spinner-down btn-xs btn-default">
						<i class="fa-duotone fa-angle-down"></i>
					</button>
				</div>
			</div>
		</div>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="characters">{lang('characters_database', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="characters" name="characters" value="{$realm->getConfig('characters_database')}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="world">{lang('world_database', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="world" name="world" value="{$realm->getConfig('world_database')}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="cap">{lang('max_players_online', 'admin')}</label>
		<div class="acp-control">
		<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 99999 }'>
			<div class="input-group">
				<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" id="cap" name="cap" value="{$realm-getCap()}"/>
				<div class="spinner-buttons btn-group-vertical">
					<button type="button" class="btn spinner-up btn-xs btn-default">
						<i class="fa-duotone fa-angle-up"></i>
					</button>
					<button type="button" class="btn spinner-down btn-xs btn-default">
						<i class="fa-duotone fa-angle-down"></i>
					</button>
				</div>
			</div>
		</div>
		</div>
		</div>

		<div class="acp-field row">
			<label class="acp-label col-form-label" for="expansion">{lang('expansion_realm_hint', 'admin')}</label>
			<div class="acp-control">
				<select class="form-control acp-input w-full" id="expansion">
					{foreach $expansions as $key => $value}
						<option value="{$key}" {if $realm->getConfig('expansion') == $key}selected{/if}>{$value}</option>
					{/foreach}
				</select>
			</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="port">{lang('realm_port_hint', 'admin')}</label>
		<div class="acp-control">
		<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 65535 }'>
			<div class="input-group">
				<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" id="port" name="port" value="{$realm-getConfig('realm_port')}"/>
				<div class="spinner-buttons btn-group-vertical">
					<button type="button" class="btn spinner-up btn-xs btn-default">
						<i class="fa-duotone fa-angle-up"></i>
					</button>
					<button type="button" class="btn spinner-down btn-xs btn-default">
						<i class="fa-duotone fa-angle-down"></i>
					</button>
				</div>
			</div>
		</div>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="emulator">{lang('settings_emulator', 'admin')}</label>
		<div class="acp-control">
		<select class="form-control acp-input w-full" id="emulator" name="emulator">
			{foreach from=$emulators key=emu_id item=emu_name}
			<option value="{$emu_id}" {if $emu_id == $realm->getConfig('emulator')}selected{/if}>{$emu_name}</option>
			{/foreach}
		</select>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="console_port">{lang('console_port_hint', 'admin')}</label>
		<div class="acp-control">
		<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 65535 }'>
			<div class="input-group">
				<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" id="console_port" name="console_port" value="{$realm-getConfig('console_port')}"/>
				<div class="spinner-buttons btn-group-vertical">
					<button type="button" class="btn spinner-up btn-xs btn-default">
						<i class="fa-duotone fa-angle-up"></i>
					</button>
					<button type="button" class="btn spinner-down btn-xs btn-default">
						<i class="fa-duotone fa-angle-down"></i>
					</button>
				</div>
			</div>
		</div>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="console_username" data-tip="{lang('console_account_tooltip', 'admin')}">{lang('console_username_hint', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="console_username" name="console_username" value="{$realm->getConfig('console_username')}"/>
		</div>
		</div>

		<div class="acp-field row mb-3">
		<label class="acp-label col-form-label" for="console_password" data-tip="{lang('console_account_tooltip', 'admin')}">{lang('console_password_hint', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" id="console_password" name="console_password" placeholder="{lang('enter_new_password', 'admin')}"/>
		</div>
		</div>

		<button class="btn btn-secondary" type="submit">{lang('save_realm', 'admin')}</button>
	</form>
	</div>
</div>