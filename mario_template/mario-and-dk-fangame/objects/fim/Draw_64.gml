var gui_w = display_get_gui_width();
var gui_h = display_get_gui_height();

if (local_results_active) {
    function fim_local_shadow_text(_x, _y, _text, _font, _color, _scale, _halign) {
        draw_set_font(_font);
        draw_set_halign(_halign);
        draw_set_valign(fa_middle);

        draw_set_color(c_black);
        draw_text_transformed(_x + 5 * _scale, _y + 5 * _scale, _text, _scale, _scale, 0);

        draw_set_color(_color);
        draw_text_transformed(_x, _y, _text, _scale, _scale, 0);
    }

    function fim_local_panel(_x, _y, _w, _h) {
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(126, 61, 26));
        draw_rectangle(_x - 10, _y + 8, _x + _w + 10, _y + _h + 8, false);

        draw_set_color(make_color_rgb(238, 176, 82));
        draw_rectangle(_x, _y, _x + _w, _y + _h, false);

        draw_set_color(make_color_rgb(196, 111, 43));
        draw_rectangle(_x + 7, _y + 7, _x + _w - 7, _y + _h - 7, true);
    }

    function fim_local_select_key_name(_bind) {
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

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(34, 45, 87));
    draw_rectangle(0, 0, gui_w, gui_h, false);

    draw_set_color(c_black);
    draw_rectangle(0, gui_h * 0.74, gui_w, gui_h, false);

    for (var _c = 0; _c < 70; _c++) {
        var _seed = global.end_world_fx_seed + _c * 19.37;
        var _rx = frac(sin(_seed) * 43758.5453);
        var _ry = frac(sin(_seed + 5.31) * 24634.6345);
        var _px = frac(_rx + local_results_show_timer * 0.0012) * gui_w;
        var _py = frac(_ry + local_results_show_timer * 0.0020) * gui_h;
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
    fim_local_shadow_text(gui_w * 0.5, gui_h * 0.16, "LEVEL CLEAR!", Fontgame_copyright, make_color_rgb(46, 225, 220), 1.15, fa_center);

    var _panel_w = 520;
    var _panel_x = gui_w * 0.5 - _panel_w * 0.5;
    var _top_y = gui_h * 0.32;

    fim_local_panel(_panel_x, _top_y, _panel_w, 120);
    fim_local_shadow_text(_panel_x + 28, _top_y + 31, "ETOILES", mario_ds, c_white, 0.9, fa_left);

    var _star_sprite = asset_get_index("star_coin");
    var _star_flags = variable_global_exists("end_world_star_flags") ? global.end_world_star_flags : [0, 0, 0];

    for (var _s = 0; _s < 3; _s++) {
        var _slot_x = _panel_x + 175 + _s * 80;
        var _slot_y = _top_y + 76;

        draw_set_alpha(1);
        draw_set_color(make_color_rgb(148, 45, 28));
        draw_rectangle(_slot_x - 28, _slot_y - 28, _slot_x + 28, _slot_y + 28, false);
        draw_set_color(make_color_rgb(245, 187, 74));
        draw_rectangle(_slot_x - 23, _slot_y - 23, _slot_x + 23, _slot_y + 23, true);

        if (_star_sprite >= 0) {
            var _taken = is_array(_star_flags) && _s < array_length(_star_flags) && _star_flags[_s] == 1;
            draw_set_alpha(_taken ? 1 : 0.45);
            draw_sprite_ext(_star_sprite, 0, _slot_x, _slot_y, 0.9, 0.9, 0, _taken ? c_white : c_gray, 1);
            draw_set_alpha(1);
        }
    }

    var _bottom_y = gui_h * 0.53;
    fim_local_panel(_panel_x, _bottom_y, _panel_w, 145);

    var _coin_count = variable_global_exists("end_world_coin_count") ? global.end_world_coin_count : 0;
    var _death_count = variable_global_exists("end_world_death_count") ? global.end_world_death_count : 0;
    var _coin_sprite = asset_get_index("Sprite41");

    fim_local_shadow_text(_panel_x + 32, _bottom_y + 45, "PIECES", mario_ds, c_white, 0.85, fa_left);
    if (_coin_sprite >= 0) {
        draw_sprite_ext(_coin_sprite, 0, _panel_x + 260, _bottom_y + 45, 1.25, 1.25, 0, c_white, 1);
    }
    fim_local_shadow_text(_panel_x + 320, _bottom_y + 45, string(_coin_count), mario_ds, c_yellow, 0.85, fa_left);

    fim_local_shadow_text(_panel_x + 32, _bottom_y + 100, "MORTS", mario_ds, c_white, 0.85, fa_left);
    fim_local_shadow_text(_panel_x + 320, _bottom_y + 100, string(_death_count), mario_ds, make_color_rgb(255, 92, 92), 0.85, fa_left);

    var _prompt_bind = variable_global_exists("bind_select") ? global.bind_select : ord("Z");
    var _prompt_key = fim_local_select_key_name(_prompt_bind);
    if (_prompt_bind < 1000 && (os_type == os_switch || scr_gamepad_any_connected())) {
        _prompt_key += " / A";
    }

    draw_set_alpha(0.55 + 0.35 * sin(local_results_show_timer * 0.12));
    fim_local_shadow_text(gui_w * 0.5, gui_h - 42, "clic " + _prompt_key + " to exit.", mario_ds, c_white, 0.68, fa_center);
    draw_set_alpha(1);

    if (local_results_show_timer < local_results_intro_fade_time) {
        draw_set_alpha(1 - local_results_show_timer / local_results_intro_fade_time);
        draw_set_color(c_black);
        draw_rectangle(0, 0, gui_w, gui_h, false);
    }

    if (local_results_phase == 1) {
        draw_set_alpha(clamp(local_results_phase_timer / local_results_fadeout_time, 0, 1));
        draw_set_color(c_black);
        draw_rectangle(0, 0, gui_w, gui_h, false);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    exit;
}

if (!activated) exit;

var fade_alpha = clamp(transition_timer / fade_time, 0, 1);

draw_set_alpha(fade_alpha);
draw_set_color(c_black);
draw_rectangle(0, 0, gui_w, gui_h, false);

draw_set_alpha(1);
draw_set_color(c_white);
