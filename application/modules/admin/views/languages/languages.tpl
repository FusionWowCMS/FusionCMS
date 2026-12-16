<section class="acp-panel" id="main_link">
	<header class="acp-panel-head">
		{lang('languages', 'admin')} (<div style="display:inline;" id="logs_count">{if !$languages}0{else}{count($languages)}{/if}</div>)
	</header>

<div class="acp-panel-body">
<table class="table table-responsive-md table-hover mb-0" id="log_list">
	<thead>
		<tr>
			<th>{lang('language', 'admin')}</th>
			<th></th>
		</tr>
	</thead>
	<tbody>
	{if $languages}
		{foreach from=$languages item=language key=flag}
				<tr>
				<td><img src="{$url}application/images/flags/{$flag}.png" alt="{$flag}"> {ucfirst($language)}</td>
				
				<td>{if $language == $default}
						<div style="color:green" class="pull-right">{lang('default_language', 'admin')}</div>
					{elseif hasPermission("changeDefaultLanguage")}
						<a class="btn btn-secondary pull-right" href="javascript:void(0)" onClick="Languages.set('{$language}')">{lang('set_as_default', 'admin')}</a>
					{/if}
				</td>
				</tr>
		{/foreach}
	{/if}
	</tbody>
</table>
</div>
</div>
