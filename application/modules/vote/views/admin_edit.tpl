<section class="acp-panel">
	<div class="acp-panel-head">{lang('edit_topsite', 'vote')} &rarr; {$topsite.vote_sitename}</div>

	<div class="acp-panel-body">
		<form role="form" onSubmit="Topsites.save(this, {$topsite.id}); return false" id="submit_form">
			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="vote_url">{lang('your_vote_link', 'vote')}</label>
				<div class="col-lg-9">
					<input class="form-control acp-input w-full" type="url" name="vote_url" id="vote_url" placeholder="http://" onChange="Topsites.check(this)" value="{$topsite.vote_url}" {if isset($topsite.votelink_format)}data-format="{$topsite.votelink_format}"{/if} />
				</div>
			</div>

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="vote_sitename">{lang('site_title', 'vote')}</label>
				<div class="col-lg-9">
					<input class="form-control acp-input w-full" type="text" name="vote_sitename" id="vote_sitename" value="{$topsite.vote_sitename}"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="vote_image">{lang('vote_site_image', 'vote')}</label>
				<div class="col-lg-9">
					<input class="form-control acp-input w-full" type="text" name="vote_image" id="vote_image" placeholder="{lang('optional', 'vote')}" value="{$topsite.vote_image}" onChange="Topsites.updateImagePreview(this.value)"/>

					<div id="vote_image_preview" {if ! $topsite.vote_image}style="display:none"{/if}>
						<small>{lang('preview', 'vote')}:</small><br/>
						<img src="{$topsite.vote_image}" alt="{lang('loading', 'vote')}..."/>
					</div>
				</div>
			</div>

			<div class="acp-field row">
				<label class="col-lg-3 col-form-label form-control-label" for="hour_interval">{lang('hour_interval', 'vote')}</label>
				<div class="col-lg-9">
					<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 9999 }'>
						<div class="input-group">
							<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="hour_interval" id="hour_interval" value="{$topsite.hour_interval}"/>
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
							<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="points_per_vote" id="points_per_vote" value="{$topsite.points_per_vote}"/>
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
				<label class="col-lg-3 col-form-label form-control-label" for="callback_enabled" data-toggle="tooltip" data-placement="top" title="{lang('callback_tooltip', 'vote')}">{lang('enable_vote_verification', 'vote')} (<a>?</a>)</label>
				<div class="col-lg-9">
					<div id="callback_form">
						<div class="not-supported" {if $topsite.callback_support}style="display:none"{/if}>{lang('verification_not_supported', 'vote')}</div>

						<div class="form" {if ! $topsite.callback_support}style="display:none"{/if}>
							<select class="form-control acp-input w-full" id="callback_enabled" name="callback_enabled" onChange="Topsites.updateLinkFormat()">
								<option value="0"{if ! $topsite.callback_enabled} selected{/if}>{lang('no', 'vote')}</option>
								<option value="1"{if $topsite.callback_enabled} selected{/if}>{lang('yes', 'vote')}</option>
							</select>

							<div class="dropdown help">
								<h3>
									{lang('how_to_configure_verification_for', 'vote')}
									<span class="sitename" style="display:inline;margin:0;padding:0">
							{if isset($topsite.topsite_url)}{$topsite.topsite_url}{/if}
						</span>
								</h3>
								<div>
									{if isset($topsite.callback_help)}
										{$topsite.callback_help}
									{/if}
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<button type="submit" class="btn btn-secondary">{lang('save_topsite', 'vote')}</button>
	</div>
	</form>
</section>