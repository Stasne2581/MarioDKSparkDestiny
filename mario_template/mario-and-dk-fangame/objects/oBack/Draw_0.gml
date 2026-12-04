var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _cy = _gh * 0.5;

draw_set_alpha(1);
draw_set_color(make_color_rgb(8, 12, 22));
draw_rectangle(0, 0, _gw, _gh, false);

draw_set_font(Font2);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(c_black);
draw_text_transformed(_cx + 3, _cy + 3, "OPTIONS", 1.4, 1.4, 0);
draw_set_color(c_white);
draw_text_transformed(_cx, _cy, "OPTIONS", 1.4, 1.4, 0);

draw_set_color(c_black);
draw_text_transformed(_cx + 2, _cy + 42, "X / B  BACK", 0.62, 0.62, 0);
draw_set_color(make_color_rgb(255, 238, 103));
draw_text_transformed(_cx, _cy + 40, "X / B  BACK", 0.62, 0.62, 0);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
