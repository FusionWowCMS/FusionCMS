<div class="acp-panel">
	<div class="acp-panel-head"><a href='{$url}store/admin_items' data-bs-toggle="tooltip" data-placement="top" title="{lang('return', 'store')}">{lang('groups', 'store')}</a> &rarr; {lang('edit_group', 'store')}</div>
	<div class="acp-panel-body">
		<form onSubmit="Items.editGroup({$group.id}, this); return false">
			<div class="acp-field row">
				<div class="col-sm-6 mb-3">
					<label class="col-form-label" for="title">{lang('group_name', 'store')}</label>
					<input class="form-control acp-input w-full" type="text" name="title" id="title" value="{$group.title}">
				</div>

				<div class="col-sm-6 mb-3">
					<label class="col-form-label" for="icon">{lang('group_icon', 'store')}</label>
					<input class="form-control acp-input icp w-full" type="text" name="icon" id="icon" value="{$group.icon}" />
				</div>

				<div class="col-sm-6 mb-3">
					<label class="col-form-label" for="order" data-bs-toggle="tooltip" data-placement="top" title="{lang('group_order_tip', 'store')}">{lang('group_order', 'store')}</label>
					<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 9999 }'>
						<div class="input-group">
							<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="order" id="order" value="{$group.orderNumber}">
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

			<button type="submit" class="btn btn-secondary">{lang('edit_group_button', 'store')}</button>
		</form>
	</div>
</div>

<script>
	$(document).ready(function() {
		$('.icp').iconpicker().show();
	});
</script>