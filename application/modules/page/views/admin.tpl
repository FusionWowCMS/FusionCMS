<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-window-maximize"></i> {lang('pages', 'page')}</span>
		<h2>{lang('pages', 'page')} <span class="acp-badge acp-badge-primary" id="page_count">{if !$pages}0{else}{count($pages)}{/if}</span></h2>
	</div>
	<div class="acp-toolbar">
		{if hasPermission("canAdd")}
			<a class="btn btn-primary" href="{$url}page/admin/new"><i class="fa-duotone fa-plus"></i> {lang('create_page', 'page')}</a>
		{/if}
	</div>
</div>

<section class="acp-panel acp-panel-flush">
	<div class="acp-table-wrap" style="border:0;border-radius:0">
		<table class="table table-hover">
			<thead>
			<tr>
				<th scope="col">{lang('page', 'page')}</th>
				<th scope="col">{lang('name', 'page')}</th>
				<th scope="col" style="text-align:center">{lang('actions', 'page')}</th>
			</tr>
			</thead>
			<tbody>
			{if $pages}
				{foreach from=$pages item=page}
					<tr>
						<td style="width:28%"><a href="{$url}page/{$page.identifier}/" target="_blank">/page/{$page.identifier}/</a></td>
						<td><strong>{$page.name}</strong></td>
						<td style="text-align:center">
							<div class="acp-toolbar" style="justify-content:center">
								{if hasPermission("canEdit")}
									<a class="btn btn-secondary btn-sm" href="{$url}page/admin/edit/{$page.id}"><i class="fa-duotone fa-pen"></i> {lang('edit', 'page')}</a>
								{/if}
								{if hasPermission("canRemove")}
									<a class="btn btn-danger btn-sm" href="javascript:void(0)" onClick="Pages.remove({$page.id}, this)"><i class="fa-duotone fa-trash"></i> {lang('remove', 'page')}</a>
								{/if}
							</div>
						</td>
					</tr>
				{/foreach}
			{/if}
			</tbody>
		</table>
	</div>
</section>
