<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-star"></i> Spotlights</span>
		<h2>Spotlights <span class="acp-badge acp-badge-primary" id="item_count">{if !$spotlights}0{else}{count($spotlights)}{/if}</span></h2>
	</div>
	<div class="acp-toolbar">
		<a class="btn btn-primary" href="javascript:void(0)" onClick="Spotlight.add()"><i class="fa-duotone fa-plus"></i> Create Spotlight</a>
	</div>
</div>

<section class="acp-panel acp-panel-flush" id="main_item">
	{if $spotlights}
	<div class="acp-table-wrap" style="border:0;border-radius:0">
		<table class="table table-hover">
			<thead>
				<tr>
					<th>Sort</th>
					<th>Title</th>
					<th style="text-align:center">Action</th>
				</tr>
			</thead>
			<tbody id="ItemTableResult">
			{foreach from=$spotlights item=row}
				<tr>
					<td style="white-space:nowrap">
						<div class="acp-toolbar">
							<a class="btn btn-secondary btn-sm" href="javascript:void(0)" onClick="Spotlight.move('up', {$row.id}, this)" data-bs-toggle="tooltip" data-bs-placement="top" title="Move up"><i class="fa-duotone fa-up-from-bracket"></i></a>
							<a class="btn btn-secondary btn-sm" href="javascript:void(0)" onClick="Spotlight.move('down', {$row.id}, this)" data-bs-toggle="tooltip" data-bs-placement="top" title="Move down"><i class="fa-duotone fa-down-to-bracket"></i></a>
						</div>
					</td>
					<td><strong>{$row.title}</strong></td>
					<td style="text-align:center">
						<div class="acp-toolbar" style="justify-content:center">
							<a class="btn btn-secondary btn-sm" href="{$url}sidebox_spotlight/admin/edit/{$row.id}"><i class="fa-duotone fa-pen"></i> Edit</a>
							<a class="btn btn-danger btn-sm" href="javascript:void(0)" onClick="Spotlight.remove({$row.id}, this)"><i class="fa-duotone fa-trash"></i> Delete</a>
						</div>
					</td>
				</tr>
			{/foreach}
			</tbody>
		</table>
	</div>
	{else}
	<div class="acp-empty"><i class="fa-duotone fa-star"></i></div>
	{/if}
</section>

<section class="acp-panel" id="add_item" style="display:none">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><a href="javascript:void(0)" onClick="Spotlight.add()">Spotlights</a> <i class="fa-duotone fa-arrow-left"></i> New Spotlight</h3>
	</div>
	<form onSubmit="Spotlight.create(this); return false" id="submit_form">
		<div class="acp-form-grid">
			<div class="acp-field">
				<label for="title">Title</label>
				<input class="form-control acp-input" type="text" name="title" id="title"/>
			</div>
			<div class="acp-field">
				<label for="image">Image</label>
				<input class="form-control acp-input" type="text" name="image" id="image"/>
			</div>
			<div class="acp-field acp-span-2">
				<label for="contents">Contents</label>
				<input class="form-control acp-input" type="text" name="contents" id="contents"/>
			</div>
		</div>
		<div class="acp-toolbar" style="margin-top:16px">
			<button type="submit" class="btn btn-primary"><i class="fa-duotone fa-floppy-disk"></i> Submit Spotlight</button>
		</div>
	</form>
</section>
