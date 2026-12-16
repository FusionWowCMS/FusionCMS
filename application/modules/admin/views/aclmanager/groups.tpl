<section class="acp-panel" id="main_groups">
	<div class="acp-panel-head">
		{lang('groups', 'admin')} (<div style="display:inline;" id="groups_count">{if !$groups}0{else}{count($groups)}{/if}</div>){if hasPermission("addPermissions")}<a class="btn btn-secondary pull-right" href="javascript:void(0)" onClick="Groups.add()">{lang('create_group', 'admin')}</a>{/if}
	</div>

	<div class="acp-panel-body">
		{if $groups}
		<table class="table table-responsive-md table-hover">
		<thead>
			<tr>
				<th>{lang('id', 'admin')}</th>
				<th>{lang('name', 'admin')}</th>
				<th>{lang('priority', 'admin')}</th>
				<th>{lang('members', 'admin')}</th>
				<th style="text-align: center;">{lang('action', 'admin')}</th>
			</tr>
		</thead>
		<tbody>
			{foreach from=$groups item=group}
				<tr>
					<td> {$group.id}</td>
					<td data-toggle="tooltip" data-placement="bottom" title="{$group.description}"><b style="color:{$group.color} !important;">{$group.name}</b></td>
					<td> {$group.priority}</td>
					<td>{if $group.memberCount}{$group.memberCount} {if $group.memberCount == 1}{lang('member', 'admin')}{else}{lang('members', 'admin')}{/if}{/if}</td>
					<td style="text-align:center;">
						{if hasPermission("editPermissions")}
							<a class="btn btn-secondary" href="{$url}admin/aclmanager/editGroup/{$group.id}">{lang('edit', 'admin')}</a>&nbsp;
						{/if}

						{if hasPermission("deletePermissions")}
							{if !in_array($group.id, array($guestId, $playerId))}
							<a class="btn btn-secondary" href="javascript:void(0)" onClick="Groups.remove({$group.id}, this)">{lang('delete', 'admin')}</a>
							{/if}
						{/if}
					</td>
				</tr>
			{/foreach}
		</tbody>
		</table>
		{/if}
	</div>
</section>

<section class="acp-panel" id="add_groups" style="display:none;">
	<div class="acp-panel-head">
	<a href='javascript:void(0)' onClick="Groups.add()" data-toggle="tooltip" data-placement="bottom" title="{lang('return_to_groups', 'admin')}">{lang('groups', 'admin')}</a> &rarr; {lang('new_group', 'admin')}
	</div>
	<div class="acp-panel-body">
	<form onSubmit="Groups.create(this); return false" id="submit_form">
	
		<div class="acp-field row">
		<label class="acp-label col-form-label" for="name">{lang('group_name', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" name="name" id="name"/>
		</div>
        </div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="priority">{lang('priority', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="number" name="priority" id="priority" value="1"/>
		</div>
        </div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="description">{lang('description_optional', 'admin')}</label>
		<div class="acp-control">
		<input class="form-control acp-input w-full" type="text" name="description" id="description"/>
		</div>
        </div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="color">{lang('group_color_optional', 'admin')}</label>
		<div class="acp-control">
		<input type="color" name="color" id="color" value="#ffffff"/>
		</div>
        </div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="members">{lang('members', 'admin')}</label>
		<div class="acp-control">
		<span>
			<div class="memberList">
				{lang('members_added_after_create', 'admin')}
			</div>
		</span>
		</div>
        </div>

		<label class="col-sm-3 col-form-label" for="roles">
			<a href="javascript:void(0)" onClick="$('#visibility input[type=checkbox]').each(function(){ this.checked = true; });" style="float:right;display:block;">[{lang('select_all', 'admin')}]</a>
			{lang('visibility_permissions', 'admin')}
		</label>

		<div id="visibility">
			{if $links}
				<div class="role_module">
					<h3>{lang('menu_links', 'admin')}</h3>
					{foreach from=$links item=link}
						<table class="table table-responsive-md table-hover">
							{if $link.permission}
								<tr>
									<td width="5%" style="text-align:center;"><input type="checkbox" name="MENU_{$link.id}" id="MENU_{$link.id}"></td>
									<td width="25%">
										<span style="font-size:10px;padding:0px;display:inline;">{$link.side}&nbsp;&nbsp;</span>

										<label for="MENU_{$link.id}" style="	display:inline;border:none;font-weight:bold;">{langColumn($link.name)}</label></td>
									<td style="font-size:10px;">{$link.link}</td>
								</tr>
							{else}
								<tr style="opacity:0.6" data-toggle="tooltip" data-placement="bottom" title="{lang('visibility_everyone_notice', 'admin', [lang('menu_links', 'admin')])}">
									<td width="5%" style="text-align:center;"><input type="checkbox" disabled="disabled" checked="checked"></td>
									<td width="25%">
										<span style="font-size:10px;padding:0px;display:inline;">{$link.side}&nbsp;&nbsp;</span>

										<label style="	display:inline;border:none;font-weight:bold;">{langColumn($link.name)}</label></td>
									<td style="font-size:10px;">{$link.link}</td>
								</tr>
							{/if}		
						</table>
					{/foreach}
				</div>
			{/if}

			{if $pages}
				<div class="role_module">
					<h3>{lang('custom_pages', 'admin')}</h3>
					{foreach from=$pages item=page}
						<table class="table table-responsive-md table-hover">
							{if $page.permission}
								<tr>
									<td width="5%" style="text-align:center;"><input type="checkbox" name="PAGE_{$page.id}" id="PAGE_{$page.id}"></td>
									<td width="25%">
										<label for="PAGE_{$page.id}" style="display:inline;border:none;font-weight:bold;">{langColumn($page.name)}</label></td>
									<td style="font-size:10px;">pages/{$page.identifier}</td>
								</tr>
							{else}
								<tr style="opacity:0.6" data-toggle="tooltip" data-placement="bottom" title="{lang('visibility_everyone_notice', 'admin', [lang('custom_pages', 'admin')])}">
									<td width="5%" style="text-align:center;"><input type="checkbox" disabled="disabled" checked="checked"></td>
									<td width="25%">
										<label for="PAGE_{$page.id}" style="display:inline;border:none;font-weight:bold;">{langColumn($page.name)}</label></td>
									<td style="font-size:10px;">pages/{$page.identifier}</td>
								</tr>
							{/if}		
						</table>
					{/foreach}
				</div>
			{/if}

			{if $sideboxes}
				<div class="role_module">
					<h3>{lang('sideboxes', 'admin')}</h3>
					{foreach from=$sideboxes item=sidebox}
						<table class="table table-responsive-md table-hover">
							{if $sidebox.permission}
								<tr>
									<td width="5%" style="text-align:center;"><input type="checkbox" name="SIDEBOX_{$sidebox.id}" id="SIDEBOX_{$sidebox.id}"></td>
									<td width="25%">
										<label for="SIDEBOX_{$sidebox.id}" style="display:inline;border:none;font-weight:bold;">{langColumn($sidebox.displayName)}</label></td>
									<td style="font-size:10px;">{$sidebox.type}</td>
								</tr>
							{else}
								<tr style="opacity:0.6" data-toggle="tooltip" data-placement="bottom" title="{lang('visibility_everyone_notice', 'admin', [lang('sideboxes', 'admin')])}">
									<td width="5%" style="text-align:center;"><input type="checkbox" disabled="disabled" checked="checked"></td>
									<td width="25%">
										<label for="SIDEBOX_{$sidebox.id}" style="display:inline;border:none;font-weight:bold;">{langColumn($sidebox.displayName)}</label></td>
									<td style="font-size:10px;">{$sidebox.type}</td>
								</tr>
							{/if}		
						</table>
					{/foreach}
				</div>
			{/if}
		</div>

		<label for="roles" data-toggle="tooltip" data-placement="bottom" title="{lang('roles_tooltip', 'admin')}">
			<a href="javascript:void(0)" onClick="$('#roles input[type=checkbox]').each(function(){ this.checked = true; });" style="float:right;display:block;">[{lang('select_all', 'admin')}]</a>
			{lang('roles', 'admin')} <a>(?)</a>
		</label>
		
		<div id="roles">
			{foreach from=$modules key=name item=module}
				{if $module.manifest}
					<div class="role_module">
						<h3>{ucfirst($module.name)}</h3>
						<table class="table table-responsive-md table-hover">
							{if $module.manifest}
								{foreach from=$module.manifest key=roleName item=role}
									<tr>
										<td width="5%" style="text-align:center;"><input type="checkbox" name="{$name}-{$roleName}" id="{$name}-{$roleName}"></td>
										<td width="25%"><label for="{$name}-{$roleName}" style="display:inline;border:none;font-weight:bold;{if isset($role.color)}color:{$role.color};{/if}">{$roleName}</label></td>
										<td style="font-size:10px;">{$role.description}</td>
									</tr>
								{/foreach}
							{/if}
						</table>
					</div>
				{/if}
			{/foreach}
		</div>

		<button type="submit" class="btn btn-secondary">{lang('submit_group', 'admin')}</button>
	</form>
	</div>
</div>
