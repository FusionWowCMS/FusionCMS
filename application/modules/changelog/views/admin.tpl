<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-list-check"></i> {lang('changes', 'changelog')}</span>
		<h2>{lang('changes', 'changelog')} <span class="acp-badge acp-badge-primary" id="changelog_count">{if !$changes}0{else}{count($changes)}{/if}</span></h2>
	</div>
	<div class="acp-toolbar">
		{if hasPermission("canAddCategory")}
			<a class="btn btn-primary" href="javascript:void(0)" onClick="Changelog.add()"><i class="fa-duotone fa-plus"></i> {lang("new_category", "changelog")}</a>
		{/if}
	</div>
</div>

<section class="acp-panel" id="main_changelog">
	{if $categories}
		{foreach from=$categories item=category}
		<div class="acp-panel" style="box-shadow:none;background:var(--acp-surface-2);margin-bottom:18px;padding:16px">
			<div class="acp-panel-head" style="margin-bottom:12px">
				<h3 class="acp-panel-title">
					<i class="fa-duotone fa-tag"></i> {$category.typeName}
					{if hasPermission("canAddChange")}
						<a href="javascript:void(0)" onClick="Changelog.addChange({$category.id})" class="btn btn-success btn-sm" style="margin-inline-start:8px" title="افزودن آپدیت جدید"><i class="fa-duotone fa-plus"></i></a>
					{/if}
				</h3>
				<div class="acp-toolbar">
					{if hasPermission("canEditCategory")}
						<a class="btn btn-secondary btn-sm" href="javascript:void(0)" onClick="Changelog.renameCategory({$category.id}, this)" data-tip="{lang("rename_category", "changelog")}"><i class="fa-duotone fa-pen-to-square"></i></a>
					{/if}
					{if hasPermission("canRemoveCategory")}
						<a class="btn btn-danger btn-sm" href="javascript:void(0)" onClick="Changelog.removeCategory({$category.id}, this)" data-tip="{lang("delete_category", "changelog")}"><i class="fa-duotone fa-trash-can"></i></a>
					{/if}
				</div>
			</div>

			{if $changes}
			<div class="acp-table-wrap">
				<table class="table table-hover" id="headline_{$category.id}">
					<thead>
						<tr>
							<th>{lang('change', 'changelog')}</th>
							<th>{lang('user', 'changelog')}</th>
							<th>{lang('date', 'changelog')}</th>
							<th style="text-align:center">{lang('action', 'changelog')}</th>
						</tr>
					</thead>
					<tbody>
					{foreach from=$changes item=change}
						{if $category.id == $change.type}
							<tr>
								<td>{$change.changelog}</td>
								<td>{$change.author}</td>
								<td style="white-space:nowrap">{date('Y/m/d', $change.time)}</td>
								<td style="text-align:center">
									<div class="acp-toolbar" style="justify-content:center">
										{if hasPermission("canEditChange")}
											<a class="btn btn-secondary btn-sm" href="{$url}changelog/admin/edit/{$change.change_id}" data-tip="{lang("edit", "changelog")}"><i class="fa-duotone fa-pen-to-square"></i></a>
										{/if}
										{if hasPermission("canRemoveChange")}
											<a class="btn btn-danger btn-sm" href="javascript:void(0)" onClick="Changelog.remove({$change.change_id}, this)" data-tip="{lang("delete", "changelog")}"><i class="fa-duotone fa-trash-can"></i></a>
										{/if}
									</div>
								</td>
							</tr>
						{/if}
					{/foreach}
					</tbody>
				</table>
			</div>
			{/if}
		</div>
		{/foreach}
	{/if}
</section>

<div class="box big acp-panel" id="add_changelog" style="display:none;">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><a href="javascript:void(0)" onClick="Changelog.add()">{lang("update", "changelog")}</a><i class="fa-duotone fa-arrow-left"></i> {lang("new_category", "changelog")}</h3>
	</div>
	<form onSubmit="Changelog.create(this); return false" id="submit_form">
		<div class="acp-field acp-span-2" style="margin-bottom:14px">
			<label for="typeName">{lang("category_name", "changelog")}</label>
			<input type="text" class="form-control acp-input" id="typeName" name="typeName"/>
		</div>
		<button class="btn btn-primary" type="submit"><i class="fa-duotone fa-floppy-disk"></i> {lang("save", "changelog")}</button>
	</form>
</div>
