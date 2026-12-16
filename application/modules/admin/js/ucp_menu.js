var UcpMenu = {

	identifier: "link",

	Links: {
		remove: "admin/ucpmenu/delete/",
		create: "admin/ucpmenu/create/",
		save: "admin/ucpmenu/save/",
		move: "admin/ucpmenu/move/"
	},

	scrollToForm: function()
	{
		var form = document.getElementById('add_link');
		if(form)
		{
			form.scrollIntoView({behavior: 'smooth', block: 'start'});
		}
	},

	remove: function(id, element)
	{
		var identifier = this.identifier,
			removeLink = this.Links.remove;

		Swal.fire({
			title: 'Do you really want to delete this link?',
			text: "You won't be able to revert this!",
			icon: 'warning',
			showCancelButton: true,
			confirmButtonColor: '#3085d6',
			cancelButtonColor: '#d33',
			confirmButtonText: 'Yes, delete it!'
		}).then((result) => {
		if (result.isConfirmed) {
			$("#" + identifier + "_count").html(parseInt($("#" + identifier + "_count").html()) - 1);

			$(element).parents("tr").slideUp(300, function()
			{
				$(this).remove();
			});

			$.get(Config.URL + removeLink + id, function(data)
			{
				console.log(data);
			});
		}
		})
	},

	add: function()
	{
		var div = document.getElementById('add_link');
		if ($("#add_link").css('display') == 'none')
		{
			div.style.display = 'block';
			UcpMenu.scrollToForm();
		}
		else
		{
			div.style.display = 'none';
		}
	},

	create: function (form) {
		var values = {csrf_token_name: Config.CSRF};

		$(form).find("input, select").each(function () {
			if ($(this).attr("type") != "submit") {
				values[$(this).attr("name")] = $(this).val();
			}
		});

		$.post(Config.URL + this.Links.create, values, function (data) {
			console.log(data);
			if (data == "yes") {
				console.log(data);
				Swal.fire({
					icon: "success",
					title: "New link has been saved!",
				});
				window.location = Config.URL + "admin/ucpmenu";
			} else {
				console.log(data);
				Swal.fire({
					icon: 'error',
					title: 'Oops...',
					text: data,
				})
			}
		});
	},

	save: function (form, id) {
		var values = {csrf_token_name: Config.CSRF};

		$(form).find("input, select, label").each(function () {
			if ($(this).attr("type") != "submit") {
				values[$(this).attr("name")] = $(this).val();
			}
		});

		$.post(Config.URL + this.Links.save + id, values, function (data) {
			if (data == "yes") {
				window.location = Config.URL + "admin/ucpmenu";
			} else {
				Swal.fire({
					icon: 'error',
					title: 'Oops...',
					text: data,
				})
			}
		});
	},

	move: function (direction, id, element) {
		var row = $(element).parents("tr");
		var targetRow = (direction == "up") ? row.prev("tr") : row.next("tr");

		if (targetRow.length) {
			$.get(Config.URL + this.Links.move + id + "/" + direction, function (data) {
				console.log(data);
			});

			row.hide(300, function () {
				if (direction == "down") {
					targetRow.after(row);
				} else {
					targetRow.before(row);
				}

				row.slideDown(300);
			});
		}
	},

	selectCustom: function () {
		var rows = $('<div class="" id="custom_pages"></div>');

		for (i in customPages) {
			rows.append("<input class='form-check-input' type='checkbox' id='page_" + i + "' value='" + i + "'> <label for='page_" + i + "' style='margin-top: 0.15em;'>" + customPages[i].name + "</label><br>");
		}

		Swal.fire({
			title: 'Select',
			html: rows,
			showCancelButton: true,
		}).then((result) => {
			if (result.isConfirmed) {
				$("#custom_pages").children("input[type='checkbox']").each(function () {
					if (this.checked) {
						$("#link").val("page/" + customPages[this.value].identifier);
					}
				});
			}
		})
	}
};
