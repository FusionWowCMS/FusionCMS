<div class="row">
    <div class="col-xs-12 col-sm-12 col-lg-12 mb-3">
        <div class="acp-panel">
            <header class="acp-panel-head">
                {lang('value_list', 'donate')} <p class="pull-right" style="margin: 0px;">{lang('value', 'donate')} <i class="fa-duotone fa-plus" style="cursor:pointer;" onClick="Donate.addValue(); return false"></i></p>
            </header>
            <div class="acp-panel-body">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                        <tr>
                            <th>{lang('price', 'donate')}</th>
                            <th>{lang('points', 'donate')}</th>
                            <th class="text-center">{lang('action', 'donate')}</th>
                        </tr>
                        </thead>
                        {if $values}
                            <tbody id="value_list">
                            {foreach from=$values item=value}
                                <tr data-id="{$value.id}">
                                    <td>{$value.price}</td>
                                    <td>{$value.points}</td>
                                    <td class="text-center" width="50%">
                                        <a href="javascript:void(0)" class="btn btn-secondary" onClick="Donate.updateValue({$value.id}, {$value.price}, {$value.points}); return false">{lang('edit', 'donate')}</a>
                                        <a href="javascript:void(0)" class="btn btn-secondary" onClick="Donate.deleteValue({$value.id}, this); return false">{lang('delete', 'donate')}</a>
                                    </td>
                                </tr>
                            {/foreach}
                            </tbody>
                        {/if}
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>