<div class="alert alert-info alert-dismissible fade show" role="alert">
	{lang('email_template_notice', 'admin')}
</div>

<form onSubmit="Template.save({$template.id}); return false">
	<div class="acp-panel pb-3">
		<div class="acp-panel-head">{lang('template', 'admin')}</div>
			<div class="acp-panel-body">
				<textarea rows="10" class="form-control acp-input" id="code" name="code" data-plugin-codemirror>{$content}</textarea>
			</div>
		</div>
	</div>
<input class="btn btn-secondary" type="submit" value="{lang('save', 'admin')}">
</form>

<div class="acp-panel mt-3">
	<div class="acp-panel-head">{lang('preview', 'admin')}</div>
	<div class="acp-panel-body">
		<iframe id="preview" style='height: 100%; width: 100%;' frameborder="0" scrolling="auto"></iframe>
	</div>
</div>

<script type="text/javascript">
  var delay;
  var editor = CodeMirror.fromTextArea(document.getElementById("code"), {
    mode           : "htmlmixed",
    theme          : "ayu-mirage",
    tabSize        : 2,
    indentUnit     : 2,
    indentWithTabs : false,
    lineNumbers    : true,
  });
  editor.on("change", function() {
	clearTimeout(delay);
    delay = setTimeout(updatePreview, 300);
  });
  
  function updatePreview() {
    var previewFrame = document.getElementById('preview');
    var preview =  previewFrame.contentDocument ||  previewFrame.contentWindow.document;
    preview.open();
    preview.write(editor.getValue());
    preview.close();
  }
  setTimeout(updatePreview, 300);
</script>

<script>
    // Selecting the iframe element
    var iframe = document.getElementById("preview");
    
    // Adjusting the iframe height onload event
    iframe.onload = function(){
        iframe.style.height = iframe.contentWindow.document.body.scrollHeight + 'px';
    }
</script>
