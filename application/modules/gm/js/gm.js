/**
 * GM panel - dashboard scripts
 *
 * Every action of the panel goes through Gm.post(), so the CSRF token, the
 * error handling and the notifications are in one place. The lists that the
 * dialogs need (realms, ban durations, ban reasons, canned replies) are
 * rendered as hidden selects by the views instead of being printed into the
 * JavaScript, that keeps them translated and escaped by the template engine.
 */
var Gm = {

    ROUTE: 'gm/',
    LANG: 'gm',

    /* -----------------------------------------------------------------
     |  Setup
     * ----------------------------------------------------------------- */

    /**
     * Start the clock and open the ticket the URL points at
     */
    boot: function () {
        Gm.clock();

        var hash = window.location.hash || '';

        if (hash.indexOf('#ticket-') === 0) {
            var node = $(hash);

            node.addClass('open');

            if (node.length && node.offset()) {
                $('html, body').animate({ scrollTop: node.offset().top - 90 }, 300);
            }
        }
    },

    /**
     * Small live clock in the header
     */
    clock: function () {
        var node = $('#gm-clock');

        if (!node.length) {
            return;
        }

        var label = node.data('label') || '';

        var render = function () {
            var now = new Date();
            var pad = function (value) {
                return value < 10 ? '0' + value : '' + value;
            };

            node.text(label + ' ' + pad(now.getHours()) + ':' + pad(now.getMinutes()) + ':' + pad(now.getSeconds()));
        };

        render();
        window.setInterval(render, 1000);
    },

    /* -----------------------------------------------------------------
     |  Helpers
     * ----------------------------------------------------------------- */

    /**
     * Current CSRF token. The cookie rotates after every request, so it is
     * read again each time instead of reusing the token of the page load.
     */
    csrf: function () {
        if (typeof getCookie === 'function') {
            var token = getCookie('csrf_cookie_name');

            if (token) {
                return token;
            }
        }

        return Config.CSRF;
    },

    /**
     * POST helper, the controllers always answer with
     * {"success": bool, "message": string}
     */
    post: function (route, data, callback) {
        data = data || {};
        data.csrf_token_name = Gm.csrf();

        $.post(Config.URL + Gm.ROUTE + route, data, function (response) {
            if (typeof response === 'string') {
                try {
                    response = JSON.parse(response);
                } catch (e) {
                    response = { success: false, message: response };
                }
            }

            callback(response || {});
        }, 'json').fail(function (xhr) {
            var message = '';

            if (xhr && xhr.responseJSON && xhr.responseJSON.message) {
                message = xhr.responseJSON.message;
            }

            Gm._error(message);
        });
    },

    /**
     * Read a hidden select into a list of {value, label}
     */
    list: function (selector) {
        var list = [];

        $(selector + ' option').each(function () {
            list.push({
                value: $(this).attr('value'),
                label: $.trim($(this).text())
            });
        });

        return list;
    },

    /**
     * Filter the rows of a table while the user types
     */
    filterRows: function (input, tableSelector, emptySelector) {
        var needle = $.trim($(input).val()).toLowerCase();
        var visible = 0;

        $(tableSelector + ' tbody tr').each(function () {
            var row = $(this);
            var match = needle === '' || row.text().toLowerCase().indexOf(needle) !== -1;

            row.toggle(match);

            if (match) {
                visible++;
            }
        });

        if (emptySelector) {
            $(emptySelector).prop('hidden', !(visible === 0 && needle !== ''));
        }
    },

    _confirm: function (options, callback) {
        Swal.fire($.extend({
            icon: 'warning',
            showCancelButton: true,
            confirmButtonText: lang('js_yes', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG)
        }, options)).then(function (result) {
            if (result.isConfirmed) {
                callback();
            }
        });
    },

    _success: function (message, callback) {
        Swal.fire({
            icon: 'success',
            title: message || lang('js_saved', Gm.LANG),
            timer: 1500,
            showConfirmButton: false
        }).then(function () {
            if (typeof callback === 'function') {
                callback();
            }
        });
    },

    _error: function (message) {
        Swal.fire({
            icon: 'error',
            title: lang('js_error', Gm.LANG),
            text: message || lang('js_request_failed', Gm.LANG)
        });
    },

    /**
     * Escape text before it is put into the markup of a dialog
     */
    _escape: function (text) {
        return $('<div />').text(text === null || text === undefined ? '' : text).html();
    },

    /**
     * Build the <select> markup of a list
     */
    _select: function (id, list, selected) {
        var html = '';

        $.each(list, function (index, entry) {
            html += '<option value="' + Gm._escape(entry.value) + '"' +
                (String(entry.value) === String(selected) ? ' selected' : '') + '>' +
                Gm._escape(entry.label) + '</option>';
        });

        return '<select id="' + id + '" class="gm-input">' + html + '</select>';
    },

    /**
     * Turn one of the lists into a row of clickable chips
     */
    _chips: function (container, list, target) {
        $.each(list, function (index, entry) {
            $('<button type="button" class="gm-swal-chip" />')
                .text(entry.label)
                .on('click', function () {
                    $(target).val(entry.label);
                })
                .appendTo(container);
        });
    },

    /* -----------------------------------------------------------------
     |  Dashboard
     * ----------------------------------------------------------------- */

    /* -----------------------------------------------------------------
     |  Tickets
     * ----------------------------------------------------------------- */

    toggleTicket: function (element) {
        $(element).parents('.gm-ticket').toggleClass('open');
    },

    ticketAnswer: function (realm, ticket) {
        var replies = Gm.list('#gm-canned-replies');

        Swal.fire({
            title: lang('js_answer_title', Gm.LANG),
            width: 620,
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><textarea id="gm-answer-text" class="gm-input gm-textarea" maxlength="7990"></textarea>' +
                '<span class="gm-help">' + lang('js_answer_hint', Gm.LANG) + '</span></div>' +
                (replies.length ? '<div class="gm-field"><span class="gm-label">' + lang('js_canned', Gm.LANG) + '</span>' +
                    '<div class="gm-swal-chips" id="gm-answer-chips"></div></div>' : '') +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_send', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            didOpen: function () {
                Gm._chips($('#gm-answer-chips'), replies, '#gm-answer-text');
            },
            preConfirm: function () {
                var message = $.trim($('#gm-answer-text').val());

                if (message === '') {
                    Swal.showValidationMessage(lang('js_answer_hint', Gm.LANG));
                    return false;
                }

                return message;
            }
        }).then(function (result) {
            if (!result.isConfirmed) {
                return;
            }

            Gm.post('answer/' + realm + '/' + ticket, { message: result.value }, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    window.location.hash = 'ticket-' + realm + '-' + ticket;
                    window.location.reload();
                });
            });
        });
    },

    ticketClose: function (realm, ticket, element) {
        Gm._confirm({
            title: lang('js_confirm_close_title', Gm.LANG),
            text: lang('js_confirm_close_text', Gm.LANG),
            icon: 'question',
            confirmButtonText: lang('js_close', Gm.LANG)
        }, function () {
            Gm.post('close/' + realm + '/' + ticket, {}, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    $(element).parents('.gm-ticket').slideUp(200, function () {
                        $(this).remove();
                    });
                });
            });
        });
    },

    ticketUnstuck: function (realm, ticket) {
        Gm._confirm({
            title: lang('js_unstuck_title', Gm.LANG),
            text: lang('js_unstuck_text', Gm.LANG),
            icon: 'question'
        }, function () {
            Gm.post('unstuck/' + realm + '/' + ticket, {}, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message);
            });
        });
    },

    ticketSendItem: function (realm, ticket) {
        Gm.itemDialog(lang('js_item_title', Gm.LANG), realm, function (item, count) {
            Gm.post('sendItem/' + realm + '/' + ticket, { item: item, count: count }, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message);
            });
        });
    },

    /**
     * Shared item dialog: an item id, an amount and a live preview
     */
    itemDialog: function (title, realm, onSubmit) {
        Swal.fire({
            title: title,
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_item_id', Gm.LANG) + '</label>' +
                '<input type="number" min="1" id="gm-item-id" class="gm-input" /></div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_item_count', Gm.LANG) + '</label>' +
                '<input type="number" min="1" max="20" value="1" id="gm-item-count" class="gm-input" /></div>' +
                '<div class="gm-item-preview" id="gm-item-preview" hidden><img src="" alt="" /><span></span></div>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_send', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            didOpen: function () {
                $('#gm-item-id').on('change blur', function () {
                    Gm.itemPreview(realm, $(this).val());
                }).focus();
            },
            preConfirm: function () {
                var item = parseInt($('#gm-item-id').val(), 10) || 0;

                if (item < 1) {
                    Swal.showValidationMessage(lang('js_item_id', Gm.LANG));
                    return false;
                }

                return {
                    item: item,
                    count: Math.min(20, Math.max(1, parseInt($('#gm-item-count').val(), 10) || 1))
                };
            }
        }).then(function (result) {
            if (result.isConfirmed) {
                onSubmit(result.value.item, result.value.count);
            }
        });
    },

    itemPreview: function (realm, item) {
        item = parseInt(item, 10) || 0;

        if (item < 1) {
            $('#gm-item-preview').prop('hidden', true);
            return;
        }

        $('#gm-item-preview').prop('hidden', false).find('span').text(lang('js_loading', Gm.LANG));

        $.post(Config.URL + Gm.ROUTE + 'players/itemInfo', {
            csrf_token_name: Gm.csrf(),
            item: item,
            realm: realm
        }, function (data) {
            if (!data || !data.success) {
                $('#gm-item-preview').find('span').text(lang('js_item_preview', Gm.LANG));
                return;
            }

            $('#gm-item-preview img').attr('src', data.icon);
            $('#gm-item-preview span').text(data.name + ' (#' + data.item + ')');
        }, 'json').fail(function () {
            $('#gm-item-preview').find('span').text(lang('js_item_preview', Gm.LANG));
        });
    },

    /**
     * Save the priority and the staff note of a ticket
     */
    ticketMeta: function (realm, ticket) {
        Gm.post('meta/' + realm + '/' + ticket, {
            priority: $('#gm-priority-' + realm + '-' + ticket).val(),
            note: $('#gm-note-' + realm + '-' + ticket).val()
        }, function (data) {
            if (!data.success) {
                Gm._error(data.message);
                return;
            }

            $('#gm-priority-badge-' + realm + '-' + ticket)
                .removeClass('gm-badge-low gm-badge-normal gm-badge-high gm-badge-urgent')
                .addClass('gm-badge-' + data.priority);

            Gm._success(data.message);
        });
    },

    /**
     * Take or release a ticket
     */
    ticketAssign: function (realm, ticket) {
        Gm.post('assign/' + realm + '/' + ticket, {}, function (data) {
            if (!data.success) {
                Gm._error(data.message);
                return;
            }

            Gm._success(data.message, function () {
                window.location.reload();
            });
        });
    },

    /* -----------------------------------------------------------------
     |  Ban management
     * ----------------------------------------------------------------- */

    /**
     * Ban an account, used by the dashboard, the ticket queue and the
     * ban list
     */
    banAccount: function (username) {
        var durations = Gm.list('#gm-ban-durations');
        var reasons = Gm.list('#gm-ban-reasons');

        if (!durations.length) {
            durations = [{ value: '24', label: '24' }];
        }

        Swal.fire({
            title: lang('js_ban_title', Gm.LANG),
            width: 560,
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_account', Gm.LANG) + '</label>' +
                '<input type="text" id="gm-ban-account" class="gm-input" value="' + Gm._escape(username || '') + '" /></div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_ban_duration', Gm.LANG) + '</label>' +
                Gm._select('gm-ban-hours', durations, durations[0].value) + '</div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_reason', Gm.LANG) + '</label>' +
                '<input type="text" id="gm-ban-reason" class="gm-input" placeholder="' + Gm._escape(lang('js_ban_reason_hint', Gm.LANG)) + '" />' +
                '<div class="gm-swal-chips" id="gm-ban-reason-chips"></div></div>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_ban_confirm', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            didOpen: function () {
                Gm._chips($('#gm-ban-reason-chips'), reasons, '#gm-ban-reason');
                $('#gm-ban-account').focus();
            },
            preConfirm: function () {
                var account = $.trim($('#gm-ban-account').val());

                if (account === '') {
                    Swal.showValidationMessage(lang('js_account', Gm.LANG));
                    return false;
                }

                if ($.trim($('#gm-ban-reason').val()) === '') {
                    Swal.showValidationMessage(lang('js_ban_reason_hint', Gm.LANG));
                    return false;
                }

                return {
                    account: account,
                    hours: parseInt($('#gm-ban-hours').val(), 10),
                    reason: $.trim($('#gm-ban-reason').val())
                };
            }
        }).then(function (result) {
            if (!result.isConfirmed) {
                return;
            }

            Gm.post('ban/' + encodeURIComponent(result.value.account), {
                hours: result.value.hours,
                reason: result.value.reason
            }, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    if (window.location.pathname.indexOf('account_banned') !== -1) {
                        window.location.reload();
                    }
                });
            });
        });
    },

    banIp: function (ip) {
        var durations = Gm.list('#gm-ban-durations');
        var reasons = Gm.list('#gm-ban-reasons');

        if (!durations.length) {
            durations = [{ value: '24', label: '24' }];
        }

        Swal.fire({
            title: lang('js_ban_ip_title', Gm.LANG),
            width: 560,
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_ip', Gm.LANG) + '</label>' +
                '<input type="text" id="gm-ban-ip" class="gm-input" value="' + Gm._escape(ip || '') + '" /></div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_ban_duration', Gm.LANG) + '</label>' +
                Gm._select('gm-ban-ip-hours', durations, durations[0].value) + '</div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_reason', Gm.LANG) + '</label>' +
                '<input type="text" id="gm-ban-ip-reason" class="gm-input" placeholder="' + Gm._escape(lang('js_ban_reason_hint', Gm.LANG)) + '" />' +
                '<div class="gm-swal-chips" id="gm-ban-ip-chips"></div></div>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_ban_confirm', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            didOpen: function () {
                Gm._chips($('#gm-ban-ip-chips'), reasons, '#gm-ban-ip-reason');
            },
            preConfirm: function () {
                var address = $.trim($('#gm-ban-ip').val());

                if (address === '') {
                    Swal.showValidationMessage(lang('js_ip', Gm.LANG));
                    return false;
                }

                if ($.trim($('#gm-ban-ip-reason').val()) === '') {
                    Swal.showValidationMessage(lang('js_ban_reason_hint', Gm.LANG));
                    return false;
                }

                return {
                    ip: address,
                    hours: parseInt($('#gm-ban-ip-hours').val(), 10),
                    reason: $.trim($('#gm-ban-ip-reason').val())
                };
            }
        }).then(function (result) {
            if (!result.isConfirmed) {
                return;
            }

            Gm.post('ip_banned/banIP', result.value, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    if (window.location.pathname.indexOf('ip_banned') !== -1) {
                        window.location.reload();
                    }
                });
            });
        });
    },

    unbanIp: function (ip) {
        Gm._confirm({
            title: lang('js_unban_ip_title', Gm.LANG),
            text: ip + ' - ' + lang('js_unban_ip_text', Gm.LANG),
            icon: 'question',
            confirmButtonText: lang('js_unban', Gm.LANG)
        }, function () {
            Gm.post('ip_banned/unbanIP', { ip: ip }, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    window.location.reload();
                });
            });
        });
    },

    unbanAccount: function (accountId, username) {
        Gm._confirm({
            title: lang('js_unban_title', Gm.LANG),
            text: (username || '#' + accountId) + ' - ' + lang('js_unban_text', Gm.LANG),
            icon: 'question',
            confirmButtonText: lang('js_unban', Gm.LANG)
        }, function () {
            Gm.post('account_banned/unban/' + accountId, {}, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    window.location.reload();
                });
            });
        });
    },

    /* -----------------------------------------------------------------
     |  Character tools
     * ----------------------------------------------------------------- */

    /**
     * Run one of the tools of the character profile
     */
    action: function (action, realm, guid, name, payload, options) {
        var run = function () {
            var data = $.extend({ action: action, realm: realm, guid: guid, name: name }, payload || {});

            Gm.post('players/action', data, function (response) {
                if (!response.success) {
                    Gm._error(response.message);
                    return;
                }

                Gm._success(response.message, options && options.reload ? function () {
                    window.location.reload();
                } : null);
            });
        };

        if (options && options.confirm) {
            Gm._confirm(options.confirm, run);
        } else {
            run();
        }
    },

    _tool: function (action, title, text) {
        return function (realm, guid, name) {
            Gm.action(action, realm, guid, name, {}, {
                reload: action === 'unban',
                confirm: {
                    title: lang(title, Gm.LANG),
                    text: lang(text, Gm.LANG),
                    icon: action === 'kick' || action === 'unban' ? 'warning' : 'question'
                }
            });
        };
    },

    mute: function (realm, guid, name, max) {
        Swal.fire({
            title: lang('js_mute_title', Gm.LANG),
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_mute_minutes', Gm.LANG) + '</label>' +
                '<input type="number" min="1" max="' + max + '" value="60" id="gm-mute-minutes" class="gm-input" /></div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_reason', Gm.LANG) + '</label>' +
                '<input type="text" id="gm-mute-reason" class="gm-input" /></div>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_mute_confirm', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            preConfirm: function () {
                var duration = parseInt($('#gm-mute-minutes').val(), 10) || 0;

                if (duration < 1 || duration > max) {
                    Swal.showValidationMessage(lang('js_mute_minutes', Gm.LANG));
                    return false;
                }

                return { minutes: duration, reason: $.trim($('#gm-mute-reason').val()) };
            }
        }).then(function (result) {
            if (result.isConfirmed) {
                Gm.action('mute', realm, guid, name, result.value, {});
            }
        });
    },

    muteOff: function (realm, guid, name, id) {
        Gm._confirm({
            title: lang('js_unmute_title', Gm.LANG),
            text: lang('js_unmute_text', Gm.LANG),
            icon: 'question'
        }, function () {
            Gm.action('unmute', realm, guid, name, { mute_id: id }, {});
        });
    },

    teleport: function (realm, guid, name, x, y, z, map) {
        Swal.fire({
            title: lang('js_teleport_title', Gm.LANG),
            width: 560,
            html: '<div class="gm-swal"><div class="gm-teleport-grid">' +
                '<div class="gm-field"><label class="gm-label">X</label><input type="text" id="gm-tp-x" class="gm-input" value="' + Gm._escape(x) + '" /></div>' +
                '<div class="gm-field"><label class="gm-label">Y</label><input type="text" id="gm-tp-y" class="gm-input" value="' + Gm._escape(y) + '" /></div>' +
                '<div class="gm-field"><label class="gm-label">Z</label><input type="text" id="gm-tp-z" class="gm-input" value="' + Gm._escape(z) + '" /></div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_map', Gm.LANG) + '</label><input type="number" id="gm-tp-map" class="gm-input" value="' + Gm._escape(map) + '" /></div>' +
                '</div><span class="gm-help">' + lang('js_teleport_text', Gm.LANG) + '</span></div>',
            showCancelButton: true,
            confirmButtonText: lang('js_teleport_confirm', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            didOpen: function () {
                $('#gm-tp-x').focus();
            },
            preConfirm: function () {
                var target = {
                    x: parseFloat($('#gm-tp-x').val()) || 0,
                    y: parseFloat($('#gm-tp-y').val()) || 0,
                    z: parseFloat($('#gm-tp-z').val()) || 0,
                    map: parseInt($('#gm-tp-map').val(), 10) || 0
                };

                if (!target.x && !target.y && !target.z) {
                    Swal.showValidationMessage(lang('js_teleport_text', Gm.LANG));
                    return false;
                }

                return target;
            }
        }).then(function (result) {
            if (result.isConfirmed) {
                Gm.action('teleport', realm, guid, name, result.value, {});
            }
        });
    },

    setLevel: function (realm, guid, name, current, max) {
        Swal.fire({
            title: lang('js_level_title', Gm.LANG),
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_level_text', Gm.LANG) + '</label>' +
                '<input type="number" min="1" max="' + max + '" value="' + current + '" id="gm-level" class="gm-input" /></div>' +
                '<span class="gm-help">' + lang('js_level_hint', Gm.LANG) + '</span>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_save', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            preConfirm: function () {
                var level = parseInt($('#gm-level').val(), 10) || 0;

                if (level < 1 || level > max) {
                    Swal.showValidationMessage(lang('js_level_text', Gm.LANG));
                    return false;
                }

                return { level: level };
            }
        }).then(function (result) {
            if (result.isConfirmed) {
                Gm.action('level', realm, guid, name, result.value, {});
            }
        });
    },

    setMoney: function (realm, guid, name, current, max) {
        Swal.fire({
            title: lang('js_money_title', Gm.LANG),
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_money_text', Gm.LANG) + '</label>' +
                '<input type="number" min="0" max="' + max + '" value="' + current + '" id="gm-gold" class="gm-input" /></div>' +
                '<span class="gm-help">' + lang('js_money_hint', Gm.LANG) + '</span>' +
                '</div>',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonText: lang('js_save', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            preConfirm: function () {
                var gold = parseInt($('#gm-gold').val(), 10);

                if (isNaN(gold) || gold < 0 || gold > max) {
                    Swal.showValidationMessage(lang('js_money_text', Gm.LANG));
                    return false;
                }

                return { gold: gold };
            }
        }).then(function (result) {
            if (result.isConfirmed) {
                Gm.action('money', realm, guid, name, result.value, {});
            }
        });
    },

    sendMail: function (realm, guid, name) {
        Swal.fire({
            title: lang('js_mail_title', Gm.LANG),
            width: 580,
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_mail_subject', Gm.LANG) + '</label>' +
                '<input type="text" id="gm-mail-subject" class="gm-input" maxlength="120" /></div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_mail_body', Gm.LANG) + '</label>' +
                '<textarea id="gm-mail-body" class="gm-input gm-textarea" maxlength="7990"></textarea></div>' +
                '<span class="gm-help">' + lang('js_mail_hint', Gm.LANG) + '</span>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_send', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            preConfirm: function () {
                var subject = $.trim($('#gm-mail-subject').val());
                var body = $.trim($('#gm-mail-body').val());

                if (subject === '' || body === '') {
                    Swal.showValidationMessage(lang('js_mail_hint', Gm.LANG));
                    return false;
                }

                return { subject: subject, body: body };
            }
        }).then(function (result) {
            if (result.isConfirmed) {
                Gm.action('mail', realm, guid, name, result.value, {});
            }
        });
    },

    sendItemTo: function (realm, guid, name) {
        Gm.itemDialog(lang('js_item_title', Gm.LANG), realm, function (item, count) {
            Gm.action('item', realm, guid, name, { item: item, count: count }, {});
        });
    },

    banCharacter: function (realm, guid, name, account) {
        Gm.banAccount(account);
    },

    /* -----------------------------------------------------------------
     |  Staff notes
     * ----------------------------------------------------------------- */

    saveNote: function (realm, guid) {
        var note = $.trim($('#gm-note-text').val());

        if (note === '') {
            Gm._error(lang('js_note_empty', Gm.LANG));
            return;
        }

        Gm.post('players/note', { realm: realm, guid: guid, note: note }, function (data) {
            if (!data.success) {
                Gm._error(data.message);
                return;
            }

            Gm._success(data.message, function () {
                window.location.reload();
            });
        });
    },

    deleteNote: function (id, element) {
        Gm._confirm({
            title: lang('js_note_title', Gm.LANG),
            text: lang('js_note_delete', Gm.LANG),
            icon: 'warning'
        }, function () {
            Gm.post('players/note', { delete: id }, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    $(element).parents('.gm-note').slideUp(200, function () {
                        $(this).remove();
                    });
                });
            });
        });
    },

    /* -----------------------------------------------------------------
     |  Quick actions and announcements
     * ----------------------------------------------------------------- */

    /**
     * Kick a player by name, used by the quick actions of the dashboard
     */
    kickPlayer: function (realmId) {
        var realms = Gm.list('#gm-realms');

        Swal.fire({
            title: lang('js_kick_title', Gm.LANG),
            html: '<div class="gm-swal">' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_realm', Gm.LANG) + '</label>' +
                Gm._select('gm-kick-realm', realms, realmId) + '</div>' +
                '<div class="gm-field"><label class="gm-label">' + lang('js_character', Gm.LANG) + '</label>' +
                '<input type="text" id="gm-kick-name" class="gm-input" /></div>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: lang('js_kick_confirm', Gm.LANG),
            cancelButtonText: lang('js_cancel', Gm.LANG),
            preConfirm: function () {
                var name = $.trim($('#gm-kick-name').val());

                if (name === '') {
                    Swal.showValidationMessage(lang('js_character', Gm.LANG));
                    return false;
                }

                return { realm: $('#gm-kick-realm').val(), character: name };
            }
        }).then(function (result) {
            if (!result.isConfirmed) {
                return;
            }

            Gm.post('kick', result.value, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message);
            });
        });
    },

    previewAnnouncement: function () {
        var field = $('#gm-announce-message');
        var message = field.val();

        $('#gm-announce-preview').text(message === '' ? lang('js_announce_empty', Gm.LANG) : message);
        $('#gm-announce-left').text(Math.max(0, parseInt(field.attr('maxlength'), 10) - message.length));
    },

    selectRealms: function (checked) {
        $('input[name="gm-realm"]').not(':disabled').prop('checked', !!checked);
    },

    sendAnnouncement: function () {
        var message = $.trim($('#gm-announce-message').val());
        var realms = $('input[name="gm-realm"]:checked').map(function () {
            return $(this).val();
        }).get();

        if (message === '') {
            Gm._error(lang('js_announce_empty', Gm.LANG));
            return;
        }

        if (!realms.length) {
            Gm._error(lang('js_select_realm', Gm.LANG));
            return;
        }

        Gm._confirm({
            title: lang('js_announce_title', Gm.LANG),
            text: lang('js_announce_text', Gm.LANG),
            icon: 'question',
            confirmButtonText: lang('js_announce_confirm', Gm.LANG)
        }, function () {
            Gm.post('announce/send', { message: message, realms: realms }, function (data) {
                if (!data.success) {
                    Gm._error(data.message);
                    return;
                }

                Gm._success(data.message, function () {
                    window.location.reload();
                });
            });
        });
    }
};

/**
 * The tools that only need a confirmation, they all share the same flow
 */
Gm.kick = Gm._tool('kick', 'js_kick_title', 'js_kick_text');
Gm.freeze = Gm._tool('freeze', 'js_freeze_title', 'js_freeze_text');
Gm.unfreeze = Gm._tool('unfreeze', 'js_unfreeze_title', 'js_unfreeze_text');
Gm.revive = Gm._tool('revive', 'js_revive_title', 'js_revive_text');
Gm.summon = Gm._tool('summon', 'js_summon_title', 'js_summon_text');
Gm.jumpTo = Gm._tool('goto', 'js_goto_title', 'js_goto_text');
Gm.unbanCharacter = Gm._tool('unban', 'js_unban_title', 'js_unban_text');

$(document).ready(function () {
    Gm.boot();
});
