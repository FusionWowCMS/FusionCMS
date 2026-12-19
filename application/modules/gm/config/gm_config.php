<?php

/*
|--------------------------------------------------------------------------
| GM panel
|--------------------------------------------------------------------------
| Every console command of the dashboard can be changed here, so the module
| works on AzerothCore, TrinityCore, CMaNGOS and the rest without touching
| the controllers. The placeholders are replaced with the values of the
| action, a command that does not contain its placeholder is sent as it is.
|
|   %character%  character name
|   %account%    account name
|   %minutes%    duration in minutes
|   %reason%     reason, quoted
|   %message%    announcement text, quoted
|   %level%      new level
|   %id%         ticket id
|   %x% %y% %z%  coordinates
|   %map%        map id
|
*/

// Ticket answer mail
$config['gm_answertitle'] = "GM ticket answer";

// Item delivery mail
$config['gm_senditemtitle'] = "GM item delivery";
$config['gm_senditembody'] = "A Game Master has sent you an item!";

// Mail that carries the gold of the "send gold" tool
$config['gm_goldmailtitle'] = "GM gold delivery";

// The realm may not have a remote console (some emulators or hosts do not
// expose one). Tools that need it are disabled in the dashboard if it is off.
$config['gm_kickcommand'] = ".kick %character%";
$config['gm_mute_command'] = ".mute %character% %minutes% %reason%";
$config['gm_unmute_command'] = ".unmute %character%";
$config['gm_freeze_command'] = ".freeze %character%";
$config['gm_unfreeze_command'] = ".unfreeze %character%";
$config['gm_revive_command'] = ".revive %character%";
$config['gm_summon_command'] = ".summon %character%";
$config['gm_goto_command'] = ".go xyz %x% %y% %z% %map%";
$config['gm_teleport_command'] = ".teleport %character% %x% %y% %z% %map%";
$config['gm_announce_command'] = ".announce %message%";
$config['gm_level_command'] = ".character level %character% %level%";
$config['gm_ticketclose_command'] = ".ticket close %id%";

// Mute durations, in minutes
$config['gm_mute_default_minutes'] = 60;
$config['gm_mute_max_minutes'] = 20160;

// Where the unstuck tool drops the character
$config['gm_unstuck_position_x'] = "-1829.76";
$config['gm_unstuck_position_y'] = "5362.1948";
$config['gm_unstuck_position_z'] = "-12.427672";
$config['gm_unstuck_map'] = "530";
$config['gm_unstuck_orientation'] = "2.056173";

// Character level tool
$config['gm_max_level'] = 80;

// Gold tool, counted in gold coins (not copper)
$config['gm_max_gold'] = 214748;

// Interface
$config['gm_players_per_page'] = 25;
$config['gm_history_per_page'] = 50;
$config['gm_dashboard_tickets'] = 6;
$config['gm_dashboard_logs'] = 8;
$config['gm_disable_send_item'] = false;

// A ticket is flagged in the queue when it waited longer than this
$config['gm_ticket_warning_hours'] = 4;
$config['gm_ticket_high_hours'] = 12;
$config['gm_ticket_urgent_hours'] = 24;

// Length limits
$config['gm_note_max_length'] = 1000;
$config['gm_announce_max_length'] = 255;

// Durations offered by the ban dialog, in hours. 0 = permanent
$config['gm_ban_presets'] = [1, 24, 72, 168, 720, 8760, 0];

// Reasons offered by the ban dialog. The keys point at
// $lang['ban_reason_*'] of language/<language>/gm.php, so they are translated.
$config['gm_ban_reasons'] = [
    'cheating',
    'insult',
    'advertising',
    'bug_abuse',
    'gold_selling',
    'afk',
];

// Quick answers of the ticket reply box, same mechanism as the ban reasons
$config['gm_canned_responses'] = [
    'greeting',
    'need_info',
    'resolved',
    'unstuck_done',
    'item_restored',
    'follow_up',
];
