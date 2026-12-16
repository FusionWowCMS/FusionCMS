var Fusion_Cache = {

	load: function()
	{
		var up = true;
		var interval = setInterval(function()
		{
			var $dots = $("#loading_dots");
			if(!$dots.length)
			{
				clearInterval(interval);
				return;
			}
			if(up)
			{
				if($dots.html() == "...")
				{
					$dots.html("..");
					up = false;
				}
				else
				{
					$dots.append(".");
				}
			}
			else
			{
				if($dots.html() == ".")
				{
					$dots.html("");
					up = true;
				}
				else if($dots.html() == "..")
				{
					$dots.html(".");
				}
			}
		}, 150);

		$.get(Config.URL + "admin/cachemanager/get", function(data)
		{
			clearInterval(interval);
			$("#cache_data").html(data).hide().fadeIn(200);
			$('[data-bs-toggle="tooltip"]').tooltip();
		});
	},

	clear: function(type)
	{
		$.get(Config.URL + "admin/cachemanager/delete/" + type, function(data)
		{
			if(data != "success")
			{
				return;
			}

			var targets = (type == "all") ? ["item", "website", "theme"] : [type];

			$.each(targets, function(i, target)
			{
				var $cell = $("#row_" + target);
				if($cell.length)
				{
					$cell.html("0 files (0 B)");
				}
			});

			Fusion_Cache.calculateTotal();

			if(typeof Swal !== "undefined")
			{
				Swal.fire({
					icon: "success",
					title: "Cache cleared!",
					timer: 1200,
					showConfirmButton: false
				});
			}
		});
	},

	calculateTotal: function()
	{
		var totalFiles = 0;
		var totalBytes = 0;

		$.each(["item", "website", "theme"], function(i, type)
		{
			var $cell = $("#row_" + type);
			if(!$cell.length)
			{
				return;
			}
			var html = $cell.text().replace(")", "").split(" files (");
			var files = parseInt(html[0]) || 0;
			var size = Fusion_Cache.toBytes(html[1] || "0 B") || 0;
			totalFiles += files;
			totalBytes += size;
		});

		$("#row_total").html("<b>" + totalFiles + " files (" + Fusion_Cache.formatSize(parseInt(totalBytes)) + ")</b>");
	},

	toBytes: function(string)
	{
		string = (string || "0 B").trim();
		if(/ B$/.test(string))
		{
			return parseInt(string.replace(" B", ""));
		}
		else if(/ KB$/.test(string))
		{
			return parseInt(string.replace(" KB", "")) * 1024;
		}
		else if(/ MB$/.test(string))
		{
			return parseInt(string.replace(" MB", "")) * 1024 * 1024;
		}
		else if(/ GB$/.test(string))
		{
			return parseInt(string.replace(" GB", "")) * 1024 * 1024 * 1024;
		}
		return 0;
	},

	formatSize: function(size)
	{
		if(size < 1024)
		{
			return size + " B";
		}
		else if(size < 1024 * 1024)
		{
			return Math.round(size / 1024) + " KB";
		}
		else if(size < 1024 * 1024 * 1024)
		{
			return Math.round(size / (1024 * 1024)) + " MB";
		}
		else
		{
			return Math.round(size / (1024 * 1024 * 1024)) + " GB";
		}
	}
}
