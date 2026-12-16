<div class="box big">
    <div class="acp-panel-head">{lang('edit_change', 'changelog')}</div>
    <div class="acp-panel-body">
        <form onSubmit="Changelog.save(this, {$changelog.change_id}); return false" id="submit_form">
            <div class="acp-field row mb-3">
                <label class="acp-label col-form-label" for="text">Message</label>
                <div class="acp-control">
                    <textarea class="form-control acp-input w-full" id="text" name="text" rows="4">{$changelog.changelog}</textarea>
                </div>
            </div>
            <input class="btn btn-secondary" type="submit" value="Save change"/>
        </form>
    </div>
</div>