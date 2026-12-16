<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>{lang('login_title', 'admin_theme')}</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preload" as="style" onload="this.rel='stylesheet'" href="https://fonts.googleapis.com/css2?family=Roboto%20Flex&amp;family=Inter&amp;family=Karla&amp;family=Fira%20Code&amp;display=swap">
    <link rel="icon" type="image/png" href="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/images/favicon.png">
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:site" content="@cssninjaStudio">
    <meta property="og:image:type" content="image/png">
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">
    <meta property="og:image" content="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/images/fusionico.png">
    <link rel="canonical" href="{$url}">
    <meta property="og:url" content="{$url}">
    <meta property="og:locale" content="en">
    <meta property="og:type" content="website">
    <meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1">
    <meta property="og:title" content="FusionCMS">

    <link rel="stylesheet" href="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/css/layouts/layout.css">
    <link rel="stylesheet" href="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/vendor/sweetalert2/css/sweetalert2-dark.css">
    <link rel="stylesheet" href="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/fonts/fontawesome/v7.0.0/css/all.css">
    <link rel="stylesheet" href="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/css/theme.css">
    {if $isRTL}<link rel="stylesheet" href="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/css/rtl.css">{/if}
    <link rel="stylesheet" href="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/css/custom.css">

    <!-- JS -->
    <script src="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/vendor/jquery/jquery.min.js"></script>
    <script src="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/js/login.js" type="text/javascript"></script>
    <script src="{if $cdn_link != false}{$cdn_link}{else}{$url}{/if}application/themes/admin/assets/vendor/sweetalert2/js/sweetalert2.js"></script>

    <script type="text/javascript">
    function getCookie(c_name) {
        var i, x, y, ARRcookies = document.cookie.split(";");

        for(i = 0; i < ARRcookies.length;i++) {
            x = ARRcookies[i].substr(0,ARRcookies[i].indexOf("="));
            y = ARRcookies[i].substr(ARRcookies[i].indexOf("=")+1);
            x = x.replace(/^\s+|\s+$/g,"");

            if(x == c_name) {
                return unescape(y);
            }
        }
    }

    var Config = {
        URL: "{$url}",
        CSRF: getCookie('csrf_cookie_name'),
    };

    </script>
    <script type="text/javascript">let theme=localStorage.getItem("mode")||" dark";document.documentElement.classList.add(theme);</script>

</head>
<body class="acp-login" {if $isRTL}dir="rtl"{/if}>
    <div class="acp-login-wrap">
        <div class="acp-login-panel">
            <div class="acp-login-inner">
                <div class="acp-login-top">
                    <a href="../">
                        <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" aria-hidden="true" role="img" class="icon h-5 w-5" style="" width="1em" height="1em" viewBox="0 0 24 24" data-v-cd102a71>
                            <path fill="currentColor" d="m1.027 11.993l4.235 4.25L6.68 14.83l-1.821-1.828L22.974 13v-2l-18.12.002L6.69 9.174L5.277 7.757l-4.25 4.236Z"/>
                        </svg>
                        <span>{lang('back_to_home', 'admin_theme')}</span>
                    </a>
                    <label for="mode" class="nui-focus relative block h-9 w-9 shrink-0 overflow-hidden rounded-full transition-all duration-300 focus-visible:outline-2 dark:ring-offset-muted-900">
                        <input type="checkbox" id="mode" class="absolute start-0 top-0 z-[2] h-full w-full cursor-pointer opacity-0">
                        <span class="bg-white dark:bg-muted-800 border border-muted-300 dark:border-muted-700 relative block h-9 w-9 rounded-full">
                            <svg id="sun" viewbox="0 0 24 24" class="pointer-events-none absolute start-1/2 top-1/2 block h-5 w-5 text-yellow-400 transition-all duration-300 translate-x-[-50%] opacity-0 rtl:translate-x-[50%] translate-y-[-150%]">
                                <g fill="currentColor" stroke="currentColor" class="stroke-2">
                                    <circle cx="12" cy="12" r="5"></circle>
                                    <path d="M12 1v2m0 18v2M4.22 4.22l1.42 1.42m12.72 12.72 1.42 1.42M1 12h2m18 0h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42"></path>
                                </g>
                            </svg>
                            <svg id="moon" viewbox="0 0 24 24" class="pointer-events-none absolute start-1/2 top-1/2 block h-5 w-5 text-yellow-400 transition-all duration-300 translate-x-[-45%] opacity-100 rtl:translate-x-[45%] -translate-y-1/2">
                                <path fill="currentColor" stroke="currentColor" d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" class="stroke-2"></path>
                            </svg>
                        </span>
                    </label>
                    <script type="text/javascript">var Theme={
                        moon:$("#moon"),sun:$("#sun"),Light:function(){
                       document.documentElement.classList.remove("dark"),document.documentElement.classList.add("light"),window.localStorage.setItem("mode","light"),Theme.moon.removeClass("-translate-y-1/2").addClass("translate-y-[-150%]").removeClass("opacity-100").addClass("opacity-0"),Theme.sun.removeClass("translate-y-[-150%]").addClass("-translate-y-1/2").removeClass("opacity-0"),theme="light"},Dark:function(){
                       document.documentElement.classList.remove("light"),document.documentElement.classList.add("dark"),window.localStorage.setItem("mode","dark"),Theme.moon.addClass("-translate-y-1/2").removeClass("translate-y-[-150%]").addClass("opacity-100").removeClass("opacity-0"),Theme.sun.addClass("translate-y-[-150%]").removeClass("-translate-y-1/2").addClass("opacity-0"),theme="dark"}};"dark"==theme?Theme.Dark():Theme.Light();
                    </script>
                </div>

                <h2 class="acp-login-title">
                    {lang('welcome_back', 'admin_theme', [$username])}
                </h2>
                <p class="acp-login-sub">{lang('admin_panel', 'admin_theme')}</p>

                <form onSubmit="Login.send(this); return false;">
                    <div class="form-group relative">
                        <label for="security_code" class="form-label">
                            {lang('security_code', 'admin_theme')}
                        </label>
                        <div class="group/nui-input relative">
                            <input id="security_code" name="security_code" type="password" autocomplete="off" autofocus required class="form-control" placeholder="{lang('security_code', 'admin_theme')}" value>
                        </div>
                    </div>

                    <div class="flex items-center justify-between" style="margin: 4px 0 22px;">
                        <a href="../">{lang('not_username', 'admin_theme', [$username])}</a>
                    </div>

                    <button type="submit" class="is-button btn-primary w-full !h-11">
                        {lang('sign_in', 'admin_theme')}
                    </button>
                </form>
            </div>
        </div>

        <div class="acp-login-art">
            <div class="acp-login-art-inner">
                <img class="acp-login-logo" src="{$url}application/themes/admin/assets/images/fusion.svg" alt="FusionCMS">
                <p>{lang('admin_panel', 'admin_theme')}</p>
                <div class="acp-login-features">
                    <div class="acp-login-feature">
                        <i class="fa-duotone fa-gauge-high"></i>
                        <span>{lang('dashboard', 'admin_theme')}</span>
                    </div>
                    <div class="acp-login-feature">
                        <i class="fa-duotone fa-shield-halved"></i>
                        <span>{lang('security_code', 'admin_theme')}</span>
                    </div>
                    <div class="acp-login-feature">
                        <i class="fa-duotone fa-circle-nodes"></i>
                        <span>{lang('modules', 'admin_theme')}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <script type="text/javascript">const modeBtn=document.getElementById("mode");modeBtn.onchange=e=>{
    "dark"==theme?Theme.Light():Theme.Dark()};</script>
</body>
</html>
