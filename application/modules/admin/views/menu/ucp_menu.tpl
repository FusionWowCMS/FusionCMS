<script type="text/javascript">
    const customPages = JSON.parse('{json_encode($pages)}');
</script>
<style>
    .iconpicker-popover.popover {
        width: auto;
    }
</style>
<div class="row" id="main_link">
    <div class="col-12">
        <div class="acp-panel">
            <header class="acp-panel-head">
                {lang('ucp_menu_links', 'admin')} (
                <div style="display:inline;">{if !$links}0{else}{count($links)}{/if}</div>
                )
                {if hasPermission("addMenuLinks")}<button class="btn btn-secondary pull-right" href="javascript:void(0)" onClick="UcpMenu.add()">{lang('create_link', 'admin')}</button>{/if}
            </header>
            <div class="acp-panel-body">
                <table class="table table-responsive-md table-hover">
                    <thead>
                        <tr>
                            <th>{lang('sort', 'admin')}</th>
                            <th>{lang('icon', 'admin')}</th>
                            <th>{lang('name', 'admin')}</th>
                            <th>{lang('link', 'admin')}</th>
                            <th>{lang('group', 'admin')}</th>
                            <th>{lang('permission', 'admin')}</th>
                            <th style="text-align: center;">{lang('action', 'admin')}</th>
                        </tr>
                    </thead>
                    <tbody>
                        {if $links}
                        {foreach from=$links item=link}
                        <tr>
                            <td>
                                {if hasPermission("editMenuLinks")}
                                <a href="javascript:void(0)" onClick="UcpMenu.move('up', {$link.id}, this)" data-bs-toggle="tooltip" data-bs-placement="top" title="{lang('move_up', 'admin')}"><i class="fa-duotone fa-up-from-bracket"></i></a>
                                <a href="javascript:void(0)" onClick="UcpMenu.move('down', {$link.id}, this)" data-bs-toggle="tooltip" data-bs-placement="top" title="{lang('move_down', 'admin')}"><i class="fa-duotone fa-down-to-bracket"></i></a>
                                {/if}
                            </td>
                            <td>{$link.icon}</td>
                            <td>{langColumn($link.name)}</td>
                            <td><a href="{$link.link}" target="_blank">{$link.link_short}</a></td>
                            <td>{$link.group}</td>
                            <td>{$link.permission} - {$link.permissionModule}</td>
                            <td style="text-align: center;">
                                {if hasPermission("editMenuLinks")}
                                <a class="btn btn-secondary" href="{$url}admin/ucpmenu/edit/{$link.id}">{lang('edit', 'admin')}</a>
                                {/if}
                                {if hasPermission("deleteMenuLinks")}
                                <a class="btn btn-secondary" href="javascript:void(0)" onClick="UcpMenu.remove({$link.id}, this)">{lang('delete', 'admin')}</a>
                                {/if}
                            </td>
                        </tr>
                        {/foreach}
                        {/if}
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <div class="col-12">
        <div class="acp-panel mt-4" id="add_link" style="display:none;">
            <div class="acp-panel-head">{lang('new_ucp_menu', 'admin')}</div>
            <div class="acp-panel-body">
                <div class="col-12">
                    <form role="form" onSubmit="UcpMenu.create(this); return false" id="submit_form">
                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="name" id="languages">{lang('title', 'admin')}</label>
                            <div class="acp-control">
                                <input class="form-control acp-input w-full" type="text" name="name" id="name" placeholder="{lang('link_placeholder', 'admin')}" />
                            </div>
                        </div>

                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="description">{lang('description', 'admin')}</label>
                            <div class="acp-control">
                                <input class="form-control acp-input w-full" type="text" name="description" id="description" placeholder="">
                            </div>
                        </div>

                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="icon">{lang('icon', 'admin')}</label>
                            <div class="acp-control">
                                <input data-placement="top" class="form-control acp-input icp w-full" type="text" name="icon" id="icon"/>
                            </div>
                        </div>
                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="link" data-toggle="tooltip" data-placement="bottom" title="{lang('external_links_https', 'admin')}">{lang('url', 'admin')} ({lang('or', 'admin')} <a href="javascript:void(0)" onClick="UcpMenu.selectCustom()">{lang('select_from_custom_pages', 'admin')}</a>) <a>(?)</a></label>
                            <div class="acp-control">
                                <input class="form-control acp-input w-full" type="text" name="link" id="link" placeholder="{lang('https_placeholder', 'admin')}"/>
                            </div>
                        </div>
                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="group">{lang('group', 'admin')}</label>
                            <div class="acp-control">
                                <input class="form-control acp-input w-full" type="number" name="group" id="group" value="1"/>
                            </div>
                        </div>
                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="permission">{lang('permission', 'admin')}</label>
                            <div class="acp-control">
                                <input class="form-control acp-input w-full" type="text" name="permission" id="permission" />
                            </div>
                        </div>
                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="permissionModule">{lang('permission_module', 'admin')}</label>
                            <div class="acp-control">
                                <input class="form-control acp-input w-full" type="text" name="permissionModule" id="permissionModule" />
                            </div>
                        </div>
                        <button type="submit" class="btn btn-secondary">{lang('submit_link', 'admin')}</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    require([Config.URL + "application/themes/admin/assets/js/mli.js"], function()
    {
    	new MultiLanguageInput($("#name"));
    });
</script>
