<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-check-to-slot"></i> {lang('topsites', 'vote')}</span>
		<h2>{lang('topsites', 'vote')} <span class="acp-badge acp-badge-primary" id="topsites_count">{if !$topsites}0{else}{count($topsites)}{/if}</span></h2>
	</div>
	<div class="acp-toolbar">
		{if hasPermission("canCreate")}
			<a class="btn btn-primary" href="{$url}vote/admin/new"><i class="fa-duotone fa-plus"></i> {lang('create_topsite', 'vote')}</a>
		{/if}
	</div>
</div>

<section class="acp-panel acp-panel-flush">
	<div class="acp-table-wrap" style="border:0;border-radius:0">
		<table class="table table-hover">
			<thead>
			<tr>
				<th>{lang('image', 'vote')}</th>
				<th>{lang('name', 'vote')}</th>
				<th>{lang('interval', 'vote')}</th>
				<th style="text-align:center">{lang('action', 'vote')}</th>
			</tr>
			</thead>
			<tbody>
			{foreach from=$topsites item=vote_site}
				<tr>
					<td>{if $vote_site.vote_image}<img src="{$vote_site.vote_image}" style="max-height:34px;opacity:1" />{else}{$vote_site.vote_sitename}{/if}</td>
					<td>{$vote_site.points_per_vote} {lang('voting_point_s', 'vote')}</td>
					<td>{$vote_site.hour_interval} {lang('hours', 'vote')}</td>
					<td style="text-align:center">
						<div class="acp-toolbar" style="justify-content:center">
							{if hasPermission("canEdit")}
								<a class="btn btn-secondary btn-sm" href="{$url}vote/admin/edit/{$vote_site.id}"><i class="fa-duotone fa-pen"></i> {lang('edit', 'vote')}</a>
							{/if}
							{if hasPermission("canDelete")}
								<a class="btn btn-danger btn-sm" href="javascript:void(0)" onClick="Topsites.remove({$vote_site.id}, this)"><i class="fa-duotone fa-trash"></i> {lang('delete', 'vote')}</a>
							{/if}
						</div>
					</td>
				</tr>
			{/foreach}
			</tbody>
		</table>
	</div>
</section>
