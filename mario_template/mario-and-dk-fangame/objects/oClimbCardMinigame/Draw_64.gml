if (minigame_state != "results") exit;

function _draw_bowser_mark_gui(_cx, _cy, _scale, _alpha) {
    draw_set_alpha(_alpha);
    draw_set_color(make_color_rgb(70, 4, 4));
    draw_circle(_cx, _cy, 18 * _scale, false);
    draw_set_color(make_color_rgb(175, 0, 0));
    draw_circle(_cx, _cy, 13 * _scale, false);
    draw_set_color(c_black);
    draw_circle(_cx - 6 * _scale, _cy - 4 * _scale, 3 * _scale, false);
    draw_circle(_cx + 6 * _scale, _cy - 4 * _scale, 3 * _scale, false);
    draw_rectangle(_cx - 9 * _scale, _cy + 4 * _scale, _cx + 9 * _scale, _cy + 7 * _scale, false);
    draw_set_alpha(1);
}

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

var _icon_count = card_changes;
var _spacing = 42;
var _start_x = _gw * 0.5 - ((_icon_count - 1) * _spacing) * 0.5;
var _icon_y = _gh * 0.45;
var _visible_icons = clamp(floor(result_timer / result_icon_step), 0, _icon_count);
var _bowser_start = _icon_count * result_icon_step;
var _visible_bowser = clamp(floor(max(0, result_timer - _bowser_start) / result_bowser_step), 0, bowser_hits);

for (var _i = 0; _i < _visible_icons; _i++) {
    var _x = _start_x + _i * _spacing;
    var _turns_bad = _i >= _icon_count - _visible_bowser;
    var _pop_t = clamp((result_timer - _i * result_icon_step) / max(1, result_icon_step), 0, 1);
    var _scale = 1.6 + sin(_pop_t * pi) * 0.18;

    if (_turns_bad) {
        _draw_bowser_mark_gui(_x, _icon_y, _scale * 0.9, 1);
    } else if (asset_get_index("vie") >= 0) {
        draw_sprite_ext(vie, 0, _x, _icon_y, _scale, _scale, 0, c_white, 1);
    } else {
        draw_set_color(make_color_rgb(70, 220, 80));
        draw_circle(_x, _icon_y, 14 * _scale, false);
    }
}

if (result_timer >= result_text_time) {
    if (asset_get_index("mario_ds") >= 0) draw_set_font(mario_ds);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_color(c_black);
    draw_text_transformed(_gw * 0.5 + 3, _gh * 0.65 + 3, string(reward_lives) + " 1-UP", 1.35, 1.35, 0);
    draw_set_color(make_color_rgb(255, 246, 70));
    draw_text_transformed(_gw * 0.5, _gh * 0.65, string(reward_lives) + " 1-UP", 1.35, 1.35, 0);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

draw_set_alpha(1);
