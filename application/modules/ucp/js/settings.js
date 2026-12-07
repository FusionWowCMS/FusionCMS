/**
 * CSRF token for AJAX requests.
 *
 * The cookie is regenerated after every POST (csrf_regenerate = true), so
 * Config.CSRF is only valid for the first request of a page. Reading the
 * cookie at submit time keeps the token fresh without a page reload.
 */
function settingsCsrfToken() {
	if (typeof getCookie === "function") {
		var token = getCookie("csrf_cookie_name");

		if (token) {
			return token;
		}
	}

	return (window.Config && Config.CSRF) ? Config.CSRF : "";
}

var Settings = {

	wrongPassword: null,
	canSubmit: true,

	submit: function() {
		// Client-side check new password and confirmation must match
		if ($("#new_password").val() !== $("#new_password_confirm").val())
		{
			if (Settings.canSubmit) {
				Swal.fire({
					text: lang("pw_doesnt_match", "ucp"),
					icon: 'error'
				});
				Settings.canSubmit = false;
			}
			return;
		}

		if (Settings.wrongPassword != null && Settings.wrongPassword == $("#old_password").val())
		{
			return false;
		}

		// Show that we're loading something
		Settings.canSubmit = true;
		$("#settings_ajax").html('<div class="spinner-border text-primary" role="status"><span class="visually-hidden">Loading...</span></div>');

		// Gather the values
		var values = {
			old_password: $("#old_password").val(),
			new_password: $("#new_password").val(),
			csrf_token_name: settingsCsrfToken()
		};

		// Submit the request
		$.post(Config.URL + "ucp/settings/submit", values, function(data) {
			// Clear spinner
			$("#settings_ajax").html('');

			if (data && data.status === 'success') {
				Swal.fire({
					html: data.message || lang("changes_saved", "ucp"),
					icon: 'success',
					willClose: () => {
						window.location = Config.URL + "login";
					}
				});
			} else if (data && data.status === 'error') {
				// Handle error based on its code
				if (data.message === lang("invalid_pw", "ucp")) {
					// Store the wrong value to avoid repeated attempts
					Settings.wrongPassword = $("#old_password").val();
				}

				Swal.fire({
					html: data.message || lang("invalid_pw", "ucp"),
					icon: 'error'
				});
			} else {
				// Fallback for unexpected responses
				Swal.fire({
					html: (data && data.message) ? data.message : String(data),
					icon: 'error'
				});
			}
		}, 'json').fail(function(jqXHR, textStatus, errorThrown) {
			// Handle network/server errors
			$("#settings_ajax").html('');
			Swal.fire({
				html: 'Request failed: ' + textStatus,
				icon: 'error'
			});
		});
	},

	submitInfo: function()
	{
		var value = $("#nickname_field").val() || '',
			loc = $("#location_field").val() || '',
			language = $("#language_field").length ? $("#language_field").val() : 0;

		if(value.length < 4 || value.length > 14)
		{
			Swal.fire({
				text: lang("nickname_error", "ucp"),
				icon: 'error'
			});
		}
		else if(loc.length > 32)
		{
			Swal.fire({
				text: lang("location_error", "ucp"),
				icon: 'error'
			});
		}
		else
		{
			// Show that we're loading something
			$("#settings_info_ajax").html('<div class="spinner-border text-primary" role="status"><span class="visually-hidden">Loading...</span></div>');

			// Submit the request
			$.post(Config.URL + "ucp/settings/submitInfo",
			{
				nickname: value,
				location: loc,
				language: language,
				csrf_token_name: settingsCsrfToken()
			},
			function(data)
			{
				$("#settings_info_ajax").html("");

				// The controller answers with a plain status code: 1 saved,
				// 2 nickname taken, 3 invalid language, anything else is a
				// human readable error message.
				var result = String(data).trim();

				if(result === "1")
				{
					Swal.fire({
						text: lang("changes_saved", "ucp"),
						icon: 'success',
						willClose: () => {
							window.location.reload(true);
						}
					});
				}
				else if(result === "2")
				{
					Swal.fire({
						text: lang("nickname_taken", "ucp"),
						icon: 'error'
					});
				}
				else if(result === "3")
				{
					Swal.fire({
						text: lang("invalid_language", "ucp"),
						icon: 'error'
					});
				}
				else
				{
					Swal.fire({
						text: result,
						icon: 'error'
					});
				}
			}, 'text').fail(function(jqXHR, textStatus) {
				$("#settings_info_ajax").html('');
				Swal.fire({
					html: 'Request failed: ' + textStatus,
					icon: 'error'
				});
			});
		}
	}
}
