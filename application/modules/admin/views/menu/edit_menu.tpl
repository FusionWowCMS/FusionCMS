<section class="acp-panel">
	<div class="acp-panel-head">{lang('edit_link', 'admin')}</div>
	
<div class="acp-panel-body">
	<form role="form" onSubmit="Menu.save(this, {$link.id}); return false" id="submit_form">
		<div class="acp-field row">
		<label class="acp-label col-form-label" for="name" id="languages">{lang('title', 'admin')}</label>
		<div class="acp-control">
			<input class="form-control acp-input w-full" type="text" name="name" id="name" placeholder="{lang('link_placeholder', 'admin')}" value="{htmlspecialchars($link.name)}">
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="type" data-toggle="tooltip" data-placement="bottom" title="{lang('external_links_http', 'admin')}">{lang('url', 'admin')} <a>(?)</a></label>
		<div class="acp-control">
			<input class="form-control acp-input w-full" type="text" name="link" id="link" placeholder="{lang('http_placeholder', 'admin')}" value="{$link.link}"/>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="type">{lang('menu_location', 'admin')}</label>
		<div class="acp-control">
		<select class="form-control acp-input w-full" name="type" id="type">
			<option value="top" {if $link.type == "top"}selected{/if}>{lang('location_top', 'admin')}</option>
			<option value="side" {if $link.type == "side"}selected{/if}>{lang('location_side', 'admin')}</option>
			<option value="bottom" {if $link.type == "bottom"}selected{/if}>{lang('location_bottom', 'admin')}</option>
		</select>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="side">{lang('side', 'admin')} <a data-toggle="tooltip" data-placement="bottom" title="{lang('side_tooltip', 'admin')}">(?)</a></label>
		<div class="acp-control">
		<select class="form-control acp-input w-full" name="side" id="side">
			<option value="L" {if $link.side == "L"}selected{/if}>{lang('left', 'admin')}</option>
			<option value="R" {if $link.side == "R"}selected{/if}>{lang('right', 'admin')}</option>
		</select>
		</div>
		</div>
		<div class="acp-field row">
			<label class="acp-label col-form-label" for="dropdown">{lang('dropdown', 'admin')} <a data-toggle="tooltip" data-placement="bottom" title="{lang('dropdown_tooltip', 'admin')}">(?)</a></label>
			<div class="acp-control">
				<select onChange="if(this.value == '0'){ $('#parent_name').fadeIn(150); } else { $('#parent_name').fadeOut(150); }" class="form-control acp-input w-full" name="dropdown" id="dropdown">
					<option value="0" {if $link.dropdown == "0"}selected{/if}>{lang('no', 'admin')}</option>
					<option value="1" {if $link.dropdown == "1"}selected{/if}>{lang('yes', 'admin')}</option>
				</select>
			</div>
		</div>
		
		<div class="acp-field row">
		<label class="acp-label col-form-label" for="parent_id">{lang('parent', 'admin')} <a data-toggle="tooltip" data-placement="bottom" title="{lang('parent_dropdown_name', 'admin')}">(?)</a></label>
		<div class="acp-control">
		<select class="form-control acp-input w-full" name="parent_id" id="parent_id">
			<option value="0">{lang('none', 'admin')}</option>
			{foreach from=$links item=menu}
				{if $menu.dropdown}<option {if $menu.id == $link.parent_id}selected{/if} value="{$menu.id}">{langColumn($menu.name)}</option>{/if}
			{/foreach}
		</select>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="visibility">{lang('visibility_mode', 'admin')}</label>
		<div class="acp-control">
		<select class="form-control acp-input w-full" name="visibility" id="visibility" onChange="if(this.value == 'group'){ $('#groups').fadeIn(300); } else { $('#groups').fadeOut(300); }">
			<option value="everyone" {if $link.permission != $link.id}selected{/if}>{lang('visible_to_everyone', 'admin')}</option>
			<option value="group" {if $link.permission == $link.id}selected{/if}>{lang('controlled_per_group', 'admin')}</option>
		</select>
		</div>
		</div>

		<div style="display:none" id="groups">
			<div class="acp-field row">
				<label class="acp-label col-form-label"></label>
				<div class="acp-control">
					{lang('manage_group_visibility_prefix', 'admin')} <a href="{$url}admin/aclmanager/groups">{lang('group_manager', 'admin')}</a> {lang('after_create_sidebox', 'admin')}
				</div>
			</div>
		</div>

		<button type="submit" class="btn btn-secondary">{lang('save', 'admin')}</button>
	</form>
</div>
</section>

<script>
	require([Config.URL + "application/themes/admin/assets/js/mli.js"], function()
	{
		new MultiLanguageInput($("#name"));
	});
</script>
