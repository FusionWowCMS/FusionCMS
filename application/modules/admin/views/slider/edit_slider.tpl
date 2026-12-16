<div class="acp-panel">
	<div class="acp-panel-head">{lang('edit_slide', 'admin')}</div>
	<div class="acp-panel-body">

	<form onSubmit="Slider.save(this, {$slide.id}); return false" id="submit_form">
		<div class="acp-field row mb-3">
		<label class="acp-label col-form-label" for="image">{lang('image_url', 'admin')}</label>
		<div class="acp-control">
			<input class="form-control acp-input w-full" type="text" name="image" id="image" placeholder="{lang('image_url_placeholder', 'admin')}" value="{preg_replace('/{path}/', '', $slide.image)}"/>
		</div>
		</div>

		<div class="acp-field row mb-3">
		<label class="acp-label col-form-label" for="text_header">{lang('text_header_optional', 'admin')}</label>
		<div class="acp-control">
			<input class="form-control acp-input w-full" type="text" name="text_header" id="text_header" value="{$slide.header}"/>
		</div>
		</div>

		<div class="acp-field row mb-3">
		<label class="acp-label col-form-label" for="text_body">{lang('text_body_optional', 'admin')}</label>
		<div class="acp-control">
			<input class="form-control acp-input w-full" type="text" name="text_body" id="text_body" value="{$slide.body}"/>
		</div>
		</div>

		<div class="acp-field row mb-3">
		<label class="acp-label col-form-label" for="text_footer">{lang('text_footer_optional', 'admin')}</label>
		<div class="acp-control">
			<input class="form-control acp-input w-full" type="text" name="text_footer" id="text_footer" value="{$slide.footer}"/>
		</div>
		</div>

		<button type="submit" class="btn btn-secondary">{lang('save_slide', 'admin')}</button>
	</form>
	</div>
</div>
