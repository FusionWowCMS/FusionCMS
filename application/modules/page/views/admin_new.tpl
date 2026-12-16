<div class="acp-panel">
    <div class="acp-panel-head">
        {lang('new_page', 'page')}<a class="btn btn-secondary pull-right" href="{$url}page/admin">{lang('back', 'page')}</a>
    </div>

    <div class="acp-panel-body">
        <div class="row">
            <div class="tabs">
                <ul class="nav nav-tabs mb-2">
                    {foreach from=$languages item=language key=flag}
                        <li class="nav-item mx-1">
                            <a class="btn btn-secondary" href="#pages_{$flag}" data-bs-target="#pages_{$flag}" data-bs-toggle="tab"> <img class="align-baseline mx-1" src="{$url}application/images/flags/{$flag}.png" alt="{$language}"> {$language}</a>
                        </li>
                    {/foreach}
                </ul>
                <form role="form" onSubmit="Pages.send(); return false">
                    <div class="tab-content" style="background-color: transparent;">
                        {foreach from=$languages item=language key=flag}
                            <div class="tab-pane {if $language@iteration == 1}active{/if}" id="pages_{$flag}">
                                <div class="acp-field row mb-3">
                                    <label class="acp-label col-form-label" for="headline_{$flag}">{lang('headline', 'page')}</label>
                                    <div class="acp-control">
                                        <input class="form-control acp-input w-full" id="headline_{$flag}" __headline__="{$language}">
                                    </div>
                                </div>
                                <div class="acp-field row mb-3">
                                    <label class="acp-label col-form-label" for="pages_content_{$flag}">{lang('content', 'page')}</label>
                                    <div class="acp-control">
                                        <textarea name="pages_content_{$flag}" class="tinymce_{$flag} form-control acp-input" id="pages_content_{$flag}" __content__="{$language}" cols="30" rows="10"></textarea>
                                    </div>
                                </div>
                            </div>
                        {/foreach}

                        <div class="acp-field row">
                            <label class="acp-label col-form-label" for="identifier">{lang('identifier_label', 'page')}</label>
                            <div class="acp-control">
                                <input class="form-control acp-input w-full" type="text" id="identifier" placeholder="mypage" />
                            </div>
                        </div>
                        <div class="acp-field row mb-3">
                            <label class="acp-label col-form-label" for="visibility">{lang('visibility_mode', 'page')}</label>
                            <div class="acp-control">
                                <select class="form-control acp-input w-full" name="visibility" id="visibility" onChange="if(this.value == 'group'){ $('#groups').fadeIn(300); } else { $('#groups').fadeOut(300); }">
                                    <option value="everyone" selected>{lang('visible_everyone', 'page')}</option>
                                    <option value="group">{lang('controlled_per_group', 'page')}</option>
                                </select>

                                <div id="groups" style="display:none;">
                                    {lang('group_visibility_text', 'page', [$url|cat:'admin/aclmanager/groups'])}
                                </div>
                            </div>
                        </div>

                        <button type="submit" class="btn btn-secondary">{lang('submit_page', 'page')}</button>

                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
<script src="{$url}application/js/tiny_mce/tinymce.min.js"></script>
<script type="text/javascript">
    var useDarkMode = window.matchMedia('(prefers-color-scheme: dark)').matches;

    tinymce.init({
        selector: "textarea",

        height: 400,

        skin: useDarkMode ? 'oxide-dark' : 'oxide',
        content_css: useDarkMode ? 'dark' : 'default',

        /* display statusbar */
        statusbar: false,

        plugins: 'preview searchreplace autolink autosave directionality visualblocks visualchars fullscreen image link media codesample table charmap pagebreak nonbreaking anchor insertdatetime advlist lists wordcount help code',
        toolbar: 'formatselect | bold italic strikethrough forecolor backcolor permanentpen formatpainter | link image media pageembed | alignleft aligncenter alignright alignjustify  | numlist bullist outdent indent | removeformat | addcomment | code',
        image_advtab: true
    });
</script>