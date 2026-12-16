{foreach from=$results item=order_log}
	<table class="table table-responsive-md table-hover">
		<tr>
			<td width="20%">{date("Y/m/d", $order_log.timestamp)}</td>
			<td width="16%">
				<a href="{$url}profile/{$order_log.user_id}" target="_blank">
					{$order_log.username}
				</a>
			</td>

			<td width="35%">
				{if $order_log.vp_cost}<img src="{$url}application/images/icons/lightning.png" align="absmiddle" style="margin:0;opacity:1;" /> <b>{$order_log.vp_cost} {lang('vp', 'store')}</b>&nbsp;&nbsp;&nbsp;{/if}
				{if $order_log.dp_cost}<img src="{$url}application/images/icons/coins.png" align="absmiddle"  style="margin:0;opacity:1;"/> <b>{$order_log.dp_cost} {lang('dp', 'store')}</b>{/if}
			</td>

			<td>
				<a data-toggle="tooltip" data-placement="top" title="{foreach from=$order_log.json item=item}{$item.itemName} {lang('to', 'store')} {$item.characterName}<br />{/foreach}">{count($order_log.json)} {lang('items', 'store')}</a>
			</td>

			{if $order_log.completed == '0' && hasPermission("canRefundOrders")}
				<td style="text-align:right;">
					<a class="btn btn-secondary" href="javascript:void(0)" onClick="Orders.refund({$order_log.id}, this)">{lang('refund', 'store')}</a>
				</td>
			{/if}
		</tr>
	</table>
{/foreach}