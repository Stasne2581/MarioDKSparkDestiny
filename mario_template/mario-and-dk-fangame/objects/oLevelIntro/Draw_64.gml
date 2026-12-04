var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();
var _t = 1 - (timer / max(1, total_timer));
var _alpha = min(1, sin(_t * pi) * 1.35);

var _old_h = draw_get_halign();
var _old_v = draw_get_valign();
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_alpha(0.55 * _alpha);
draw_set_color(c_black);
draw_rectangle(0, _gui_h * 0.35, _gui_w, _gui_h * 0.62, false);

draw_set_alpha(_alpha);
draw_set_color(c_white);
draw_text(_gui_w * 0.5, _gui_h * 0.46, string(intro_title));
if (intro_subtitle != "") {
    draw_text(_gui_w * 0.5, _gui_h * 0.54, string(intro_subtitle));
}

draw_set_alpha(1);
draw_set_halign(_old_h);
draw_set_valign(_old_v);
