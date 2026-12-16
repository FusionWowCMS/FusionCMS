{TinyMCE()}
<div class="acp-panel">
    <header class="acp-panel-head">
        {lang('edit_sidebox', 'admin')} <a class="btn btn-secondary pull-right" href="{$url}admin/sidebox">{lang('back', 'admin')}</a>
    </header>
    <div class="acp-panel-body">
        <form role="form" onSubmit="Sidebox.save(this, {$sidebox.id}); return false" id="submit_form">
            <div class="acp-field row">
                <label class="acp-label col-form-label" for="displayName">{lang('headline', 'admin')}</label>
                <div class="acp-control">
                    <input class="form-control acp-input w-full" type="text" name="displayName" id="displayName" value="{htmlspecialchars($sidebox.displayName)}"/>
                </div>
            </div>
            <div class="acp-field row">
                <label class="acp-label col-form-label" for="type">{lang('sidebox_module', 'admin')}</label>
                <div class="acp-control">
                    <select class="form-control acp-input w-full" id="type" name="type" onChange="Sidebox.toggleCustom(this)">
                        {foreach from=$sideboxModules item=module key=name}
                        <option value="{$name}" {if $sidebox.type == preg_replace("/sidebox_/", "", $name)}selected{/if}>{$module.name}</option>
                        {/foreach}
                    </select>
                </div>
            </div>
            <div class="acp-field row">
                <label class="acp-label col-form-label" for="visibility">{lang('visibility_mode', 'admin')}</label>
                <div class="acp-control">
                    <select class="form-control acp-input w-full" name="visibility" id="visibility" onChange="if(this.value == 'group'){ $('#groups').fadeIn(300); } else { $('#groups').fadeOut(300); }">
                        <option value="everyone" {if !$sidebox.permission}selected{/if}>{lang('visible_to_everyone', 'admin')}</option>
                        <option value="group" {if $sidebox.permission}selected{/if}>{lang('controlled_per_group', 'admin')}</option>
                    </select>
                </div>
                <div {if !$sidebox.permission}style="display:none"{/if} id="groups">
                    {lang('manage_group_visibility_prefix', 'admin')} <a href="{$url}admin/aclmanager/groups">{lang('group_manager', 'admin')}</a> {lang('after_create_sidebox', 'admin')}
                </div>
            </div>
            <div class="acp-field row mb-3">
                <label class="acp-label col-form-label" for="location">{lang('location', 'admin')}</label>
                <div class="acp-control">
                    <select class="form-control acp-input w-full" name="location" id="location">
                        <option value="side" {if $sidebox.location == 'side'}selected{/if}>{lang('location_side', 'admin')}</option>
                        <option value="top" {if $sidebox.location == 'top'}selected{/if}>{lang('location_top_before_news', 'admin')}</option>
                        <option value="bottom" {if $sidebox.location == 'bottom'}selected{/if}>{lang('location_bottom_after_news', 'admin')}</option>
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
                                        <input class="form-check-input" type="checkbox" name="pages[]" id="page_{$item}" value="{$item}" {if $sidebox.pages|is_array && in_array($item, $sidebox.pages)}checked{/if} {if $sidebox.pages|is_array && in_array('*', $sidebox.pages)}disabled{/if} />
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
                                    <input class="form-check-input" type="checkbox" name="pages[]" id="page_*" value="*" onclick="[...document.querySelectorAll('input[name=\'pages[]\']')].map(el => { if(el.value === '*') { return; } if(this.checked) { el.disabled = true; } else { el.disabled = false; } })" {if $sidebox.pages|is_array && in_array('*', $sidebox.pages)}checked{/if} />
                                    <label class="form-check-label" for="page_*">{lang('visible_all_pages', 'admin')}</label>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            {/if}
            {* Pages.End *}
        </form>
        <div id="custom_field" style="padding-top:0px;padding-bottom:0px;{if $sidebox.type != "custom"}display:none{/if}" >
        <textarea name="content" class="form-control acp-input mb-3" id="content" cols="30" rows="10">{$sideboxCustomText}</textarea>
    </div>
    <form class="mt-3" role="form" onSubmit="Sidebox.save(document.getElementById('submit_form'), {$sidebox.id}); return false">
        <button type="submit" class="btn btn-secondary">{lang('save_sidebox', 'admin')}</button>
    </form>
</div>
</div>
<script>
    require([Config.URL + "application/themes/admin/assets/js/mli.js"], function()
    {
    	new MultiLanguageInput($("#displayName"));
    });
</script>