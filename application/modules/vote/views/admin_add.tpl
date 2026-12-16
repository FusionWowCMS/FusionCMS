<div class="acp-panel">
	<div class="acp-panel-head">{lang('new_topsite', 'vote')}</div>
	<div class="acp-panel-body">
		<form role="form" onSubmit="Topsites.create(this); return false" id="submit_form">

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="vote_url">{lang('your_vote_link', 'vote')}</label>
				<div class="col-lg-9">
					<input class="form-control acp-input w-full" type="url" name="vote_url" id="vote_url" placeholder="http://" onChange="Topsites.check(this)"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="vote_sitename">{lang('site_title', 'vote')}</label>
				<div class="col-lg-9">
					<input class="form-control acp-input w-full" type="text" name="vote_sitename" id="vote_sitename"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="vote_image">{lang('vote_site_image', 'vote')}</label>
				<div class="col-lg-9">
					<input class="form-control acp-input w-full" type="text" name="vote_image" id="vote_image" placeholder="{lang('optional', 'vote')}" onChange="Topsites.updateImagePreview(this.value)"/>

					<div id="vote_image_preview" style="display:none">
						<small>{lang('preview', 'vote')}:</small><br/>
						<img alt="{lang('loading', 'vote')}..."/>
					</div>
				</div>
			</div>

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="hour_interval">{lang('hour_interval', 'vote')}</label>
				<div class="col-lg-9">
					<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 9999 }'>
						<div class="input-group">
							<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="hour_interval" id="hour_interval" value="12"/>
							<div class="spinner-buttons btn-group-vertical">
								<button type="button" class="btn spinner-up btn-xs btn-default">
									<i class="fa-duotone fa-angle-up"></i>
								</button>
								<button type="button" class="btn spinner-down btn-xs btn-default">
									<i class="fa-duotone fa-angle-down"></i>
								</button>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="points_per_vote">{lang('vote_points_per_vote', 'vote')}</label>
				<div class="col-lg-9">
					<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 9999 }'>
						<div class="input-group">
							<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="points_per_vote" id="points_per_vote" value="1"/>
							<div class="spinner-buttons btn-group-vertical">
								<button type="button" class="btn spinner-up btn-xs btn-default">
									<i class="fa-duotone fa-angle-up"></i>
								</button>
								<button type="button" class="btn spinner-down btn-xs btn-default">
									<i class="fa-duotone fa-angle-down"></i>
								</button>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div class="acp-field row mb-3">
				<label class="col-lg-3 col-form-label form-control-label" for="callback_enabled" data-toggle="tooltip" data-placement="bottom" title="{lang('callback_tooltip', 'vote')}">{lang('enable_vote_verification', 'vote')} (<a>?</a>)</label>
				<div class="col-lg-9">
					<div id="callback_form">
						<div class="not-supported">{lang('topsite_not_supported', 'vote')}</div>

						<div class="form" style="display:none">
							<select class="form-control acp-input w-full" id="callback_enabled" name="callback_enabled" onChange="Topsites.updateLinkFormat()">
								<option value="0" selected>{lang('no', 'vote')}</option>
								<option value="1">{lang('yes', 'vote')}</option>
							</select>

							<div class="dropdown help">
								<h3>{lang('how_to_configure_verification', 'vote')}</h3>
							</div>
						</div>
					</div>
				</div>
			</div>

			<button type="submit" class="btn btn-secondary">{lang('submit_topsite', 'vote')}</button>
		</form>
	</div>
</div>