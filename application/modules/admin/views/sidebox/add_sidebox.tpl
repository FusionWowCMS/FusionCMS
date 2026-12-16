{TinyMCE()}
<div class="acp-panel">
    <div class="acp-panel-head">
        {lang('new_sidebox', 'admin')}<a class="btn btn-secondary pull-right" href="{$url}admin/sidebox">{lang('back', 'admin')}</a>
    </div>
    <div class="acp-panel-body">
        <form role="form" onSubmit="Sidebox.create(this); return false" id="submit_form">
            <div class="acp-field row">
                <label class="acp-label col-form-label" for="displayName">{lang('headline', 'admin')}</label>
                <div class="acp-control">
                    <input class="form-control acp-input w-full" type="text" name="displayName" id="displayName" />
                </div>
            </div>
            <div class="acp-field row">
                <label class="acp-label col-form-label" for="type">{lang('sidebox_module', 'admin')}</label>
                <div class="acp-control">
                    <select class="form-control acp-input w-full" id="type" name="type" onChange="Sidebox.toggleCustom(this)">
                        {foreach from=$sideboxModules item=module key=name}
                        <option value="{$name}">{$module.name}</option>
                        {/foreach}
                    </select>
                </div>
            </div>
            <div class="acp-field row">
                <label class="acp-label col-form-label" for="visibility">{lang('visibility_mode', 'admin')}</label>
                <div class="acp-control">
                    <select class="form-control acp-input w-full" name="visibility" id="visibility" onChange="if(this.value == 'group'){ $('#groups').fadeIn(300); } else { $('#groups').fadeOut(300); }">
                        <option value="everyone" selected>{lang('visible_to_everyone', 'admin')}</option>
                        <option value="group">{lang('controlled_per_group', 'admin')}</option>
                    </select>
                    <div style="display:none" id="groups">
                        {lang('manage_group_visibility_prefix', 'admin')} <a href="{$url}admin/aclmanager/groups">{lang('group_manager', 'admin')}</a> {lang('after_create_sidebox', 'admin')}
                    </div>
                </div>
            </div>
            <div class="acp-field row mb-3">
                <label class="acp-label col-form-label" for="location">{lang('location', 'admin')}</label>
                <div class="acp-control">
                    <select class="form-control acp-input w-full" name="location" id="location">
                        <option value="side" selected>{lang('location_side', 'admin')}</option>
                        <option value="top">{lang('location_top_before_news', 'admin')}</option>
                        <option value="bottom">{lang('location_bottom_after_news', 'admin')}</option>
                    </select>
                </div>
            </div>

            {* Pages.Start *}
            {if isset($pages) && $pages|is_array && count($pages)}
                <div class="acp-field row mb-3">
                    <label class="acp-label col-form-label">{lang('pages', 'admin')}</label>
                    <div class="acp-control">
                        <div class="row row-cols-2 row-cols-md-6">
                            {foreach from=$pages item=item}
                                <div class="col">
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" name="pages[]" id="page_{$item}" value="{$item}" checked />
                                        <label class="form-check-label" for="page_{$item}">{$item}</label>
                                    </div>
                                </div>
                            {/foreach}
                        </div>

                        <hr class="my-3" />

                        <div class="row row-cols-2 row-cols-md-6 justify-content-md-end">
                            <div class="col">
                                <a href="javascript:void(0)" onclick="[...document.querySelectorAll('input[name=\'pages[]\']')].map(el => { if(el.value === '*') { return; } el.checked = true; })"><i class="fa-duotone fa-toggle-on align-top"></i> {lang('check_all', 'admin')}</a>
                            </div>

                            <div class="col">
                                <a href="javascript:void(0)" onclick="[...document.querySelectorAll('input[name=\'pages[]\']')].map(el => { if(el.value === '*') { return; } el.checked = false; })"><i class="fa-duotone fa-toggle-off align-top"></i> {lang('uncheck_all', 'admin')}</a>
                            </div>

                            <div class="col">
                                <div class="form-check form-switch">
                                    <input class="form-check-input" type="checkbox" name="pages[]" id="page_*" value="*" onclick="[...document.querySelectorAll('input[name=\'pages[]\']')].map(el => { if(el.value === '*') { return; } if(this.checked) { el.disabled = true; } else { el.disabled = false; } })" />
                                    <label class="form-check-label" for="page_*">{lang('visible_all_pages', 'admin')}</label>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            {/if}
            {* Pages.End *}

            <div class="mb-3" id="custom_field">
                <textarea name="content" class="form-control acp-input" id="customContent"></textarea>
            </div>
            <button type="submit" class="btn btn-secondary">{lang('submit_sidebox', 'admin')}</button>
        </form>
    </div>
</div>
<script>
    require([Config.URL + "application/themes/admin/assets/js/mli.js"], function()
    {
    	new MultiLanguageInput($("#displayName"));
    });
</script>
