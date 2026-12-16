{if hasPermission("editSlider")}
<div class="acp-panel">
	<div class="acp-panel-head">{lang('slider_settings', 'admin')}</div>
	<div class="acp-panel-body">

	<form onSubmit="Slider.saveSettings(this); return false">
		<div class="acp-field row">
		<label class="acp-label col-form-label" for="show_slider">{lang('visibility', 'admin')}</label>
		<div class="acp-control">
		<select class="form-control acp-input w-full" name="show_slider" id="show_slider">
			<option value="home" {if $slider && $slider_home}selected{/if}>{lang('only_on_homepage', 'admin')}</option>
			<option value="always" {if $slider && !$slider_home}selected{/if}>{lang('always', 'admin')}</option>
			<option value="never" {if !$slider}selected{/if}>{lang('never', 'admin')}</option>
		</select>
		</div>
		</div>

		<div class="acp-field row">
		<label class="acp-label col-form-label" for="slider_interval">{lang('slider_interval_seconds', 'admin')}</label>
		<div class="acp-control">
			<input class="form-control acp-input w-full" type="text" name="slider_interval" id="slider_interval" value="{$slider_interval/1000}">
		</div>
		</div>

		<div class="acp-field row mb-3">
		<label class="acp-label col-form-label" for="slider_style">{lang('slider_transition_style', 'admin')}</label>
		<div class="acp-control">
		<select class="form-control acp-input w-full" name="slider_style" id="slider_style">
			<option value="" {if !$slider_style}selected{/if}>{lang('random_all', 'admin')}</option>
			
			<option value="1" {if $slider_style == 1}selected{/if}>{lang('transition_back_down', 'admin')}</option>
			<option value="2" {if $slider_style == 2}selected{/if}>{lang('transition_back_up', 'admin')}</option>
			<option value="3" {if $slider_style == 3}selected{/if}>{lang('transition_back_left_right', 'admin')}</option>
			<option value="4" {if $slider_style == 4}selected{/if}>{lang('transition_back_right_left', 'admin')}</option>
			
			<option value="5" {if $slider_style == 5}selected{/if}>{lang('transition_bounce_down', 'admin')}</option>
			<option value="6" {if $slider_style == 6}selected{/if}>{lang('transition_bounce_up', 'admin')}</option>
			<option value="7" {if $slider_style == 7}selected{/if}>{lang('transition_bounce_left_right', 'admin')}</option>
			<option value="8" {if $slider_style == 8}selected{/if}>{lang('transition_bounce_right_left', 'admin')}</option>
			
			<option value="9" {if $slider_style == 9}selected{/if}>{lang('transition_fade_down', 'admin')}</option>
			<option value="10" {if $slider_style == 10}selected{/if}>{lang('transition_fade_up', 'admin')}</option>
			<option value="11" {if $slider_style == 11}selected{/if}>{lang('transition_fade_left_right', 'admin')}</option>
			<option value="12" {if $slider_style == 12}selected{/if}>{lang('transition_fade_right_left', 'admin')}</option>
			
			<option value="13" {if $slider_style == 13}selected{/if}>{lang('transition_fade_top_left_bottom_right', 'admin')}</option>
			<option value="14" {if $slider_style == 14}selected{/if}>{lang('transition_fade_top_right_bottom_left', 'admin')}</option>
			<option value="15" {if $slider_style == 15}selected{/if}>{lang('transition_fade_bottom_left_top_right', 'admin')}</option>
			<option value="16" {if $slider_style == 16}selected{/if}>{lang('transition_fade_bottom_right_top_left', 'admin')}</option>
			
			<option value="17" {if $slider_style == 17}selected{/if}>{lang('transition_fade_down_big', 'admin')}</option>
			<option value="18" {if $slider_style == 18}selected{/if}>{lang('transition_fade_up_big', 'admin')}</option>
			<option value="19" {if $slider_style == 19}selected{/if}>{lang('transition_fade_left_right_big', 'admin')}</option>
			<option value="20" {if $slider_style == 20}selected{/if}>{lang('transition_fade_right_left_big', 'admin')}</option>
			
			<option value="21" {if $slider_style == 21}selected{/if}>{lang('transition_rotate_down_left', 'admin')}</option>
			<option value="22" {if $slider_style == 22}selected{/if}>{lang('transition_rotate_down_right', 'admin')}</option>
			<option value="23" {if $slider_style == 23}selected{/if}>{lang('transition_rotate_up_left', 'admin')}</option>
			<option value="24" {if $slider_style == 24}selected{/if}>{lang('transition_rotate_up_right', 'admin')}</option>
			
			<option value="25" {if $slider_style == 25}selected{/if}>{lang('transition_roll', 'admin')}</option>
			
			<option value="26" {if $slider_style == 26}selected{/if}>{lang('transition_slide_down', 'admin')}</option>
			<option value="27" {if $slider_style == 27}selected{/if}>{lang('transition_slide_up', 'admin')}</option>
			<option value="28" {if $slider_style == 28}selected{/if}>{lang('transition_slide_left_right', 'admin')}</option>
			<option value="29" {if $slider_style == 29}selected{/if}>{lang('transition_slide_right_left', 'admin')}</option>
		</select>
		</div>
		</div>

		<button type="submit" class="btn btn-secondary">{lang('save_settings', 'admin')}</button>
	</form>
	</div>
</div>
{/if}

<div class="acp-panel">
	<div class="acp-panel-head">{lang('slides', 'admin')} (<div style="display:inline;" id="slider_count">{if !$slides}0{else}{count($slides)}{/if}</div>)
	{if hasPermission("addSlider")}<a class="btn btn-secondary pull-right" href="{$url}admin/slider/new">{lang('create_slide', 'admin')}</a>{/if}
	</div>
	<div class="acp-panel-body">
		<table class="table table-responsive-md table-hover">
		<thead>
			<tr>
				<th>{lang('sort', 'admin')}</th>
				<th>{lang('image', 'admin')}</th>
				<th>{lang('header', 'admin')}</th>
				<th style="text-align: center;">{lang('action', 'admin')}</th>
			</tr>
		</thead>
		<tbody>
		{if $slides}
		{foreach from=$slides item=slide}
			<tr>
				<td>
					{if hasPermission("editSlider")}
						<a href="javascript:void(0)" onClick="Slider.move('up', {$slide.id}, this)" data-toggle="tooltip" data-placement="bottom" title="{lang('move_up', 'admin')}"><i class="fa-duotone fa-up-from-bracket"></i></a>
						<a href="javascript:void(0)" onClick="Slider.move('down', {$slide.id}, this)" data-toggle="tooltip" data-placement="bottom" title="{lang('move_down', 'admin')}"><i class="fa-duotone fa-down-to-bracket"></i></a>
					{/if}
				</td>
				<td><b>{$slide.image}</b></td>
				<td>{$slide.header}</td>
				<td style="text-align:center;">
					{if hasPermission("editSlider")}
					<a class="btn btn-secondary" href="{$url}admin/slider/edit/{$slide.id}">{lang('edit', 'admin')}</a>
					{/if}
					&nbsp;
					{if hasPermission("deleteSlider")}
					<a class="btn btn-secondary" href="javascript:void(0)" onClick="Slider.remove({$slide.id}, this)">{lang('delete', 'admin')}</a>
					{/if}
				</td>
			</tr>
		{/foreach}
		</tbody>
		</table>
		{/if}
	</div>
</div>
