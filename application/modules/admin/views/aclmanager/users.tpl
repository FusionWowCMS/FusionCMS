<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-shield-halved"></i> {lang('permissions', 'admin')}</span>
		<h2>{lang('what_manage', 'admin')}</h2>
	</div>
</div>

<div class="acp-grid acp-grid-3">
	<a href="{$url}admin/aclmanager/groups" class="acp-module-card">
		<div class="acp-module-head">
			<span class="acp-module-icon"><i class="fa-duotone fa-users-gear"></i></span>
			<h3 class="acp-module-name">{lang('groups', 'admin')}</h3>
		</div>
		<p class="acp-module-desc">{lang('groups_description', 'admin')}</p>
	</a>
	<a href="{$url}admin/aclmanager/roles" class="acp-module-card">
		<div class="acp-module-head">
			<span class="acp-module-icon"><i class="fa-duotone fa-id-card-clip"></i></span>
			<h3 class="acp-module-name">{lang('roles', 'admin')}</h3>
		</div>
		<p class="acp-module-desc">{lang('roles_description', 'admin')}</p>
	</a>
	<a href="{$url}admin/aclmanager/users" class="acp-module-card">
		<div class="acp-module-head">
			<span class="acp-module-icon"><i class="fa-duotone fa-user-shield"></i></span>
			<h3 class="acp-module-name">{lang('user_permissions', 'admin')}</h3>
		</div>
		<p class="acp-module-desc">{lang('user_permissions_description', 'admin')}</p>
	</a>
</div>
