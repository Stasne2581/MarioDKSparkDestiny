if (!menu_open && menu_anim <= 0) exit;

gpu_set_ztestenable(false);
gpu_set_zwriteenable(false);
gpu_set_alphatestenable(false);
gpu_set_blendmode(bm_normal);
gpu_set_tex_repeat(false);
gpu_set_tex_filter(false);
shader_reset();

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

if (!variable_instance_exists(id, "menu_gui_camera") || menu_gui_camera == -1) {
    menu_gui_camera = camera_create_view(0, 0, _gw, _gh, 0, noone, -1, -1, -1, -1);
}

camera_set_view_pos(menu_gui_camera, 0, 0);
camera_set_view_size(menu_gui_camera, _gw, _gh);
camera_apply(menu_gui_camera);

var _alpha = clamp(menu_anim, 0, 1);

// Draw blurred background
scr_menu_blur_bg_draw(_alpha);

if (menu_mode == "level_entry") {
    var _panel_w = 520;
    var _panel_h = 400;
    var _panel_x = _gw * 0.5 - _panel_w * 0.5;
    var _panel_y = _gh * 0.5 - _panel_h * 0.5 - 40;

    var _level_display = "";
    var _level_name_display = "";
    var _level_index = -1;

    if (instance_exists(bubble_id) && variable_instance_exists(bubble_id, "level_room")) {
        _level_display = scr_level_display_number(bubble_id.level_room);
        _level_name_display = scr_level_display_name(bubble_id.level_room);

        if (variable_global_exists("level_names")) {
            for (var _i = 0; _i < array_length(global.level_names); _i++) {
                if (string_lower(global.level_names[_i]) == string_lower(bubble_id.level_room)) {
                    _level_index = _i;
                    break;
                }
            }
        }
    }

    if (_level_display == "") _level_display = "?";
    if (_level_name_display == "") _level_name_display = "LEVEL";

    // Panel background with blur effect
    draw_set_alpha(0.75 * _alpha);
    draw_set_color(c_black);
    draw_rectangle(_panel_x - 24, _panel_y - 72, _panel_x + _panel_w + 24, _panel_y + _panel_h + 52, false);

    // Panel border
    draw_set_alpha(0.92 * _alpha);
    draw_set_color(make_color_rgb(40, 80, 60));
    draw_rectangle(_panel_x - 16, _panel_y - 64, _panel_x + _panel_w + 16, _panel_y + _panel_h + 44, false);

    // Inner panel
    draw_set_alpha(0.88 * _alpha);
    draw_set_color(make_color_rgb(30, 60, 45));
    draw_rectangle(_panel_x, _panel_y - 48, _panel_x + _panel_w, _panel_y + _panel_h + 28, false);

    // Level name
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_font(mario_ds);
    draw_set_alpha(_alpha);
    draw_set_color(c_white);
    var _full_name = _level_display + " " + _level_name_display;
    draw_text_transformed(_panel_x + _panel_w * 0.5, _panel_y - 20, _full_name, 1.0, 1.0, 0);

    // Star coins display
    if (_level_index >= 0) {
        var _star_y = _panel_y + 30;
        var _star_size = 44;
        var _star_gap = 50;
        var _star_start_x = _panel_x + _panel_w * 0.5 - (_star_size * 3 + _star_gap * 2) * 0.5;
        for (var _si = 0; _si < 3; _si++) {
            var _sx = _star_start_x + _si * (_star_size + _star_gap);
            var _collected = variable_global_exists("level_stars")
                && _level_index < array_length(global.level_stars)
                && is_array(global.level_stars[_level_index])
                && _si < array_length(global.level_stars[_level_index])
                && global.level_stars[_level_index][_si] > 0;

            var _spr = _collected ? asset_get_index("star_coin") : asset_get_index("empty_star_coin");
            if (_spr != -1) {
                draw_sprite_ext(_spr, 0, _sx, _star_y, 1.6, 1.6, 0, c_white, _alpha * (_collected ? 1 : 0.4));
            }
        }
    }

    // Buttons
    var _button_w = 360;
    var _button_h = 68;
    var _button_y = _panel_y + 120;
    var _spacing = 100;

    for (var _i = 0; _i < 2; _i++) {
        var _bx = _panel_x + _panel_w * 0.5 - _button_w * 0.5;
        var _by = _button_y + _i * _spacing;
        var _sel = _i == menu_index;
        var _entry_p = clamp(menu_anim * 1.5 - _i * 0.12, 0, 1);
        var _pop = 1 + sin(_entry_p * 3.14159) * (1 - _entry_p) * 0.06;

        // Button background
        draw_set_alpha((_sel ? 0.85 : 0.5) * _alpha * _entry_p);
        draw_set_color(c_black);
        draw_roundrect(_bx, _by, _bx + _button_w * _pop, _by + _button_h, false);

        // Button border
        draw_set_alpha((_sel ? 0.92 : 0.65) * _alpha * _entry_p);
        draw_set_color(_sel ? make_color_rgb(255, 232, 52) : make_color_rgb(120, 140, 130));
        draw_roundrect(_bx + 2, _by + 2, _bx + _button_w * _pop - 2, _by + _button_h - 2, true);

        // Button text
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_font(mario_ds);
        draw_set_alpha(_alpha * _entry_p);
        draw_set_color(_sel ? make_color_rgb(255, 232, 52) : c_white);

        var _btn_label = _i == 0 ? "START LEVEL" : "GO BACK";
        draw_text_transformed(_bx + _button_w * _pop * 0.5, _by + _button_h * 0.5, _btn_label, 0.65, 0.65, 0);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);

    gpu_set_alphatestenable(true);
    gpu_set_zwriteenable(true);
    gpu_set_ztestenable(true);
    exit;
}

if (menu_state == "options" || menu_state == "options_exit") {
    scr_options_menu_draw(_alpha, scr_tr("OPTION", "OPTION"), "level");
} else if (menu_state == "controls" || menu_state == "controls_exit") {
    scr_controls_menu_draw(_alpha, scr_tr("REBIND", "REBIND"), "level");
} else {
    var _panel_w = 825;
    var _panel_h = _gh;
    var _panel_x = -74;
    var _panel_y = 0;
    var _button_w = variable_instance_exists(id, "menu_button_w") ? menu_button_w : 570;
    var _button_h = variable_instance_exists(id, "menu_button_h") ? menu_button_h : 102;

    if (menu_panel_sprite != -1) {
        draw_set_alpha(0.78 * _alpha);
        draw_sprite_stretched(menu_panel_sprite, 0, _panel_x, _panel_y, _panel_w, _panel_h);
    } else {
        draw_set_color(c_black);
        draw_set_alpha(0.58 * _alpha);
        draw_rectangle(_panel_x, _panel_y, _panel_x + _panel_w, _panel_y + _panel_h, false);
    }

    draw_set_font(mario_ds);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_alpha(0.96 * _alpha);
    draw_set_color(c_white);
    draw_text_transformed(92, 82, scr_tr("PAUSE", "PAUSE"), 1.05, 1.05, 0);

    for (var _i = 0; _i < array_length(menu_buttons); _i++) {
        var _btn = menu_buttons[_i];
        var _selected = _i == menu_index;
        var _entry_p = clamp(menu_anim * 1.3 - _i * 0.08, 0, 1);
        var _entry_pop = 1 + sin(_entry_p * 3.14159) * (1 - _entry_p) * 0.075;
        var _selected_pop = _selected ? 1 + 0.025 * sin(menu_timer * 0.16) : 1;
        var _draw_w = _button_w * _entry_pop * _selected_pop;
        var _draw_h = _button_h * _entry_pop * _selected_pop;
        var _draw_x = _btn.x - (_draw_w - _button_w) * 0.5;
        var _draw_y = _btn.y - _draw_h * 0.5;
        var _row_alpha = _alpha * _entry_p;

        // Plain dark rounded panel (no button sprites)
        draw_set_color(c_black);
        draw_set_alpha((_selected ? 0.72 : 0.45) * _row_alpha);
        draw_roundrect(_draw_x, _draw_y, _draw_x + _draw_w, _draw_y + _draw_h, false);

        // Selected border glow
        if (_selected) {
            draw_set_color(make_color_rgb(255, 232, 52));
            draw_set_alpha(0.6 * _row_alpha);
            draw_roundrect(_draw_x + 2, _draw_y + 2, _draw_x + _draw_w - 2, _draw_y + _draw_h - 2, true);
        }

        draw_set_font(mario_ds);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_alpha(_row_alpha);

        var _label = _btn.label;
        switch (_i) {
            case 0: _label = scr_tr("CONTINUER", "RESUME"); break;
            case 1: _label = scr_tr("OPTIONS", "OPTION"); break;
            case 2: _label = scr_tr("REBIND", "REBIND"); break;
            case 3: _label = scr_tr("RETOUR AU TITRE", "RETURN TO TITLE"); break;
        }

        var _label_scale = (_i == 3) ? 0.60 : 0.78;
        _label_scale *= _entry_pop * (_selected ? 1.03 : 1);
        var _label_y = _btn.y - 2;
        var _label_col = _selected ? make_color_rgb(255, 232, 52) : c_white;

        draw_set_color(c_black);
        draw_text_transformed(_btn.x + _button_w * 0.5 + 3, _label_y + 3, _label, _label_scale, _label_scale, 0);
        draw_text_transformed(_btn.x + _button_w * 0.5 - 2, _label_y + 2, _label, _label_scale, _label_scale, 0);
        draw_set_color(_label_col);
        draw_text_transformed(_btn.x + _button_w * 0.5, _label_y, _label, _label_scale, _label_scale, 0);
    }

    if (!slide_in_progress) {
        var _ind_x = indicator_x + 5 * sin(menu_timer * 0.18);
        var _ind_y = indicator_y;

        if (menu_indicator_sprite != -1) {
            draw_set_alpha(_alpha);
            draw_sprite_ext(menu_indicator_sprite, 0, _ind_x, _ind_y, 3.0, 3.0, 0, c_white, _alpha);
        } else {
            draw_set_color(c_yellow);
            draw_circle(_ind_x, _ind_y, 10, false);
        }
    }
}

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

gpu_set_alphatestenable(true);
gpu_set_zwriteenable(true);
gpu_set_ztestenable(true);
