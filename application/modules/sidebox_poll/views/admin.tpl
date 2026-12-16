<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-chart-simple"></i> Polls</span>
		<h2>Polls <span class="acp-badge acp-badge-primary" id="polls_count">{if !$polls}0{else}{count($polls)}{/if}</span></h2>
	</div>
	<div class="acp-toolbar">
		{if hasPermission("createPoll")}
			<a class="btn btn-primary" href="{$url}sidebox_poll/admin/new"><i class="fa-duotone fa-plus"></i> Create poll</a>
		{/if}
	</div>
</div>

<section class="acp-panel" id="main_polls">
	{if $polls}
		{foreach from=$polls item=poll}
		<div class="acp-panel" style="box-shadow:none;background:var(--acp-surface-2);margin-bottom:16px;padding:16px">
			<div class="acp-panel-head" style="margin-bottom:12px">
				<h3 class="acp-panel-title">
					{if isset($poll.active)}<span class="acp-badge acp-badge-success">Current</span>{/if}
					<b>{$poll.question}</b>
				</h3>
				<a class="btn btn-danger btn-sm" href="javascript:void(0)" onClick="Poll.remove({$poll.questionid}, this)"><i class="fa-duotone fa-trash"></i> Delete</a>
			</div>
			{if $poll.answers}
			<div class="acp-table-wrap">
				<table class="table">
					<tbody>
						{foreach from=$poll.answers item=answer}
						<tr>
							<td style="width:110px"><strong>{$answer.votes} ({if $answer.votes != 0 && $poll.total != 0}{round(($answer.votes / $poll.total) * 100)}{else}0{/if}%)</strong></td>
							<td>{$answer.answer}</td>
						</tr>
						{/foreach}
					</tbody>
				</table>
			</div>
			{/if}
		</div>
		{/foreach}
	{/if}
	<div class="acp-notice">
		<i class="fa-duotone fa-circle-info"></i>
		<div>To display the poll, please <b><a href="{$url}admin/sidebox">create the poll sidebox</a></b></div>
	</div>
</section>

<section class="acp-panel" id="add_polls" style="display:none">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><a href="javascript:void(0)" onClick="Poll.add()">Polls</a> <i class="fa-duotone fa-arrow-left"></i> New poll</h3>
	</div>
	<form onSubmit="Poll.create(this); return false" id="submit_form">
		<div class="acp-field" style="margin-bottom:14px">
			<label for="question">Question</label>
			<input class="form-control acp-input" type="text" name="question" id="question"/>
		</div>

		<div class="acp-field" style="margin-bottom:14px">
			<label>Answers (<a href="javascript:void(0)" onClick="Poll.addAnswer()">add more</a>)</label>
			<div id="answer_fields" class="acp-grid" style="gap:10px">
				<input class="form-control acp-input" type="text" name="answer_1" id="answer_1" placeholder="Answer 1"/>
				<input class="form-control acp-input" type="text" name="answer_2" id="answer_2" placeholder="Answer 2"/>
			</div>
		</div>

		<button type="submit" class="btn btn-primary"><i class="fa-duotone fa-floppy-disk"></i> Submit poll</button>
	</form>
</section>
