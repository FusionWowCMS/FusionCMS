<section class="acp-panel acp-panel-flush">
	<div class="acp-panel-head">
		<h3 class="acp-panel-title"><i class="fa-duotone fa-users"></i> {lang('accounts', 'admin')}</h3>
	</div>
	<div class="acp-panel-body acp-accounts-panel">
		<table class="table table-hover" id="acclist" style="width:100%">
			<thead>
				<tr>
					<th>{lang('id', 'admin')}</th>
					<th>{lang('username', 'admin')}</th>
					<th>{lang('email', 'admin')}</th>
					<th>{lang('join_date', 'admin')}</th>
					<th>{lang('expansion', 'admin')}</th>
					<th style="width:90px">{lang('action', 'admin')}</th>
				</tr>
			</thead>
			<tbody></tbody>
		</table>
	</div>
</section>

<script>
$(document).ready(function() {
    var table = $('#acclist').DataTable({
        "processing": true,
        "serverSide": true,
        "dom": '<"acp-dt-top"fi>r<"acp-dt-table"t><"acp-dt-bottom"lp>',
        "ajax": {
            "url": "{$url}admin/accounts/get_accs_ajax",
            "type": "POST",
            "data": function(d) {
                d.csrf_token_name = Config.CSRF;
                d.search = $('#acclist_filter input').val() || '';
            }
        },
        "columns": [
            { "data": "id" },
            { "data": "username" },
            { "data": "email" },
            { "data": "joindate" },
            { "data": "expansion" },
            { "data": null, "render": function(data, type, row, meta) {
                return '<a class="btn btn-secondary btn-sm" href="{$url}admin/accounts/get/' + row.id + '">{lang('view', 'admin')}</a>';
            }, "orderable": false }
        ]
    });

    $('#acclist_filter input').addClass('form-control acp-input');
});
</script>
