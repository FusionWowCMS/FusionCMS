<div class="acp-panel">
	<div class="acp-panel-head">
		{lang('failed_orders_week', 'store')}
	</div>
	<div class="acp-panel-body">
	<span>
		{lang('failed_orders_desc', 'store')}
	</span>

		{if $failed}
			<table class="table table-responsive-md table-hover">
				{foreach from=$failed item=failed_log}
					<tr>
						<td width="20%">{date("Y/m/d", $failed_log.timestamp)}</td>
						<td width="16%">
							<a href="{$url}admin/accounts/get/{$failed_log.user_id}" target="_blank">
								{$failed_log.username}
							</a>
						</td>

						<td width="35%">
							{if $failed_log.vp_cost}<img src="{$url}application/images/icons/lightning.png" align="absmiddle" style="margin:0px;opacity:1;" /> <b>{$failed_log.vp_cost} {lang('vp', 'store')}</b>&nbsp;&nbsp;&nbsp;{/if}
							{if $failed_log.dp_cost}<img src="{$url}application/images/icons/coins.png" align="absmiddle"  style="margin:0px;opacity:1;"/> <b>{$failed_log.dp_cost} {lang('dp', 'store')}</b>{/if}
						</td>

						<td>
							<a data-bs-toggle="tooltip" data-placement="top" data-html="true" title="{foreach from=$failed_log.json item=item}{$item.itemName} {lang('to', 'store')} {$item.characterName}<br>{/foreach}">{count($failed_log.json)} {lang('items', 'store')}</a>
						</td>

						{if hasPermission("canRefundOrders")}
							<td style="text-align:right;">
								<a class="btn btn-secondary" href="javascript:void(0)" onClick="Orders.refund({$failed_log.id}, this)">{lang('refund', 'store')}</a>
							</td>
						{/if}
					</tr>
				{/foreach}
			</table>
		{/if}
	</div>
</div>

<div class="acp-panel">
	<div class="acp-panel-head">
		{lang('last_successful_orders', 'store')}
	</div>
	<div class="acp-panel-body">
		<form class="input-group mb-3" onSubmit="Orders.search('successful'); return false">
			<input class="form-control acp-input w-full" type="text" name="search_successful" id="search_successful" placeholder="{lang('search_by_username', 'store')}" style="width:90%;margin-right:5px;"/>

			<button type="submit" class="btn btn-primary">{lang('search', 'store')}</button>
		</form>

		<span id="order_list_successful">
		{if $completed}
			{foreach from=$completed item=completed_log}
				<table class="table table-responsive-md table-hover">
					<tbody style="border-top:none">
					<tr>
						<td width="20%">{date("Y/m/d", $completed_log.timestamp)}</td>
						<td width="16%">
							<a href="{$url}admin/accounts/get/{$completed_log.user_id}" target="_blank">
								{$completed_log.username}
							</a>
						</td>

						<td width="35%">
							{if $completed_log.vp_cost}<img src="{$url}application/images/icons/lightning.png" align="absmiddle" style="margin:0px;opacity:1;" /> <b>{$completed_log.vp_cost} {lang('vp', 'store')}</b>&nbsp;&nbsp;&nbsp;{/if}
							{if $completed_log.dp_cost}<img src="{$url}application/images/icons/coins.png" align="absmiddle"  style="margin:0px;opacity:1;"/> <b>{$completed_log.dp_cost} {lang('dp', 'store')}</b>{/if}
						</td>

						<td>
							<a data-toggle="tooltip" data-placement="top" data-html="true" title="{foreach from=$completed_log.json item=item}{$item.itemName} {lang('to', 'store')} {$item.characterName}<br />{/foreach}">{count($completed_log.json)} {lang('items', 'store')}</a>
						</td>
					</tbody>
					</tr>
				</table>
			{/foreach}
		{/if}
	</span>
	</div>
</div>