function end_world_draw_shadow_text(_x, _y, _text, _font, _color, _scale, _halign) {
    draw_set_font(_font);
    draw_set_halign(_halign);
    draw_set_valign(fa_middle);

    draw_set_color(c_black);
    draw_text_transformed(_x + 5 * _scale, _y + 5 * _scale, _text, _scale, _scale, 0);

    draw_set_color(_color);
    draw_text_transformed(_x, _y, _text, _scale, _scale, 0);
}

function end_world_draw_panel(_x, _y, _w, _h) {
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(126, 61, 26));
    draw_rectangle(_x - 10, _y + 8, _x + _w + 10, _y + _h + 8, false);

    draw_set_color(make_color_rgb(238, 176, 82));
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);

    draw_set_color(make_color_rgb(196, 111, 43));
    draw_rectangle(_x + 7, _y + 7, _x + _w - 7, _y + _h - 7, true);

    draw_set_color(make_color_rgb(144, 76, 34));
    draw_line_width(_x + 18, _y + 12, _x + _w - 22, _y + 12, 3);
    draw_line_width(_x + 20, _y + _h - 14, _x + _w - 18, _y + _h - 14, 3);
}

function end_world_draw_sprite_panel(_spr, _x, _y, _w, _h) {
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_sprite_stretched(_spr, 0, _x, _y, _w, _h);
}

function end_world_select_key_name(_bind) {
    if (_bind >= 1000) {
        var _button = _bind - 1000;

        switch (_button) {
            case gp_face1: return "A";
            case gp_face2: return "B";
            case gp_face3: return "X";
            case gp_face4: return "Y";
            case gp_shoulderl: return "L";
            case gp_shoulderr: return "R";
            case gp_shoulderlb: return "LB";
            case gp_shoulderrb: return "RB";
            case gp_select: return "Select";
            case gp_start: return "Start";
            case gp_stickl: return "L Stick";
            case gp_stickr: return "R Stick";
            case gp_padu: return "D-pad Up";
            case gp_padd: return "D-pad Down";
            case gp_padl: return "D-pad Left";
            case gp_padr: return "D-pad Right";
        }

        return "Button " + string(_button);
    }

    if (_bind >= ord("A") && _bind <= ord("Z")) return chr(_bind);
    if (_bind >= ord("0") && _bind <= ord("9")) return chr(_bind);

    switch (_bind) {
        case vk_up: return "Up";
        case vk_down: return "Down";
        case vk_left: return "Left";
        case vk_right: return "Right";
        case vk_space: return "Space";
        case vk_enter: return "Enter";
        case vk_shift: return "Shift";
        case vk_control: return "Ctrl";
        case vk_alt: return "Alt";
        case vk_escape: return "Esc";
    }

    return "Key " + string(_bind);
}

var gui_w = display_get_gui_width();
var gui_h = display_get_gui_height();
var cx = gui_w * 0.5;

draw_set_alpha(1);
draw_set_color(make_color_rgb(34, 45, 87));
draw_rectangle(0, 0, gui_w, gui_h * 0.78, false);

draw_set_alpha(0.55);
draw_set_color(make_color_rgb(15, 87, 112));
draw_rectangle(0, gui_h * 0.50, gui_w, gui_h * 0.86, false);

draw_set_alpha(1);
draw_set_color(c_black);
for (var _i = 0; _i < 9; _i++) {
    var _sx = _i * (gui_w / 8);
    draw_triangle(_sx - 45, 0, _sx + 45, 0, _sx + 8, 90 + ((_i * 37) mod 120), false);
}

draw_rectangle(0, gui_h * 0.74, gui_w, gui_h, false);

for (var _b = 0; _b < 7; _b++) {
    var _bx = gui_w * 0.52 + _b * 95;
    var _bh = 170 + ((_b * 53) mod 150);
    draw_triangle(_bx - 70, gui_h * 0.76, _bx + 80, gui_h * 0.76, _bx + 5, gui_h * 0.76 - _bh, false);
}

gpu_set_blendmode(bm_add);
draw_set_alpha(0.22);
draw_set_color(make_color_rgb(255, 218, 128));
draw_triangle(gui_w * 0.31, 0, gui_w * 0.43, 0, gui_w * 0.36, gui_h * 0.82, false);
draw_set_alpha(0.18);
draw_circle(cx * 0.62, gui_h * 0.82, gui_w * 0.18, false);
gpu_set_blendmode(bm_normal);

for (var _c = 0; _c < 70; _c++) {
    var _seed = result_fx_seed + _c * 19.37;
    var _rx = frac(sin(_seed) * 43758.5453);
    var _ry = frac(sin(_seed + 5.31) * 24634.6345);
    var _spd = 0.25 + frac(sin(_seed + 9.17) * 1337.31) * 0.8;
    var _px = frac(_rx + show_timer * 0.0012 * _spd) * gui_w;
    var _py = frac(_ry + show_timer * 0.0020 * _spd) * gui_h;
    var _sz = 5 + frac(sin(_seed + 3.7) * 761.2) * 9;
    var _col_pick = _c mod 5;
    var _col = c_yellow;

    if (_col_pick == 1) _col = make_color_rgb(39, 215, 230);
    if (_col_pick == 2) _col = make_color_rgb(255, 126, 35);
    if (_col_pick == 3) _col = make_color_rgb(176, 224, 92);
    if (_col_pick == 4) _col = make_color_rgb(230, 188, 116);

    draw_set_alpha(0.85);
    draw_set_color(_col);
    draw_rectangle(_px, _py, _px + _sz, _py + _sz, false);
}

draw_set_alpha(1);

if (sprite_exists(dk_idle)) {
    draw_sprite_ext(dk_idle, 0, gui_w * 0.33, gui_h * 0.70, 5.2, 5.2, 0, c_white, 1);
}

if (sprite_exists(mario_idle)) {
    draw_sprite_ext(mario_idle, 0, gui_w * 0.42, gui_h * 0.77, 4.2, 4.2, 0, c_white, 1);
}

end_world_draw_shadow_text(gui_w * 0.18, gui_h * 0.17, "LEVEL CLEAR!", Fontgame_copyright, make_color_rgb(46, 225, 220), 1.15, fa_left);

var reveal = clamp(show_timer / 36, 0, 1);
var panel_x = lerp(gui_w + 120, gui_w * 0.57, reveal);
var top_y = gui_h * 0.34;
var panel_w = gui_w * 0.29;

end_world_draw_sprite_panel(spr_results_panel_star, panel_x, top_y, panel_w, 105);
end_world_draw_shadow_text(panel_x + 24, top_y + 23, "ETOILES", mario_ds, c_white, 0.9, fa_left);

for (var _s = 0; _s < 3; _s++) {
    var _slot_x = panel_x + 88 + _s * 68;
    var _slot_y = top_y + 67;

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(148, 45, 28));
    draw_rectangle(_slot_x - 25, _slot_y - 25, _slot_x + 25, _slot_y + 25, false);
    draw_set_color(make_color_rgb(245, 187, 74));
    draw_rectangle(_slot_x - 21, _slot_y - 21, _slot_x + 21, _slot_y + 21, true);

    if (result_star_flags[_s] == 1) {
        draw_sprite_ext(star_coin, 0, _slot_x, _slot_y, 0.85, 0.85, 0, c_white, 1);
    } else {
        draw_set_alpha(0.45);
        draw_sprite_ext(star_coin, 0, _slot_x, _slot_y, 0.85, 0.85, 0, c_gray, 1);
        draw_set_alpha(1);
    }
}

draw_sprite_ext(spr_results_badge_star, 0, panel_x + panel_w + 38, top_y + 52, 1.12, 1.12, 0, c_white, 1);
draw_sprite_ext(star_coin, 0, panel_x + panel_w + 38, top_y + 52, 1.05, 1.05, 0, c_white, 1);

var bottom_reveal = clamp((show_timer - 42) / 36, 0, 1);
var bottom_x = lerp(gui_w + 140, gui_w * 0.64, bottom_reveal);
var bottom_y = gui_h * 0.62;

end_world_draw_sprite_panel(spr_results_panel_stats, bottom_x, bottom_y, panel_w * 0.78, 118);

draw_set_font(mario_ds);
draw_set_halign(fa_left);
draw_set_valign(fa_middle);

draw_set_color(c_black);
draw_text(bottom_x + 24 + 3, bottom_y + 34 + 3, "PIECES");
draw_set_color(c_white);
draw_text(bottom_x + 24, bottom_y + 34, "PIECES");
draw_sprite_ext(Sprite41, 0, bottom_x + 165, bottom_y + 34, 1.25, 1.25, 0, c_white, 1);
draw_set_color(c_black);
draw_text(bottom_x + 203 + 3, bottom_y + 34 + 3, string(result_coin_count));
draw_set_color(c_yellow);
draw_text(bottom_x + 203, bottom_y + 34, string(result_coin_count));

draw_set_color(c_black);
draw_text(bottom_x + 24 + 3, bottom_y + 82 + 3, "MORTS");
draw_set_color(c_white);
draw_text(bottom_x + 24, bottom_y + 82, "MORTS");
draw_set_color(make_color_rgb(255, 92, 92));
draw_text(bottom_x + 203, bottom_y + 82, string(result_death_count));

draw_sprite_ext(spr_results_badge_coin, 0, bottom_x + panel_w * 0.78 + 37, bottom_y + 60, 1.08, 1.08, 0, c_white, 1);
draw_sprite_ext(Sprite41, 0, bottom_x + panel_w * 0.78 + 37, bottom_y + 60, 1.5, 1.5, 0, c_white, 1);

var prompt_alpha = 0.55 + 0.35 * sin(show_timer * 0.12);
var prompt_bind = variable_global_exists("bind_select") ? global.bind_select : ord("Z");
var prompt_key = end_world_select_key_name(prompt_bind);

if (prompt_bind < 1000 && (os_type == os_switch || scr_gamepad_any_connected())) {
    prompt_key += " / A";
}

draw_set_alpha(prompt_alpha);
end_world_draw_shadow_text(gui_w * 0.5, gui_h - 42, "clic " + prompt_key + " to exit.", mario_ds, c_white, 0.68, fa_center);
draw_set_alpha(1);

if (show_timer < intro_fade_time) {
    draw_set_alpha(1 - show_timer / intro_fade_time);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_w, gui_h, false);
}

if (phase == 1) {
    draw_set_alpha(clamp(phase_timer / fadeout_time, 0, 1));
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_w, gui_h, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
gpu_set_blendmode(bm_normal);
