(function($){
	'use strict';
	$(window).on('load', function () {
		if ($(".preloader").length > 0)
		{
			$(".preloader").fadeOut("slow");
		}
	});
})(jQuery);

(function($) {
	'use strict';

	var $document,
		idleTime;

	$document = $(document);

	$(function() {
		$.idleTimer( 900000 );

		$document.on( 'idle.idleTimer', function() {
			$.post(Config.URL + 'admin/destroySession', {csrf_token_name: Config.CSRF}, function(data)
			{});
			window.location.replace(Config.URL + 'admin');
		});
	});

}).apply(this, [jQuery]);

var Custom = {
	destroySession: function()
	{
		$.ajax({
			url: Config.URL + 'admin/destroySession',
			type: 'POST',
			data: {csrf_token_name: Config.CSRF}
		}).always(function() {
			window.location.replace(Config.URL + 'admin');
		});
	},
}

var Login = {
	send: function(form)
	{
		var values = {csrf_token_name: Config.CSRF, send:"1"};

		$(form).find("input[type='password']").each(function()
		{
			values[$(this).attr("id")] = $(this).val();
		});
		console.log(values);
		$.post(Config.URL + "admin", values, function(data)
		{
			console.log(data);
			switch(data)
			{
				case "key":
					$("#security_code").addClass("border border-danger");
				break;

				case "permission":
					$("#security_code").attr("disabled", "disabled").removeClass("border border-danger");

					alert("You do not have permission to access the admin panel (assign permission: [view, admin])");
				break;

				case "welcome":
					$("#security_code").attr("disabled", "disabled").removeClass("border border-danger");
					console.log(data);
					
					window.location.reload(true);
				break;

				default:
					console.log(data);
				break;
			}
		}).fail(function(e) {
			console.log(e);
		  });
	}
}

/**
 * @package    FusionCMS
 * @subpackage AdminCustomJS
 * @since      1.0.0
 * @version    1.0.0
 * @author     Ehsan Zare <darksider.legend@gmail.com>
 * @link       https://code-path.com
 * @copyright  (c) 2023 Code-path web developing team
 */
const AdminCustomJS = (() => {
    // THIS object
    const self = {};

    // Define AdminCustomJS selector
    self.selector = {
        // Sidebar
        sidebar: '[__sidebar__]',
        sidebarToggler: '[__sidebartoggler__]',
        sidebarTogglerMobile: '[__sidebartogglermobile__]',

        // Mainbar
        mainbar: '[__mainbar__]'
    };

    // Define AdminCustomJS attributes
    self.attributes = {};

    // Define AdminCustomJS classes
    self.classes = {};

    /**
     * Initialize actions
     * @return void
     */
    self.init = () => {
        self.sidebar();

        const _toggleSidebar = (() => {
			$(document.body).on('click', self.selector.sidebarToggler, function()
            {
                self.toggleSidebar();
            });

            $(document.body).on('click', self.selector.sidebarTogglerMobile, function()
            {
                self.toggleSidebar();
            });
        })();
    };

    /**
     * Sidebar
     * @return void
     */
    self.sidebar = () => {
        const handleSidebar = () => {
            // Get elements
            let $sidebarToggler = $(self.selector.sidebarToggler);

            // No need to go any further
            if(!$sidebarToggler.length)
                return;

            // is closed?
            let isClosed = $sidebarToggler.hasClass('closed');

            // Get window width
            let width = document.body.clientWidth;

            if(isClosed)
                return;

            if(width > 1025)
                return;

            $sidebarToggler.trigger('click');
        };

        addEventListener('load', (event) => {handleSidebar();});
        addEventListener('resize', (event) => {handleSidebar();});
    };

    /**
     * Toggle sidebar
     * @return void
     */
    self.toggleSidebar = () => {
        // Get elements
        let $mainbar                  = $(self.selector.mainbar),
            $sidebar                  = $(self.selector.sidebar),
            $sidebarToggler           = $(self.selector.sidebarToggler),
            $sidebarToggler_div       = $sidebarToggler.find('div'),
            $sidebarToggler_div_span1 = $sidebarToggler_div.find('span:nth-child(1)'),
            $sidebarToggler_div_span2 = $sidebarToggler_div.find('span:nth-child(2)'),
            $sidebarToggler_div_span3 = $sidebarToggler_div.find('span:nth-child(3)');

        // No need to go any further
        if(!$mainbar.length || !$sidebar.length || !$sidebarToggler.length || !$sidebarToggler_div.length || !$sidebarToggler_div_span1.length || !$sidebarToggler_div_span2.length || !$sidebarToggler_div_span3.length)
            return;

        // Toggle button class
        $sidebarToggler.toggleClass('closed');

        // Toggle button DIV class
        $sidebarToggler_div.toggleClass('scale-90');

        // is closed?
        let isClosed = $sidebarToggler.hasClass('closed');

        // Toggle button SPAN classes
        if(isClosed)
        {
            $sidebarToggler_div_span1.addClass('top-0.5').removeClass('-rotate-45 rtl:rotate-45 max-w-[75%] top-1');
            $sidebarToggler_div_span2.removeClass('opacity-0 translate-x-4');
            $sidebarToggler_div_span3.addClass('bottom-0').removeClass('rotate-45 rtl:-rotate-45 max-w-[75%] bottom-1');
        }
        else
        {
            $sidebarToggler_div_span1.removeClass('top-0.5').addClass('-rotate-45 rtl:rotate-45 max-w-[75%] top-1');
            $sidebarToggler_div_span2.addClass('opacity-0 translate-x-4');
            $sidebarToggler_div_span3.removeClass('bottom-0').addClass('rotate-45 rtl:-rotate-45 max-w-[75%] bottom-1');
        }

        // Toggle sidebar classes
        $sidebar.toggleClass('rtl:translate-x-[calc(100%_+_80px)] translate-x-[calc(-100%_-_80px)]');

        // Toggle mainbar classes
        if(isClosed)
        {
            $mainbar.addClass('xl:max-w-100% xl:ms-[0px]').removeClass('xl:max-w-[calc(100%_-_280px)] xl:ms-[280px]');
        }
        else
        {
            $mainbar.addClass('xl:max-w-[calc(100%_-_280px)] xl:ms-[280px]').removeClass('xl:max-w-100% xl:ms-[0px]');
            
        }
    };

    return self;
})();

// Call AdminCustomJS when content is loaded
(document.readyState !== 'loading') ? AdminCustomJS.init() : document.addEventListener('DOMContentLoaded', function() { AdminCustomJS.init(); });


/* ACP helpers: numeric spinners + responsive table wrappers */
(function($) {
    'use strict';

    function initSpinners(scope) {
        if (!$.fn.spinner) return;
        $(scope || document).find('[data-plugin-spinner]').each(function() {
            var $el = $(this);
            if ($el.data('spinner')) return;
            var opts = $el.data('pluginOptions') || {};
            $el.spinner(opts);
        });
    }

    function wrapTables(scope) {
        $(scope || document).find('.acp-content table.table').each(function() {
            var $table = $(this);
            if ($table.closest('.table-responsive, .dataTables_wrapper, .acp-table-scroll').length) return;
            $table.wrap('<div class="acp-table-scroll"></div>');
        });
    }

    window.AcpInitSpinners = initSpinners;
    window.AcpWrapTables = wrapTables;

    $(function() {
        initSpinners(document);
        wrapTables(document);
    });
})(jQuery);

/* ACP navigation: active sidebar item, scroll to active, scroll to revealed forms */
(function($) {
    'use strict';

    function setActiveSidebar() {
        var path = window.location.pathname.replace(/\/+$/, '');
        if (path.indexOf('/index.php') !== -1) {
            path = path.replace('/index.php', '');
        }

        var best = null, bestLen = -1;
        $('#sidebar-menu a[href]').each(function() {
            var href = $(this).attr('href');
            if (!href || href === '#' || href.indexOf('javascript:') === 0) return;
            var p;
            try {
                p = new URL(href, window.location.origin).pathname.replace(/\/+$/, '');
            } catch (e) {
                return;
            }
            if (!p) return;
            var match = (p === path) || (path.indexOf(p + '/') === 0);
            if (match && p.length > bestLen) {
                best = this;
                bestLen = p.length;
            }
        });

        if (!best) return;

        var $best = $(best);
        $best.addClass('router-link-active !border-primary-500 !text-primary-500 dark:!text-primary-500');

        var $ul = $best.closest('ul[nr]');
        if ($ul.length && !$ul.is(':visible')) {
            $ul.show();
            var nr = $ul.attr('nr');
            var $btn = $('button[nr="' + nr + '"]');
            $btn.addClass('open');
            $btn.find('svg').removeClass('rotate-180');
            $btn.find('i, span').first().addClass('text-primary-500');
        }

        setTimeout(function() {
            var sc = document.querySelector('.acp-sidebar .slimscroll');
            if (!sc) return;
            var r = best.getBoundingClientRect();
            var cr = sc.getBoundingClientRect();
            if (r.top < cr.top + 40 || r.bottom > cr.bottom - 40) {
                sc.scrollTo({ top: sc.scrollTop + (r.top - cr.top) - (cr.height / 2) + (r.height / 2), behavior: 'smooth' });
            }
        }, 250);
    }

    function isRevealPanel(el) {
        if (!el || el.nodeType !== 1) return false;
        var id = el.id || '';
        if (/^(add_|add-|pvec-|pvpc-|create)/i.test(id)) return true;
        return !!(el.matches && el.matches('#add_realm, #add_item, #add_link, #add_polls, #add_sidebox'));
    }

    var hiddenState = new WeakMap();

    function checkReveal(el) {
        if (!isRevealPanel(el)) return;
        var visible = window.getComputedStyle(el).display !== 'none';
        var was = hiddenState.get(el);
        if (was === false && visible) {
            setTimeout(function() {
                el.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }, 60);
        }
        hiddenState.set(el, visible);
    }

    function observeReveals() {
        $('[id]').each(function() { checkReveal(this); });
        if (!window.MutationObserver) return;
        var observer = new MutationObserver(function(mutations) {
            mutations.forEach(function(m) {
                if (m.type === 'attributes') {
                    checkReveal(m.target);
                } else if (m.addedNodes) {
                    m.addedNodes.forEach(function(node) {
                        if (node.nodeType === 1) {
                            checkReveal(node);
                            $(node).find('[id]').each(function() { checkReveal(this); });
                        }
                    });
                }
            });
        });
        observer.observe(document.body, { attributes: true, attributeFilter: ['style', 'class'], childList: true, subtree: true });
    }

    $(function() {
        setActiveSidebar();
        observeReveals();
    });
})(jQuery);
