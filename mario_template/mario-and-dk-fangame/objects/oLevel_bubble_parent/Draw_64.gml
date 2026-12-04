/// oLevel_bubble_parent Draw_64 — hover preview card (image 4 style)

if (variable_global_exists("start_menu_active") && global.start_menu_active) exit;
if (variable_global_exists("world_map_paused") && global.world_map_paused) exit;
if (variable_global_exists("world_map_level_entry_lock") && global.world_map_level_entry_lock > 0) exit;
if (!variable_instance_exists(id, "level_room")) exit;

var _player_near = scr_world_level_bubble_player_near(id, 120);
if (!_player_near) exit;

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

// Convert world position to GUI position
var _cam = view_camera[0];
if (_cam == -1) exit;
var _cx = camera_get_view_x(_cam);
var _cy = camera_get_view_y(_cam);
var _cw = camera_get_view_width(_cam);
var _ch = camera_get_view_height(_cam);
var _gui_scale_x = _gw / max(1, _cw);
var _gui_scale_y = _gh / max(1, _ch);
var _screen_x = (x - _cx) * _gui_scale_x;
var _screen_y = (y - _cy) * _gui_scale_y;

// Find level index
var _level_index = -1;
for (var _i = 0; _i < array_length(global.level_names); _i++) {
    if (global.level_names[_i] == level_room) {
        _level_index = _i;
        break;
    }
}

// Level display name
var _level_display = scr_level_display_number(level_room);
var _level_name = scr_level_display_name(level_room);

// Card dimensions
var _card_w = 260;
var _card_h = 170;
var _card_x = _screen_x - _card_w * 0.5;
var _card_y = _screen_y - _card_h - 80;
var _card_alpha = 0.92;

// Bob animation
var _bob = round(sin(current_time * 0.003) * 4);
_card_y += _bob;

// Card background
draw_set_alpha(0.82 * _card_alpha);
draw_set_color(c_black);
draw_roundrect(_card_x - 4, _card_y - 4, _card_x + _card_w + 4, _card_y + _card_h + 4, false);

// Inner card
draw_set_alpha(0.9 * _card_alpha);
draw_set_color(make_color_rgb(25, 50, 38));
draw_roundrect(_card_x, _card_y, _card_x + _card_w, _card_y + _card_h, false);

// Level number
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_font(mario_ds);
draw_set_alpha(_card_alpha);
draw_set_color(c_white);
draw_text_transformed(_card_x + _card_w * 0.5, _card_y + 22, _level_display, 0.85, 0.85, 0);

// Level name
draw_set_font(Font2);
draw_set_alpha(0.85 * _card_alpha);
draw_set_color(make_color_rgb(200, 220, 200));
draw_text_transformed(_card_x + _card_w * 0.5, _card_y + 44, _level_name, 0.42, 0.42, 0);

// Star coins row
if (_level_index >= 0) {
    var _star_y = _card_y + 78;
    var _star_gap = 44;
    var _star_start_x = _card_x + _card_w * 0.5 - _star_gap;

    for (var _s = 0; _s < 3; _s++) {
        var _sx = _star_start_x + _s * _star_gap;
        var _collected = false;
        if (variable_global_exists("level_stars")
            && _level_index < array_length(global.level_stars)
            && is_array(global.level_stars[_level_index])
            && _s < array_length(global.level_stars[_level_index])) {
            _collected = global.level_stars[_level_index][_s] > 0;
        }

        var _spr = _collected ? asset_get_index("star_coin") : asset_get_index("empty_star_coin");
        if (_spr != -1) {
            draw_sprite_ext(_spr, 0, _sx, _star_y, 1.2, 1.2, 0, c_white, _card_alpha * (_collected ? 1 : 0.35));
        }
    }
}

// Completion status
var _status = "";
if (_level_index >= 0 && variable_global_exists("level_completed") && _level_index < array_length(global.level_completed)) {
    if (global.level_completed[_level_index] == 2) _status = "CLEARED";
    else if (global.level_completed[_level_index] == 1) _status = "AVAILABLE";
    else _status = "LOCKED";
}

if (_status != "") {
    draw_set_font(Font2);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_alpha(0.7 * _card_alpha);
    var _status_col = (_status == "CLEARED") ? make_color_rgb(100, 255, 100) :
        ((_status == "LOCKED") ? make_color_rgb(180, 180, 180) : make_color_rgb(255, 232, 52));
    draw_set_color(_status_col);
    draw_text_transformed(_card_x + _card_w * 0.5, _card_y + _card_h - 22, _status, 0.5, 0.5, 0);
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_color(c_white);
