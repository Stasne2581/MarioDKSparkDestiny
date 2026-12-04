var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var cx = _gw / 2;
var cy = _gh / 2;

var _t = state == 0 || state == 2 ? fade_alpha : 1;

var _level_progress = min(1, _t * 2.5);
var _level_ease = 1 - power(1 - _level_progress, 4);
var _level_x = cx + _gw * 0.6 * (1 - _level_ease);

draw_set_font(Fontgame_copyright);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_alpha(fade_alpha);
draw_set_color(c_black);
draw_text(_level_x + 2, cy - 250 + 2, level_text);
draw_set_color(c_white);
draw_text(_level_x, cy - 250, level_text);

var _life_progress = max(0, min(1, (_t - 0.05) * 2.5));
var _life_ease = 1 - power(1 - _life_progress, 4);

draw_set_alpha(fade_alpha);
var _life_value = global.life;
if (scr_multiplayer_active()) {
    var _p1x = lerp(-_gw * 0.3, cx - 145, _life_ease);
    var _p1n = lerp(-_gw * 0.3, cx - 160, _life_ease);
    var _p2x = lerp(-_gw * 0.3, cx + 105, _life_ease);
    var _p2n = lerp(-_gw * 0.3, cx + 90, _life_ease);
    draw_text(_p1x, cy - 70, "P1");
    draw_text(_p2x, cy - 70, "P2");
    draw_nombre_piece(scr_coop_life_get(1), _p1n, cy, 4);
    draw_nombre_piece(scr_coop_life_get(2), _p2n, cy, 4);
} else {
    var _lx = lerp(-_gw * 0.3, cx - 20, _life_ease);
    draw_nombre_piece(_life_value, _lx, cy, 4);
}