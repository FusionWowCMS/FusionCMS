<div class="acp-panel">
<div class="acp-panel-head">
    {lang('sideboxes', 'admin')}(<div style="display:inline;" id="sidebox_count">{if !$sideboxes}0{else}{count($sideboxes)}{/if}</div>)
	{if hasPermission("addSideboxes")}<a class="btn btn-secondary pull-right" href="{$url}admin/sidebox/new">{lang('create_sidebox', 'admin')}</a>{/if}
</div>
<div class="acp-panel-body">
<table class="table table-responsive-md table-hover mb-0">
	<thead>
		<tr>
			<th>{lang('order', 'admin')}</th>
			<th>{lang('name', 'admin')}</th>
			<th>{lang('sidebox', 'admin')}</th>
			<th>{lang('visibility', 'admin')}</th>
			<th>{lang('location', 'admin')}</th>
			<th scope="col" style="text-align:center;">{lang('actions', 'admin')}</th>
		</tr>
	</thead>
	<tbody>
		{if $sideboxes}
		{foreach from=$sideboxes item=sidebox}
			<tr>
				<td>
					<a href="javascript:void(0)" onClick="Sidebox.move('up', {$sidebox.id}, this)" data-bs-toggle="tooltip" data-placement="bottom" title="{lang('move_up', 'admin')}"><i class="fa-duotone fa-up-from-bracket"></i></a>
					<a href="javascript:void(0)" onClick="Sidebox.move('down', {$sidebox.id}, this)" data-bs-toggle="tooltip" data-placement="bottom" title="{lang('move_down', 'admin')}"><i class="fa-duotone fa-down-to-bracket"></i></a></td>
				<td><b>{langColumn($sidebox.displayName)}</b></td>
				<td>{$sidebox.name}</td>
				<td>{if $sidebox.permission}{lang('controlled_per_group', 'admin')}{else}{lang('visible_to_everyone', 'admin')}{/if}</td>
				<td>{$sidebox.location}</td>
				<td style="text-align:center;">
					<a href="{$url}admin/sidebox/edit/{$sidebox.id}"><button type="button" class="btn btn-secondary">{lang('edit', 'admin')}</button></a>&nbsp;
					<a href="javascript:void(0)" onClick="Sidebox.remove({$sidebox.id}, this)"><button type="button" class="btn btn-secondary">{lang('remove', 'admin')}</button></a>
				</td>
			</tr>
		{/foreach}
		{/if}
	</tbody>
</table>
</div>
</div>
