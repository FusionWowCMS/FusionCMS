<section class="acp-panel">
	<header class="acp-panel-head">{lang('email_templates', 'admin')}</header>
	<div class="acp-panel-body">
	{if $templates}
	<table class="table table-responsive-md table-hover">
		<thead>
			<tr>
				<th>{lang('id', 'admin')}</th>
				<th>{lang('name', 'admin')}</th>
				<th style="text-align: center;">{lang('action', 'admin')}</th>
			</tr>
		</thead>
		<tbody>
		{foreach from=$templates item=template}
			<tr>
				<td><b>{$template.id}</b></td>
				<td>{$template.template_name}</td>
				<td style="text-align:center;">
					<a class="btn btn-secondary" href="{$url}admin/email_template/edit/{$template.id}">{lang('edit', 'admin')}</a>
				</td>
			</tr>
		{/foreach}
		</tbody>
		</table>
	{/if}
	</div>
</section>
