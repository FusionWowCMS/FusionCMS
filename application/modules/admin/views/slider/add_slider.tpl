<div class="acp-panel">
	<div class="acp-panel-head">{lang('new_slide', 'admin')}</div>
	<div class="acp-panel-body">
	<form onSubmit="Slider.create(this); return false">
		<div class="acp-field row">
			<label class="acp-label col-form-label" for="image">{lang('image_url', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="image" id="image" placeholder="{lang('image_url_placeholder', 'admin')}"/>
			</div>
		</div>

		<div class="acp-field row mb-3">
			<label class="acp-label col-form-label" for="text_header">{lang('text_header_optional', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="text_header" id="text_header"/>
			</div>
		</div>

		<div class="acp-field row mb-3">
			<label class="acp-label col-form-label" for="text_body">{lang('text_body_optional', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="text_body" id="text_body"/>
			</div>
		</div>

		<div class="acp-field row mb-3">
			<label class="acp-label col-form-label" for="text_footer">{lang('text_footer_optional', 'admin')}</label>
			<div class="acp-control">
				<input class="form-control acp-input w-full" type="text" name="text_footer" id="text_footer"/>
			</div>
		</div>

		<button type="submit" class="btn btn-secondary">{lang('submit_slider', 'admin')}</button>
	</form>
	</div>
</div>
