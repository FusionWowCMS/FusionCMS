<div class="acp-page-head">
	<div>
		<span class="acp-eyebrow"><i class="fa-duotone fa-envelope"></i> {lang('sent_email_log', 'admin')}</span>
		<h2>{lang('sent_email_log', 'admin')}</h2>
	</div>
	<div class="acp-toolbar">
		<span class="acp-badge acp-badge-primary"><i class="fa-duotone fa-paper-plane"></i> {if $emaillogs}{count($emaillogs)}{else}0{/if}</span>
	</div>
</div>

<section class="acp-panel acp-panel-flush">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-paper-plane"></i> {lang('sent_email_log', 'admin')}</h3>
	</div>
	<div class="acp-panel-body">
		{if $emaillogs}
		<table class="table table-hover acp-emaillogs-table" id="emaillogs" style="width:100%">
			<thead>
				<tr>
					<th>#</th>
					<th>{lang('user', 'admin')}</th>
					<th>{lang('email', 'admin')}</th>
					<th>{lang('subject', 'admin')}</th>
					<th>{lang('time', 'admin')}</th>
					<th style="width:90px;text-align:center">{lang('message', 'admin')}</th>
				</tr>
			</thead>
			<tbody>
				{foreach from=$emaillogs item=log}
				<tr>
					<td><span class="acp-badge">#{$log.id}</span></td>
					<td>{$CI->user->getUsername($log.uid)}</td>
					<td><a href="mailto:{$log.email}">{$log.email}</a></td>
					<td><strong>{$log.subject}</strong></td>
					<td style="white-space:nowrap">{date("Y-m-d H:i:s", $log.timestamp)}</td>
					<td style="text-align:center">
						<button type="button" class="btn btn-secondary btn-sm acp-mail-view" data-message="{$log.message|escape:'html':'UTF-8'}" data-subject="{$log.subject|escape:'html':'UTF-8'}" title="{lang('message', 'admin')}">
							<i class="fa-duotone fa-eye"></i>
						</button>
					</td>
				</tr>
				{/foreach}
			</tbody>
		</table>
		{else}
		<div class="acp-empty">
			<i class="fa-duotone fa-envelope-open"></i>
			{lang('no_logs_available', 'admin')}
		</div>
		{/if}
	</div>
</section>

<div class="modal fade" id="acpMailModal" tabindex="-1" aria-hidden="true">
	<div class="modal-dialog modal-lg modal-dialog-centered">
		<div class="modal-content acp-mail-modal">
			<div class="modal-header">
				<h5 class="modal-title"><i class="fa-duotone fa-envelope-open me-2"></i><span id="acpMailSubject"></span></h5>
				<button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
			</div>
			<div class="modal-body">
				<pre id="acpMailBody" class="acp-mail-body"></pre>
			</div>
		</div>
	</div>
</div>

<script>
$(document).ready(function () {
	$('#emaillogs').DataTable({
		"order": [[0, "desc"]],
		"pageLength": 10,
		"columnDefs": [{ "orderable": false, "targets": [5] }],
		"language": { "search": "", "searchPlaceholder": "Search emails..." }
	});

	$('#emaillogs').on('click', '.acp-mail-view', function () {
		$('#acpMailSubject').text($(this).data('subject'));
		$('#acpMailBody').text($(this).data('message'));
		new bootstrap.Modal(document.getElementById('acpMailModal')).show();
	});
});
</script>
