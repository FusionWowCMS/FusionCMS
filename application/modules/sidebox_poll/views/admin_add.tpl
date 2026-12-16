<div class="acp-panel">
	<div class="acp-panel-head">New poll</div>
	<div class="acp-panel-body">

	<form onSubmit="Poll.create(this); return false" id="submit_form">
		<div class="acp-field row">
		<label class="acp-label col-form-label" for="question">Question</label>
		<div class="acp-control">
			<input class="form-control acp-input" type="text" name="question" id="question"/>
		</div>
		</div>

		<div class="acp-field row mb-3">
		<label class="acp-label col-form-label">Answers (<a href="javascript:void(0)" onClick="Poll.addAnswer()">add more</a>)</label>
		<div class="acp-control" id="answer_fields">
			<input class="form-control acp-input mb-3" type="text" name="answer_1" id="answer_1" placeholder="Answer 1"/>
			<input class="form-control acp-input mb-3" type="text" name="answer_2" id="answer_2" placeholder="Answer 2"/>
		</div>
		</div>

		<button type="submit" class="btn btn-secondary">Submit poll</button>
	</form>
	</div>
</div>