<script type="text/javascript">
	const customPages = JSON.parse('{json_encode($pages)}');
</script>
<section class="acp-panel">
	<style>.iconpicker-popover.popover { width: auto; }</style>
	<div class="acp-panel-head">{lang('edit_ucp_link', 'admin')}</div>
	
<div class="acp-panel-body">
	<form role="form" onSubmit="UcpMenu.save(this, {$link.id}); return false" id="submit_form">
		<div class="acp-field row">
			<label class="acp-label col-form-label" for="name" id="languages">{lang('title', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="name" id="name" placeholder="{lang('link_placeholder', 'admin')}" value="{htmlspecialchars($link.name)}">
			</div>
		</div>

		<div class="acp-field row">
			<label class="acp-label col-form-label" for="description">{lang('description', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="description" id="description" placeholder="" value="{htmlspecialchars($link.description)}">
			</div>
		</div>

		<div class="acp-field row">
			<label class="acp-label col-form-label" for="icon">{lang('icon', 'admin')}</label>
			<div class="acp-control">
				<input data-placement="bottom" class="form-control acp-input icp w-full" type="text" name="icon" id="icon" value="{$link.icon}"/>
			</div>
		</div>

		<div class="acp-field row">
			<label class="acp-label col-form-label" for="link" data-toggle="tooltip" data-placement="bottom" title="{lang('external_links_https', 'admin')}">{lang('url', 'admin')} ({lang('or', 'admin')} <a href="javascript:void(0)" onClick="UcpMenu.selectCustom()">{lang('select_from_custom_pages', 'admin')}</a>) <a>(?)</a></label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="link" id="link" placeholder="{lang('https_placeholder', 'admin')}" value="{$link.link}"/>
			</div>
		</div>
		<div class="acp-field row">
			<label class="acp-label col-form-label" for="group">{lang('group', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="number" name="group" id="group" value="{$link.group}"/>
			</div>
		</div>
		<div class="acp-field row">
			<label class="acp-label col-form-label" for="permission">{lang('permission', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="permission" id="permission" value="{$link.permission}" />
			</div>
		</div>
		<div class="acp-field row">
			<label class="acp-label col-form-label" for="permissionModule">{lang('permission_module', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="permissionModule" id="permissionModule" value="{$link.permissionModule}" />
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
