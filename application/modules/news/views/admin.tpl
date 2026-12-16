{TinyMCE()}
<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-newspaper"></i> {lang('articles', 'news')}</span>
		<h2>{lang('articles', 'news')} <span class="acp-badge acp-badge-primary" id="article_count">{if !$news}0{else}{count($news)}{/if}</span></h2>
	</div>
	<div class="acp-toolbar">
		{if hasPermission("canAddArticle")}
			<a class="btn btn-primary" href="{$url}news/admin/new"><i class="fa-duotone fa-plus"></i> {lang('create_article', 'news')}</a>
		{/if}
	</div>
</div>

<section class="acp-panel acp-panel-flush">
	<div class="acp-table-wrap" style="border:0;border-radius:0">
		<table class="table table-hover">
			<thead>
			<tr>
				<th scope="col">{lang('headline', 'news')}</th>
				<th scope="col">{lang('from', 'news')}</th>
				<th scope="col">{lang('date', 'news')}</th>
				<th scope="col">{lang('comments', 'news')}</th>
				<th scope="col" style="text-align:center">{lang('actions', 'news')}</th>
			</tr>
			</thead>
			<tbody>
			{if $news}
				{foreach from=$news item=article}
					<tr>
						<td style="width:38%"><strong>{$article.headline}</strong></td>
						<td style="width:12%">{$article.nickname}</td>
						<td style="width:12%;white-space:nowrap">{date("Y/m/d", $article.timestamp)}</td>
						<td>{if $article.comments != -1}{$article.comments}{else}{lang('off', 'news')}{/if}</td>
						<td style="text-align:center">
							{if $article.id > 0}
							<div class="acp-toolbar" style="justify-content:center">
								{if hasPermission("canEditArticle")}
									<a class="btn btn-secondary btn-sm" href="{$url}news/admin/edit/{$article.id}"><i class="fa-duotone fa-pen"></i> {lang('edit', 'news')}</a>
								{/if}
								{if hasPermission("canRemoveArticle")}
									<a class="btn btn-danger btn-sm" href="javascript:void(0)" onClick="News.remove({$article.id}, this)"><i class="fa-duotone fa-trash"></i> {lang('delete', 'news')}</a>
								{/if}
							</div>
							{/if}
						</td>
					</tr>
				{/foreach}
			{else}
				<tr><td colspan="5"><div class="acp-empty"><i class="fa-duotone fa-newspaper"></i></div></td></tr>
			{/if}
			</tbody>
		</table>
	</div>
</section>
