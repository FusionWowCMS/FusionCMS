<div class="card" id="main_item">
	<div class="card-header"><h2><a href="{$url}sidebox_spotlight/admin ">Spotlights</a> &rarr; Edit Spotlight</h2></div>
	<div class="card-body">
		<form onSubmit="Spotlight.edit(this,{$id}); return false" id="submit_form">

			<label class="col-sm-2 col-form-label" for="image">Title</label>
			<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="title" id="title" value="{$spotlights.title}" />

			<label class="col-sm-2 col-form-label" for="image">Image</label>
			<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="image" id="image" value="{$spotlights.image}" />

			<label class="col-sm-2 col-form-label">Contents </label>
			<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="contents" id="contents" value="{$spotlights.contents}" />

			<button type="submit" class="btn btn-secondary">Edit</button>
		</form>
	</div>
</div>
