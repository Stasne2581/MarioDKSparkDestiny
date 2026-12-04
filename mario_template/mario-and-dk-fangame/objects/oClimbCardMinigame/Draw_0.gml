function _draw_bowser_mark_world(_cx, _cy, _scale, _alpha) {
    draw_set_alpha(_alpha);
    draw_set_color(make_color_rgb(85, 8, 8));
    draw_circle(_cx, _cy, 18 * _scale, false);
    draw_set_color(make_color_rgb(170, 0, 0));
    draw_circle(_cx, _cy, 13 * _scale, false);
    draw_set_color(c_black);
    draw_circle(_cx - 6 * _scale, _cy - 4 * _scale, 3 * _scale, false);
    draw_circle(_cx + 6 * _scale, _cy - 4 * _scale, 3 * _scale, false);
    draw_rectangle(_cx - 9 * _scale, _cy + 4 * _scale, _cx + 9 * _scale, _cy + 7 * _scale, false);
    draw_set_alpha(1);
}

var _left = x;
var _top = y;
var _right = x + board_width;
var _bottom = y + board_height;
var _floor_top = _bottom - ground_height;

draw_set_alpha(0.92);
draw_rectangle_color(_left, _top, _right, _bottom, make_color_rgb(255, 249, 150), make_color_rgb(249, 225, 92), make_color_rgb(229, 184, 76), make_color_rgb(255, 237, 117), false);
draw_set_alpha(1);
draw_set_color(make_color_rgb(158, 126, 34));
draw_rectangle(_left, _top, _right, _bottom, true);

draw_set_alpha(0.28);
draw_set_color(c_white);
for (var _line_x = _left + 12; _line_x < _right; _line_x += 18) {
    draw_line(_line_x, _top + 8, _line_x + board_height * 0.55, _floor_top - 8);
    draw_line(_line_x, _floor_top - 8, _line_x + board_height * 0.55, _top + 8);
}
draw_set_alpha(1);

draw_rectangle_color(_left, _floor_top, _right, _bottom, make_color_rgb(204, 245, 255), make_color_rgb(177, 229, 242), make_color_rgb(142, 203, 225), make_color_rgb(198, 241, 255), false);
draw_set_color(make_color_rgb(80, 156, 185));
draw_line(_left, _floor_top, _right, _floor_top);

var _cols = card_cols;
var _rows = card_rows;
var _gap_x = max(8, (board_width - (_cols * card_width)) / max(1, _cols + 1));
var _gap_y = max(8, ((board_height - ground_height - 34) - (_rows * card_height)) / max(1, _rows + 1));
var _grid_w = _cols * card_width + (_cols - 1) * _gap_x;
var _grid_h = _rows * card_height + (_rows - 1) * _gap_y;
var _start_x = x + (board_width - _grid_w) * 0.5;
var _start_y = y + max(16, (board_height - ground_height - _grid_h) * 0.5);

if (asset_get_index("mario_ds") >= 0) draw_set_font(mario_ds);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

for (var _i = 0; _i < array_length(card_values); _i++) {
    var _c = _i mod _cols;
    var _r = _i div _cols;
    var _card_x = _start_x + _c * (card_width + _gap_x);
    var _card_y = _start_y + _r * (card_height + _gap_y);
    var _pop = 1 + card_pop[_i] * 0.14;
    var _cw = card_width * _pop;
    var _ch = card_height * _pop;
    var _cx = _card_x + card_width * 0.5;
    var _cy = _card_y + card_height * 0.5;
    var _x1 = _cx - _cw * 0.5;
    var _y1 = _cy - _ch * 0.5;
    var _x2 = _cx + _cw * 0.5;
    var _y2 = _cy + _ch * 0.5;

    draw_set_alpha(0.35);
    draw_set_color(make_color_rgb(88, 74, 22));
    draw_rectangle(_x1 + 4, _y1 + 5, _x2 + 4, _y2 + 5, false);
    draw_set_alpha(1);

    draw_rectangle_color(_x1, _y1, _x2, _y2, make_color_rgb(255, 254, 202), make_color_rgb(240, 222, 80), make_color_rgb(193, 166, 42), make_color_rgb(255, 249, 156), false);
    draw_set_color(make_color_rgb(113, 96, 23));
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_rectangle(_x1 + 5 * _pop, _y1 + 5 * _pop, _x2 - 5 * _pop, _y2 - 5 * _pop, true);

    if (!card_revealed[_i]) {
        draw_set_color(make_color_rgb(92, 83, 45));
        draw_text_transformed(_cx, _cy + 1, "?", 1.2 * _pop, 1.2 * _pop, 0);
        draw_set_color(c_white);
        draw_text_transformed(_cx - 1, _cy, "?", 1.2 * _pop, 1.2 * _pop, 0);
    } else if (card_values[_i] == 1) {
        if (asset_get_index("vie") >= 0) {
            draw_sprite_ext(vie, 0, _cx, _cy - 1, 1.3 * _pop, 1.3 * _pop, 0, c_white, 1);
        } else {
            draw_set_color(make_color_rgb(42, 170, 58));
            draw_text_transformed(_cx, _cy, "1UP", 0.55 * _pop, 0.55 * _pop, 0);
        }
    } else {
        _draw_bowser_mark_world(_cx, _cy, _pop, 1);
    }
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);

if (minigame_state == "play") {
    draw_set_color(c_white);
    draw_text(x + 10, y + board_height + 6, string(flips_used) + "/" + string(card_changes));
}
