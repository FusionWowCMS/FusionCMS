var Auth = {
	timeout: null,
	useCaptcha: false,
	useRecaptcha: false,
	useRecaptcha3: false,
	useFusionCaptcha: false,

	login: function(submit = false) {
		var postData = {
			"username": $(".username-input").val(),
			"password": $(".password-input").val(),
			"remember": $(".remember-check").is(":checked"),
			"captcha": $(".captcha-input").val(),
			"submit": submit,
		};

		var fields = [
			"username", "password"
		];

		if(Auth.useCaptcha) {
			fields.push("captcha");
		}

		if(Auth.useRecaptcha) {
			postData["recaptcha"] = grecaptcha.getResponse();
		}

		if(Auth.useRecaptcha3) {
			postData["recaptcha"] = $(".g-recaptcha-response").val();
		}

		if(Auth.useFusionCaptcha) {
			postData["cap-token"] = $('input[name="cap-token"]').val();
		}

		clearTimeout (Auth.timeout);
		Auth.timeout = setTimeout (function()
		{
			$.post(Config.URL + "auth/checkLogin", postData, function(data) {
				try {
					data = JSON.parse(data);

					if(data["redirect"] === true) {
						window.location.href = Config.URL + "ucp";
						return;
					}

					if(data["showCaptcha"] === true) {
						$(".captcha-field").removeClass("d-none");
					}

					if (Auth.useFusionCaptcha && data.captcha_error === true) {
						Auth.resetFusionCaptcha();
					}

					if(Auth.useRecaptcha3)
						setCaptchaToken();

					for(var i = 0; i<fields.length;i++)
                    {
						if(data["messages"]["error"] != "")
                        {
							$(".username-input, .password-input, .captcha-input").parents(".input-group").addClass("border border-danger");
							$(".username-input, .password-input, .captcha-input").addClass("is-invalid");
							$(".error-feedback").addClass("invalid-feedback d-block").removeClass("d-none").html(data["messages"]["error"]);
						}
					}
				} catch(e) {
					console.error(e);
					console.log(data);
				}				
			});

		}, 500);
	},

	showPassword: function(ele) {
		if($(ele).data("show") == true) {
			$(ele).html('<i class="fa-duotone fa-eye-slash"></i>');
			$(ele).data("show", false);

			$("input#"+ $(ele).data("input-id")).attr("type", "password");
		} else if($(ele).data("show") == false) {
			$(ele).html('<i class="fa-duotone fa-eye"></i>');
			$(ele).data("show", true);
			
			$("input#"+ $(ele).data("input-id")).attr("type", "text");
		}
		
	},

	refreshCaptcha: function(ele) {
		$(".captcha-input").val('');
		$(".captcha-input").focus();
		var captchaID = $(ele).data("captcha-id");
		var imgField = $("img#"+ captchaID);
		imgField.attr("src", imgField.attr("src") +"&d="+ new Date().getTime());
	},

	resetFusionCaptcha: function () {
		$('input[name="cap-token"]').val('');

		// The popup login box and a themed sidebar login form can both be on
		// the same page. Only reset the widget that belongs to this form,
		// otherwise the sidebar widget would be reset instead of ours.
		const scope = document.getElementById('temp-login-form')
			|| document.querySelector('.login-form')
			|| document;

		const widget = scope.querySelector('cap-widget');
		if (widget && typeof widget.reset === 'function') {
			widget.reset();
			widget.removeAttribute('disabled');
		} else {
			console.warn('Fusion captcha widget not found. Please ensure it is in the DOM.');
		}
	}
};