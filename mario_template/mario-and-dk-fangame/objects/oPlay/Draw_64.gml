if (!variable_global_exists("start_menu_active") || !global.start_menu_active) exit;

gpu_set_ztestenable(false);
gpu_set_zwriteenable(false);
gpu_set_alphatestenable(false);
gpu_set_blendmode(bm_normal);
gpu_set_tex_repeat(false);
gpu_set_tex_filter(false);
shader_reset();

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _transitioning = variable_instance_exists(id, "menu_transitioning") && menu_transitioning;
var _exit_progress = _transitioning ? clamp(menu_transition_timer / max(1, menu_transition_duration), 0, 1) : 0;
var _exit_ease = _exit_progress * _exit_progress * (3 - 2 * _exit_progress);
var _screen_progress = variable_instance_exists(id, "menu_screen_anim") ? clamp(menu_screen_anim, 0, 1) : 1;
var _screen_ease = _screen_progress * _screen_progress * (3 - 2 * _screen_progress);
var _screen_dir = variable_instance_exists(id, "menu_screen_direction") ? menu_screen_direction : 1;
var _intro_flash = variable_instance_exists(id, "menu_intro_flash") && menu_intro_flash;
var _intro_timer = variable_instance_exists(id, "menu_intro_timer") ? menu_intro_timer : 999999;
var _white_duration = variable_instance_exists(id, "menu_intro_white_duration") ? menu_intro_white_duration : 42;
var _menu_fade_duration = variable_instance_exists(id, "menu_intro_menu_fade_duration") ? menu_intro_menu_fade_duration : 56;
var _entry_duration = variable_instance_exists(id, "menu_intro_entry_duration") ? menu_intro_entry_duration : 70;
var _menu_fade_progress = _intro_flash ? clamp((_intro_timer - _white_duration * 0.45) / max(1, _menu_fade_duration), 0, 1) : 1;
var _menu_fade_ease = _menu_fade_progress * _menu_fade_progress * (3 - 2 * _menu_fade_progress);
var _entry_progress = _intro_flash ? clamp((_intro_timer - _white_duration * 0.25) / max(1, _entry_duration), 0, 1) : clamp(menu_timer / max(1, _entry_duration), 0, 1);
var _entry_ease = _entry_progress * _entry_progress * (3 - 2 * _entry_progress);
menu_draw_alpha = (1 - _exit_ease) * _menu_fade_ease;
menu_buttons_alpha = menu_draw_alpha * _screen_ease;
menu_logo_alpha = menu_draw_alpha * _entry_ease;
var _intro = min(1, menu_timer / 45);
var _ease = _intro * _intro * (3 - 2 * _intro);
var _slide = -90 * (1 - _ease) - 360 * _exit_ease;
var _screen_slide = _screen_dir * 82 * (1 - _screen_ease);
var _title_logo_slide = 520 * (1 - _entry_ease);
var _menu_x = 100 + _slide;
var _panel_w = _gw * 0.45;
var _logo_x = _gw - 205;
var _logo_y = 160;
var _is_splash_menu = variable_instance_exists(id, "menu_splash") && menu_state == menu_splash;

if (!variable_instance_exists(id, "menu_gui_camera") || menu_gui_camera == -1) {
    menu_gui_camera = camera_create_view(0, 0, _gw, _gh, 0, noone, -1, -1, -1, -1);
}

camera_set_view_pos(menu_gui_camera, 0, 0);
camera_set_view_size(menu_gui_camera, _gw, _gh);
camera_apply(menu_gui_camera);

draw_set_font(mario_u);
draw_set_alpha(1);
draw_set_color(c_white);

function _menu_text_gui(_x, _y, _txt, _scale, _col, _align) {
    _scale *= 1.3;
    draw_set_font(mario_u);
    draw_set_alpha(menu_buttons_alpha);
    draw_set_halign(_align);
    draw_set_valign(fa_middle);
    // Black outline (pixel-art style)
    draw_set_color(c_black);
    draw_text_transformed(_x + 2, _y + 2, _txt, _scale, _scale, 0);
    draw_text_transformed(_x - 1, _y + 1, _txt, _scale, _scale, 0);
    draw_text_transformed(_x + 1, _y - 1, _txt, _scale, _scale, 0);
    draw_text_transformed(_x - 1, _y - 1, _txt, _scale, _scale, 0);
    // Main text
    draw_set_color(_col);
    draw_text_transformed(_x, _y, _txt, _scale, _scale, 0);
}

function _menu_ease_out_back(_p) {
    _p = clamp(_p, 0, 1);
    var _c1 = 1.72;
    var _c3 = _c1 + 1;
    return 1 + _c3 * power(_p - 1, 3) + _c1 * power(_p - 1, 2);
}

function _menu_screen_item_progress(_idx, _progress) {
    return clamp(_progress * 1.34 - _idx * 0.09, 0, 1);
}

function _menu_screen_item_x(_base_x, _idx, _progress, _direction) {
    var _p = _menu_screen_item_progress(_idx, _progress);
    return _base_x + _direction * 540 * (1 - _menu_ease_out_back(_p));
}

function _menu_screen_item_pop(_idx, _progress) {
    var _p = _menu_screen_item_progress(_idx, _progress);
    return 1 + sin(_p * 3.14159) * (1 - _p) * 0.055;
}

function _menu_selected_text_color() {
    var _pulse = 0.5 + 0.5 * sin(menu_timer * 0.032);
    return merge_color(make_color_rgb(255, 226, 0), c_white, 0.12 + 0.2 * _pulse);
}

function _menu_selected_text_offset(_amount) {
    return round(sin(menu_timer * 0.078) * _amount);
}

function _menu_arrow_gui(_x, _y, _scale) {
    if (variable_instance_exists(id, "menu_arrow_sprite") && menu_arrow_sprite != -1) {
        draw_set_alpha(menu_buttons_alpha);
        draw_sprite_ext(menu_arrow_sprite, 0, _x, _y, _scale, _scale, 0, c_white, menu_buttons_alpha);
        return;
    }

    draw_set_alpha(menu_buttons_alpha);
    draw_set_color(c_black);
    draw_triangle(_x - 34 * _scale + 4, _y - 22 * _scale + 4, _x - 34 * _scale + 4, _y + 22 * _scale + 4, _x + 4, _y + 4, false);
    draw_set_color(make_color_rgb(255, 236, 42));
    draw_triangle(_x - 34 * _scale, _y - 22 * _scale, _x - 34 * _scale, _y + 22 * _scale, _x, _y, false);
    draw_set_color(c_black);
    draw_triangle(_x - 34 * _scale, _y - 22 * _scale, _x - 34 * _scale, _y + 22 * _scale, _x, _y, true);
}

function _menu_logo_gui(_x, _y, _scale) {
    if (menu_logo_sprite != -1) {
        draw_sprite_ext(menu_logo_sprite, 0, _x, _y + 50, 1.5, 1.5, 0, c_white, menu_logo_alpha);
    } else {
        draw_set_alpha(menu_logo_alpha);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_white);
        draw_text_transformed(_x, _y, "SUPER MARIO RAINBOW STARS", 0.75, 0.75, 0);
    }
}

function _menu_button_gui(_x, _y, _w, _h, _selected) {
    var _sprite = _selected ? menu_button_selected_sprite : menu_button_sprite;

    draw_set_color(c_black);
    draw_set_alpha((_selected ? 0.84 : 0.72) * menu_buttons_alpha);
    draw_rectangle(_x + 8, _y - _h * 0.5 + 7, _x + _w - 8, _y + _h * 0.5 - 7, false);

    if (_sprite != -1) {
        draw_set_alpha(_selected ? menu_buttons_alpha : menu_buttons_alpha * 0.74);
        draw_sprite_stretched(_sprite, 0, _x, _y - _h * 0.5, _w, _h);
        draw_set_alpha(menu_buttons_alpha);
    } else {
        draw_set_color(c_black);
        draw_set_alpha((_selected ? 0.42 : 0.24) * menu_buttons_alpha);
        draw_rectangle(_x, _y - _h * 0.5, _x + _w, _y + _h * 0.5, false);
        draw_set_alpha(menu_buttons_alpha);
    }
}

function _menu_square_button_gui(_x, _y, _w, _h, _selected) {
    var _sprite = asset_get_index("btn_example");

    if (_sprite != -1) {
        draw_set_alpha((_selected ? 0.95 : 0.78) * menu_buttons_alpha);
        draw_sprite_stretched(_sprite, 0, _x, _y - _h * 0.5, _w, _h);
        draw_set_alpha(menu_buttons_alpha);
        return;
    }

    draw_set_color(c_black);
    draw_set_alpha((_selected ? 0.54 : 0.34) * menu_buttons_alpha);
    draw_rectangle(_x, _y - _h * 0.5, _x + _w, _y + _h * 0.5, false);
    draw_set_alpha(menu_buttons_alpha);
}

function _menu_select_glow_gui(_x, _y, _w, _scale) {
    var _pulse = 0.5 + 0.5 * sin(menu_timer * 0.08);

    if (variable_instance_exists(id, "menu_button_selected_sprite")
        && menu_button_selected_sprite != -1
        && menu_button_selected_sprite != menu_button_sprite) {
        draw_set_alpha((0.68 + 0.18 * _pulse) * menu_buttons_alpha);
        draw_sprite_stretched(menu_button_selected_sprite, 0, _x - 22, _y - 40 * _scale, _w + 52, 82 * _scale);
        draw_set_alpha(menu_buttons_alpha);
    }
}

function _menu_item_y_gui(_idx) {
    if (variable_instance_exists(id, "menu_splash") && menu_state == menu_splash) {
        return 610;
    }

    if (menu_state == menu_title) {
        return 286 + _idx * 124;
    }

    if (menu_state == menu_mode) {
        return 278 + _idx * 125;
    }

    if (menu_state == menu_players) {
        return 300 + _idx * 130;
    }

    if (menu_state == menu_files) {
        if (_idx < 3) return 250 + _idx * 125;
        if (_idx < 5) return 650;
        return 720;
    }

    if (menu_state == menu_options) {
        return 330 + _idx * 125;
    }

    if (variable_instance_exists(id, "menu_coop_join") && menu_state == menu_coop_join) {
        return 640;
    }

    if (variable_instance_exists(id, "menu_online_lobby") && menu_state == menu_online_lobby) {
        return 240 + _idx * 76;
    }

    return 475;
}

function _menu_splash_label(_idx) {
    switch (_idx) {
        case 0: return "START";
    }

    return "";
}

function _menu_title_label(_idx) {
    switch (_idx) {
        case 0: return scr_tr("COMMENCER", "Start Game");
        case 1: return scr_tr("OPTIONS", "Options");
        case 2: return scr_tr("REBIND", "Rebind");
        case 3: return scr_tr("QUITTER", "Exit Game");
    }

    return "";
}

function _menu_mode_label(_idx) {
    switch (_idx) {
        case 0: return scr_tr("HISTOIRE", "STORY");
        case 1: return scr_tr("VERSUS", "VERSUS");
        case 2: return scr_tr("OPTIONS", "OPTIONS");
        case 3: return scr_tr("RETOUR", "BACK");
    }

    return "";
}

function _menu_player_label(_idx) {
    switch (_idx) {
        case 0: return scr_tr("SOLO", "SOLO");
        case 1: return scr_tr("COOP", "COOP");
        case 2: return scr_tr("ONLINE", "ONLINE");
        case 3: return scr_tr("RETOUR", "BACK");
    }

    return "";
}

function _menu_online_label(_idx) {
    scr_online_ensure();

    switch (_idx) {
        case 0: return scr_tr("CREER LOBBY", "HOST LOBBY");
        case 1: return scr_tr("REJOINDRE", "JOIN");
        case 2: return (menu_online_edit_ip ? "> IP: " + string(keyboard_string) : "IP: " + scr_online_endpoint_text());
        case 3:
            var _char_name = (global.online_local_character == "dk") ? "DK" : "MARIO";
            return scr_tr("PERSO: ", "CHAR: ") + _char_name;
        case 4:
            if (!global.online_connected) return scr_tr("PRET", "READY");
            return global.online_local_ready ? scr_tr("PAS PRET", "UNREADY") : scr_tr("PRET", "READY");
        case 5: return scr_tr("RETOUR", "BACK");
    }

    return "";
}

function _menu_options_label(_idx) {
    switch (_idx) {
        case 0: return scr_tr("OPTIONS", "OPTIONS");
        case 1: return scr_tr("REBIND", "REBIND");
        case 2: return scr_tr("RETOUR", "BACK");
    }

    return "";
}

function _menu_indicator_y_gui(_target_y) {
    if (!variable_instance_exists(id, "menu_indicator_state")
        || !variable_instance_exists(id, "menu_indicator_anim")
        || !variable_instance_exists(id, "menu_indicator_from_y")
        || !variable_instance_exists(id, "menu_indicator_to_y")
        || menu_indicator_state != menu_state
        || menu_indicator_anim >= 1) {
        return _target_y;
    }

    var _p = clamp(menu_indicator_anim, 0, 1);
    var _ease_y = 1 - power(1 - _p, 3);
    var _direction = variable_instance_exists(id, "menu_indicator_direction") ? menu_indicator_direction : 0;
    var _kick = sin(_p * 3.14159) * 3 * _direction;

    return lerp(menu_indicator_from_y, menu_indicator_to_y, _ease_y) + _kick;
}

draw_set_color(c_black);
draw_set_alpha((_is_splash_menu ? 0.08 : 0.24) * menu_draw_alpha);

// Draw blurred background for menus
if (!_is_splash_menu) {
    scr_menu_blur_bg_draw(menu_draw_alpha);
} else {
    draw_rectangle(0, 0, _gw, _gh, false);
}

if (!_is_splash_menu) {
    if (variable_instance_exists(id, "menu_panel_sprite") && menu_panel_sprite != -1) {
        draw_set_alpha(menu_draw_alpha * 0.68);
        draw_sprite_stretched(menu_panel_sprite, 0, 0 + _slide * 0.28, 0, _panel_w + 112, _gh);
    } else {
        draw_set_alpha(0.48 * menu_draw_alpha);
        draw_rectangle(0, 0, _panel_w + 42 * _ease, _gh, false);
    }

    if (variable_instance_exists(id, "menu_accent_sprite") && menu_accent_sprite != -1) {
        draw_set_alpha((0.72 + 0.08 * sin(menu_timer * 0.035)) * menu_draw_alpha);
        draw_sprite_stretched(menu_accent_sprite, 0, _panel_w - 70 + _slide * 0.18, 0, 160, _gh);
    } else {
        draw_set_color(make_color_rgb(255, 232, 60));
        draw_set_alpha((0.16 + 0.04 * sin(menu_timer * 0.035)) * menu_draw_alpha);
        draw_triangle(_panel_w - 46, 0, _panel_w + 58, 0, _panel_w - 18, _gh, false);
        draw_set_color(c_white);
        draw_set_alpha(0.11 * menu_draw_alpha);
        draw_rectangle(0, 96 + 10 * sin(menu_timer * 0.04), _panel_w, 104 + 10 * sin(menu_timer * 0.04), false);
        draw_rectangle(0, _gh - 126 + 8 * cos(menu_timer * 0.05), _panel_w, _gh - 118 + 8 * cos(menu_timer * 0.05), false);
    }
}

draw_set_alpha(menu_draw_alpha);

var _content_x = _menu_x + _screen_slide;
var _logo_scale = 1.16;

if (_is_splash_menu) {
    var _splash_float = round(sin(menu_timer * 0.045) * 8);
    var _splash_button_float = round(sin(menu_timer * 0.064) * 8);
    var _splash_logo_entry = _menu_ease_out_back(clamp(menu_timer / 54, 0, 1));
    var _splash_logo_pop = sin(clamp(menu_timer / 54, 0, 1) * 3.14159) * 0.14;
    var _splash_logo_scale = 1.68 * (0.72 + 0.28 * _splash_logo_entry) + _splash_logo_pop;
    var _splash_logo_x = _gw * 0.5 + _title_logo_slide * 0.16;
    var _splash_logo_y = 214 + _splash_float - 260 * (1 - _splash_logo_entry);
    _menu_logo_gui(_splash_logo_x, _splash_logo_y, _splash_logo_scale);

    var _splash_h = 104;
    var _splash_y = 610;
    draw_set_color(c_black);
    draw_set_alpha(0.48 * menu_buttons_alpha);
    draw_rectangle(0, _splash_y - _splash_h * 0.5, _gw, _splash_y + _splash_h * 0.5, false);

    for (var _s = 0; _s < 1; _s++) {
        var _splash_entry_progress = clamp((menu_timer - 10) / 36, 0, 1);
        if (_intro_flash) {
            _splash_entry_progress = clamp((_intro_timer - _white_duration * 0.2) / 36, 0, 1);
        }

        var _splash_entry_ease = _menu_ease_out_back(_splash_entry_progress);
        var _sy = _splash_y + _splash_button_float;
        var _selected = menu_index == _s;
        var _draw_y = _sy + 120 * (1 - _splash_entry_ease);
        var _label_scale = 2.08 * (1 + sin(_splash_entry_progress * 3.14159) * (1 - _splash_entry_progress) * 0.035);
        var _label_color = make_color_rgb(255, 226, 0);

        if (_selected) {
            _draw_y = lerp(_draw_y, _sy, _splash_entry_progress);
        }

        _menu_text_gui(_gw * 0.5, _draw_y, _menu_splash_label(_s), _label_scale, _label_color, fa_center);
    }

    draw_set_font(mario_u);
    draw_set_halign(fa_left);
    draw_set_valign(fa_bottom);
    draw_set_alpha(0.7 * menu_draw_alpha);
    draw_set_color(c_black);
    draw_text_transformed(26, _gh - 16, "DEMO 2", 0.55, 0.55, 0);
    draw_text_transformed(26, _gh, "v1.1.1", 0.45, 0.45, 0);
    draw_set_color(make_color_rgb(200, 220, 255));
    draw_text_transformed(24, _gh - 18, "DEMO 2", 0.55, 0.55, 0);
    draw_text_transformed(24, _gh - 2, "v1.1.1", 0.45, 0.45, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
} else if (menu_state == menu_title) {
    var _title_logo_entry = _menu_ease_out_back(clamp(menu_timer / 48, 0, 1));
    var _title_logo_pop = sin(clamp(menu_timer / 48, 0, 1) * 3.14159) * 0.1;
    _menu_logo_gui(_logo_x + _title_logo_slide * 0.7, _logo_y - 170 * (1 - _title_logo_entry), 1.24 + _title_logo_pop);

    for (var _t = 0; _t < 4; _t++) {
        var _title_x = _menu_screen_item_x(_content_x + 48, _t, _screen_progress, _screen_dir);
        var _title_pop = _menu_screen_item_pop(_t, _screen_progress);
        var _title_progress = _menu_screen_item_progress(_t, _screen_progress);
        var _title_panel_ease = _menu_ease_out_back(_title_progress);
        var _ty = 286 + _t * 124;
        var _tcol = (menu_index == _t) ? _menu_selected_text_color() : c_white;
        var _tx = _title_x + 58 + ((menu_index == _t) ? _menu_selected_text_offset(9) : 0);
        if (menu_index == _t) {
            var _indicator_ty = _menu_indicator_y_gui(_ty);
            var _select_panel_w = 690 * clamp(_title_panel_ease, 0, 1);
            var _panel_h = 110 + sin(_title_progress * 3.14159) * 14;
            draw_set_color(c_black);
            draw_set_alpha((0.18 + 0.36 * clamp(_title_panel_ease, 0, 1)) * menu_buttons_alpha);
            draw_rectangle(_title_x - 26, _indicator_ty - _panel_h * 0.5, _title_x - 26 + _select_panel_w, _indicator_ty + _panel_h * 0.5, false);
        }
        _menu_text_gui(_tx, _ty, _menu_title_label(_t), 1.8 * _title_pop, _tcol, fa_left);
    }
} else {
    _menu_logo_gui(_logo_x, _logo_y, _logo_scale);

    if (menu_state == menu_mode) {
        for (var _m = 0; _m < array_length(mode_items); _m++) {
            var _mx = _menu_screen_item_x(_content_x + 48, _m, _screen_progress, _screen_dir);
            var _mpop = _menu_screen_item_pop(_m, _screen_progress);
            var _m_progress = _menu_screen_item_progress(_m, _screen_progress);
            var _m_panel_ease = _menu_ease_out_back(_m_progress);
            var _my = 278 + _m * 125;
            var _mcol = (menu_index == _m) ? _menu_selected_text_color() : c_white;
            if (menu_index == _m) {
                var _indicator_my = _menu_indicator_y_gui(_my);
                draw_set_color(c_black);
                draw_set_alpha((0.18 + 0.36 * clamp(_m_panel_ease, 0, 1)) * menu_buttons_alpha);
                draw_rectangle(_mx - 26, _indicator_my - 55, _mx - 26 + 640 * clamp(_m_panel_ease, 0, 1), _indicator_my + 55, false);
            }
            _menu_text_gui(_mx + 58 + ((menu_index == _m) ? _menu_selected_text_offset(8) : 0), _my, _menu_mode_label(_m), 1.66 * _mpop, _mcol, fa_left);
        }
    } else if (menu_state == menu_players) {
        for (var _p = 0; _p < array_length(player_items); _p++) {
            var _px = _menu_screen_item_x(_content_x + 48, _p, _screen_progress, _screen_dir);
            var _ppop = _menu_screen_item_pop(_p, _screen_progress);
            var _p_progress = _menu_screen_item_progress(_p, _screen_progress);
            var _p_panel_ease = _menu_ease_out_back(_p_progress);
            var _py = 300 + _p * 130;
            var _pcol = (menu_index == _p) ? _menu_selected_text_color() : c_white;
            if (menu_index == _p) {
                var _indicator_py = _menu_indicator_y_gui(_py);
                draw_set_color(c_black);
                draw_set_alpha((0.18 + 0.36 * clamp(_p_panel_ease, 0, 1)) * menu_buttons_alpha);
                draw_rectangle(_px - 26, _indicator_py - 56, _px - 26 + 640 * clamp(_p_panel_ease, 0, 1), _indicator_py + 56, false);
            }
            _menu_text_gui(_px + 58 + ((menu_index == _p) ? _menu_selected_text_offset(8) : 0), _py, _menu_player_label(_p), 1.68 * _ppop, _pcol, fa_left);
        }
    } else if (variable_instance_exists(id, "menu_coop_join") && menu_state == menu_coop_join) {
        var _modal_progress = _menu_screen_item_progress(0, _screen_progress);
        var _modal_ease = _menu_ease_out_back(_modal_progress);
        var _modal_w = 650;
        var _modal_h = 520;
        var _modal_x = _content_x + 12 - 520 * (1 - _modal_ease);
        var _modal_y = 142;
        var _slot_w = 240;
        var _slot_h = 250;
        var _slot_y = _modal_y + 190;
        var _mario_x = _modal_x + 70;
        var _dk_x = _modal_x + _modal_w - 70 - _slot_w;

        _menu_square_button_gui(_modal_x, _modal_y + _modal_h * 0.5, _modal_w, _modal_h, true);

        _menu_text_gui(_modal_x + _modal_w * 0.5, _modal_y + 58, scr_tr("COOPERATION", "COOP"), 0.76, c_white, fa_center);
        _menu_text_gui(_mario_x + _slot_w * 0.5, _modal_y + 120, "MARIO", 0.58, c_white, fa_center);
        _menu_text_gui(_dk_x + _slot_w * 0.5, _modal_y + 120, "DONKEY KONG", 0.48, c_white, fa_center);

        draw_set_color(c_white);
        draw_set_alpha(0.18 * menu_buttons_alpha);
        draw_roundrect(_mario_x - 12, _slot_y - _slot_h * 0.5 - 12, _mario_x + _slot_w + 12, _slot_y + _slot_h * 0.5 + 12, false);
        draw_roundrect(_dk_x - 12, _slot_y - _slot_h * 0.5 - 12, _dk_x + _slot_w + 12, _slot_y + _slot_h * 0.5 + 12, false);
        draw_set_alpha(0.78 * menu_buttons_alpha);
        draw_roundrect(_mario_x, _slot_y - _slot_h * 0.5, _mario_x + _slot_w, _slot_y + _slot_h * 0.5, false);
        draw_roundrect(_dk_x, _slot_y - _slot_h * 0.5, _dk_x + _slot_w, _slot_y + _slot_h * 0.5, false);

        var _mario_slide = 1 - power(1 - clamp(menu_coop_mario_anim, 0, 1), 3);
        var _dk_slide = 1 - power(1 - clamp(menu_coop_dk_anim, 0, 1), 3);
        var _mario_draw_y = _slot_y + _slot_h * 0.85 - _slot_h * 0.32 * _mario_slide;
        var _dk_draw_y = _slot_y + _slot_h * 0.86 - _slot_h * 0.34 * _dk_slide;

        if (menu_coop_mario_joined && sprite_exists(mario_idle)) {
            draw_sprite_ext(mario_idle, 0, _mario_x + _slot_w * 0.5, _mario_draw_y, 3.2, 3.2, 0, c_white, menu_buttons_alpha);
        } else {
            _menu_text_gui(_mario_x + _slot_w * 0.5, _slot_y, "?", 1.35, make_color_rgb(40, 56, 78), fa_center);
        }

        if (menu_coop_dk_joined && sprite_exists(dk_idle)) {
            draw_sprite_ext(dk_idle, 0, _dk_x + _slot_w * 0.5, _dk_draw_y, 3.0, 3.0, 0, c_white, menu_buttons_alpha);
        } else {
            _menu_text_gui(_dk_x + _slot_w * 0.5, _slot_y, "?", 1.35, make_color_rgb(40, 56, 78), fa_center);
        }

        var _press_text = (menu_coop_mario_joined && !menu_coop_dk_joined)
            ? scr_tr("JOUEUR 2: PRESS Q/A", "PLAYER 2: PRESS Q/A")
            : scr_tr("PRESS Z/A", "PRESS Z/A");
        _menu_text_gui(_modal_x + _modal_w * 0.5, _modal_y + 392, _press_text, 0.52, make_color_rgb(210, 225, 255), fa_center);

        if (menu_coop_mario_joined && menu_coop_dk_joined) {
            var _ready_pop = 1 + 0.035 * sin(menu_coop_ready_pulse * 0.16);
            var _ready_x = _modal_x + _modal_w * 0.5 - 150 * _ready_pop;
            var _ready_y = _modal_y + 462;
            _menu_square_button_gui(_ready_x, _ready_y, 300 * _ready_pop, 78 * _ready_pop, true);
            _menu_arrow_gui(_ready_x - 16 + 3 * sin(menu_timer * 0.1), _ready_y, 0.8);
            _menu_text_gui(_ready_x + 150 * _ready_pop, _ready_y, scr_tr("C'EST PARTI !", "LET'S GO !"), 0.58 * _ready_pop, make_color_rgb(255, 232, 60), fa_center);
        }
    } else if (variable_instance_exists(id, "menu_online_lobby") && menu_state == menu_online_lobby) {
        scr_online_ensure();

        var _online_progress = _menu_screen_item_progress(0, _screen_progress);
        var _online_ease = _menu_ease_out_back(_online_progress);
        var _online_panel_w = 620;
        var _online_panel_h = 580;
        var _online_x = _content_x + 12 - 520 * (1 - _online_ease);
        var _online_y = 116;

        _menu_square_button_gui(_online_x, _online_y + _online_panel_h * 0.5, _online_panel_w, _online_panel_h, true);
        _menu_text_gui(_online_x + _online_panel_w * 0.5, _online_y + 58, scr_tr("LOBBY ONLINE", "ONLINE LOBBY"), 0.72, c_white, fa_center);

        var _role_text = scr_tr("ROLE: ", "ROLE: ") + string_upper(string(global.online_role));
        _menu_text_gui(_online_x + 70, _online_y + 100, _role_text, 0.42, make_color_rgb(210, 225, 255), fa_left);
        _menu_text_gui(_online_x + 70, _online_y + 132, string(global.online_status), 0.42, make_color_rgb(255, 232, 60), fa_left);

        var _ready_text = scr_tr("TOI: ", "YOU: ") + (global.online_local_ready ? scr_tr("PRET", "READY") : scr_tr("PAS PRET", "NOT READY"))
            + "  |  " + scr_tr("AUTRE: ", "OTHER: ") + (global.online_peer_ready ? scr_tr("PRET", "READY") : scr_tr("PAS PRET", "NOT READY"));
        _menu_text_gui(_online_x + 70, _online_y + 164, _ready_text, 0.38, c_white, fa_left);

        var _char_text = scr_tr("TOI: ", "YOU: ") + string_upper(string(global.online_local_character))
            + "  |  " + scr_tr("AUTRE: ", "OTHER: ") + string_upper(string(global.online_peer_character));
        _menu_text_gui(_online_x + 70, _online_y + 194, _char_text, 0.36, make_color_rgb(210, 225, 255), fa_left);

        for (var _on = 0; _on < 6; _on++) {
            var _on_x = _menu_screen_item_x(_online_x + 24, _on, _screen_progress, _screen_dir);
            var _on_pop = _menu_screen_item_pop(_on, _screen_progress);
            var _on_y = 240 + _on * 76;
            var _on_selected = menu_index == _on;
            var _on_col = _on_selected ? make_color_rgb(255, 232, 60) : c_white;

            _menu_button_gui(_on_x + 48, _on_y, 520 * _on_pop, 78 * _on_pop, _on_selected);

            if (_on_selected) {
                var _indicator_on_y = _menu_indicator_y_gui(_on_y);
                _menu_select_glow_gui(_on_x + 68, _indicator_on_y, 440, 0.9 * _on_pop);
                _menu_arrow_gui(_on_x + 38 + 3 * sin(menu_timer * 0.1), _indicator_on_y, 0.88 * _on_pop);
            }

            var _label_scale = (_on == 2) ? 0.46 : 0.72;
            _menu_text_gui(_on_x + 92, _on_y, _menu_online_label(_on), _label_scale * _on_pop, _on_col, fa_left);
        }

        if (global.online_waiting_for_host_save) {
            _menu_text_gui(_online_x + _online_panel_w * 0.5, _online_y + _online_panel_h - 38, scr_tr("LE HOST CHOISIT LA SAVE...", "HOST IS CHOOSING SAVE..."), 0.42, make_color_rgb(90, 230, 255), fa_center);
        } else if (global.online_connected && global.online_local_ready && global.online_peer_ready) {
            _menu_text_gui(_online_x + _online_panel_w * 0.5, _online_y + _online_panel_h - 38, scr_tr("HOST: CHOISIS LA SAVE", "HOST: CHOOSE SAVE"), 0.42, make_color_rgb(90, 230, 255), fa_center);
        } else if (global.online_role == "host") {
            _menu_text_gui(_online_x + _online_panel_w * 0.5, _online_y + _online_panel_h - 38, scr_tr("RADMIN: DONNE TON IP + TCP " + string(global.online_port), "RADMIN: SHARE YOUR IP + TCP " + string(global.online_port)), 0.34, make_color_rgb(210, 225, 255), fa_center);
        } else if (global.online_role == "client" && global.online_connect_started_at > 0) {
            _menu_text_gui(_online_x + _online_panel_w * 0.5, _online_y + _online_panel_h - 38, scr_tr("CONNEXION A " + scr_online_endpoint_text(), "CONNECTING TO " + scr_online_endpoint_text()), 0.34, make_color_rgb(90, 230, 255), fa_center);
        } else {
            _menu_text_gui(_online_x + _online_panel_w * 0.5, _online_y + _online_panel_h - 38, scr_tr("AVEC RADMIN: ENTRE L'IP 26.X.X.X DU HOST", "WITH RADMIN: ENTER HOST 26.X.X.X IP"), 0.34, make_color_rgb(210, 225, 255), fa_center);
        }
    } else if (menu_state == menu_options) {
        for (var _o = 0; _o < array_length(options_items); _o++) {
            var _ox = _menu_screen_item_x(_content_x + 48, _o, _screen_progress, _screen_dir);
            var _opop = _menu_screen_item_pop(_o, _screen_progress);
            var _o_progress = _menu_screen_item_progress(_o, _screen_progress);
            var _o_panel_ease = _menu_ease_out_back(_o_progress);
            var _oy = 330 + _o * 125;
            var _ocol = (menu_index == _o) ? _menu_selected_text_color() : c_white;
            if (menu_index == _o) {
                var _indicator_oy = _menu_indicator_y_gui(_oy);
                draw_set_color(c_black);
                draw_set_alpha((0.18 + 0.36 * clamp(_o_panel_ease, 0, 1)) * menu_buttons_alpha);
                draw_rectangle(_ox - 26, _indicator_oy - 56, _ox - 26 + 640 * clamp(_o_panel_ease, 0, 1), _indicator_oy + 56, false);
            }
            _menu_text_gui(_ox + 58 + ((menu_index == _o) ? _menu_selected_text_offset(8) : 0), _oy, _menu_options_label(_o), 1.68 * _opop, _ocol, fa_left);
        }
    } else if (menu_state == menu_files) {
        var _prompt = "";
        if (menu_file_action == 1) _prompt = scr_tr("CHOISIS LA SAUVEGARDE A COPIER", "CHOOSE SAVE TO COPY");
        if (menu_file_action == 2) _prompt = scr_tr("CHOISIS LA DESTINATION", "CHOOSE DESTINATION");
        if (menu_file_action == 3) _prompt = scr_tr("CHOISIS LA SAUVEGARDE A SUPPRIMER", "CHOOSE SAVE TO DELETE");

        if (_prompt != "") {
            _menu_text_gui(_content_x + 86, 128, _prompt, 0.74, make_color_rgb(255, 232, 60), fa_left);
            _menu_text_gui(_content_x + 86, 178, scr_tr("X: ANNULER", "X: CANCEL"), 0.56, c_white, fa_left);
        }

        for (var _slot = 0; _slot < 3; _slot++) {
            var _fx = _menu_screen_item_x(_content_x, _slot, _screen_progress, _screen_dir);
            var _fpop = _menu_screen_item_pop(_slot, _screen_progress);
            var _fy = 250 + _slot * 125;
            var _slot_selected = menu_index == _slot && menu_file_action != 4;
            var _slot_source = menu_file_action == 2 && menu_copy_source == _slot;
            var _fcol = _slot_selected ? _menu_selected_text_color() : (_slot_source ? make_color_rgb(90, 230, 255) : c_white);
            if (_slot_selected || _slot_source) {
                var _indicator_fy = _menu_indicator_y_gui(_fy);
                var _file_panel_p = clamp(_menu_ease_out_back(_menu_screen_item_progress(_slot, _screen_progress)), 0, 1);
                draw_set_color(c_black);
                draw_set_alpha((_slot_selected ? 0.5 : 0.34) * menu_buttons_alpha);
                draw_rectangle(_fx + 26, _indicator_fy - 56, _fx + 26 + 650 * _file_panel_p, _indicator_fy + 56, false);
            }

            _menu_text_gui(_fx + 92 + (_slot_selected ? _menu_selected_text_offset(8) : 0), _fy, scr_tr("FICHIER ", "FILE ") + string(_slot + 1), 1.24 * _fpop, _fcol, fa_left);

            if (slot_exists[_slot]) {
                _menu_text_gui(_fx + 396, _fy, "x" + string(slot_lives[_slot]), 1.04 * _fpop, c_white, fa_left);
                _menu_text_gui(_fx + 526, _fy, "W" + string(slot_world[_slot]), 1.04 * _fpop, c_white, fa_left);
            }

            if (_slot_source) {
                _menu_text_gui(_fx + 396, _fy + 44, scr_tr("SOURCE", "SOURCE"), 0.58 * _fpop, make_color_rgb(90, 230, 255), fa_left);
            }
        }

        if (menu_file_action == 0) {
            var _action_x = _menu_screen_item_x(_content_x, 3, _screen_progress, _screen_dir);
            var _action_pop = _menu_screen_item_pop(3, _screen_progress);
            var _action_y = 650;
            var _copy_selected = menu_index == 3;
            var _delete_selected = menu_index == 4;
            var _copy_col = _copy_selected ? _menu_selected_text_color() : c_white;
            var _delete_col = _delete_selected ? _menu_selected_text_color() : c_white;

            if (_copy_selected) {
                var _indicator_copy_y = _menu_indicator_y_gui(_action_y);
                draw_set_color(c_black);
                draw_set_alpha(0.5 * menu_buttons_alpha);
                draw_rectangle(_action_x + 42, _indicator_copy_y - 43, _action_x + 300, _indicator_copy_y + 43, false);
            }

            if (_delete_selected) {
                var _indicator_delete_y = _menu_indicator_y_gui(_action_y);
                draw_set_color(c_black);
                draw_set_alpha(0.5 * menu_buttons_alpha);
                draw_rectangle(_action_x + 288, _indicator_delete_y - 43, _action_x + 600, _indicator_delete_y + 43, false);
            }

            _menu_text_gui(_action_x + 94 + (_copy_selected ? _menu_selected_text_offset(6) : 0), _action_y, scr_tr("COPIER", "COPY"), 0.9 * _action_pop, _copy_col, fa_left);
            _menu_text_gui(_action_x + 342 + (_delete_selected ? _menu_selected_text_offset(6) : 0), _action_y, scr_tr("SUPPRIMER", "DELETE"), 0.82 * _action_pop, _delete_col, fa_left);

            var _back_x = _menu_screen_item_x(_content_x, 5, _screen_progress, _screen_dir);
            var _back_pop = _menu_screen_item_pop(5, _screen_progress);
            var _back_y = 720;
            var _back_col = (menu_index == 5) ? _menu_selected_text_color() : c_white;
            if (menu_index == 5) {
                var _indicator_back_y = _menu_indicator_y_gui(_back_y);
                draw_set_color(c_black);
                draw_set_alpha(0.5 * menu_buttons_alpha);
                draw_rectangle(_back_x + 42, _indicator_back_y - 40, _back_x + 430, _indicator_back_y + 40, false);
            }
            _menu_text_gui(_back_x + 92 + ((menu_index == 5) ? _menu_selected_text_offset(6) : 0), _back_y, scr_tr("RETOUR", "BACK"), 0.96 * _back_pop, _back_col, fa_left);
        }

        if (menu_file_notice_timer > 0 && menu_file_notice != "") {
            var _notice_alpha = clamp(menu_file_notice_timer / 18, 0, 1);
            var _old_alpha = menu_buttons_alpha;
            menu_buttons_alpha *= _notice_alpha;
            _menu_text_gui(_content_x + 84, 592, menu_file_notice, 0.42, make_color_rgb(90, 230, 255), fa_left);
            menu_buttons_alpha = _old_alpha;
        }

        if (menu_file_action == 4) {
            draw_set_color(c_black);
            draw_set_alpha(0.36 * menu_buttons_alpha);
            draw_rectangle(0, 0, _gw, _gh, false);

            var _modal_w = 650;
            var _modal_h = 380;
            var _modal_x = _gw * 0.5 - _modal_w * 0.5;
            var _modal_y = _gh * 0.5 - _modal_h * 0.5;
            draw_set_color(c_black);
            draw_set_alpha(0.62 * menu_buttons_alpha);
            draw_rectangle(_modal_x, _modal_y, _modal_x + _modal_w, _modal_y + _modal_h, false);

            _menu_text_gui(_modal_x + _modal_w * 0.5, _modal_y + 90, scr_tr("ETES VOUS SUR ?", "ARE YOU SURE?"), 0.78, c_white, fa_center);
            _menu_text_gui(_modal_x + _modal_w * 0.5, _modal_y + 164, scr_tr("SUPPRIMER CETTE SAUVEGARDE ?", "DELETE THIS SAVE FILE?"), 0.58, c_white, fa_center);

            var _yes_selected = menu_confirm_index == 0;
            var _no_selected = menu_confirm_index == 1;
            var _yes_x = _modal_x + 140;
            var _no_x = _modal_x + 360;
            var _yn_y = _modal_y + 286;
            if (_yes_selected) {
                draw_set_color(c_black);
                draw_set_alpha(0.58 * menu_buttons_alpha);
                draw_rectangle(_yes_x, _yn_y - 44, _yes_x + 180, _yn_y + 44, false);
            }
            if (_no_selected) {
                draw_set_color(c_black);
                draw_set_alpha(0.58 * menu_buttons_alpha);
                draw_rectangle(_no_x, _yn_y - 44, _no_x + 180, _yn_y + 44, false);
            }

            _menu_text_gui(_yes_x + 90 + (_yes_selected ? _menu_selected_text_offset(5) : 0), _yn_y, scr_tr("OUI", "YES"), 0.82, _yes_selected ? _menu_selected_text_color() : c_white, fa_center);
            _menu_text_gui(_no_x + 90 + (_no_selected ? _menu_selected_text_offset(5) : 0), _yn_y, scr_tr("NON", "NO"), 0.82, _no_selected ? _menu_selected_text_color() : c_white, fa_center);
        }
    } else if (menu_state == menu_option_settings) {
        scr_options_menu_draw(menu_buttons_alpha, scr_tr("OPTION", "OPTION"), "center");
    } else if (menu_state == menu_rebind) {
        scr_controls_menu_draw(menu_buttons_alpha, scr_tr("REBIND", "REBIND"), "center");
    }
}

// --- Virtual keyboard overlay ---
if (vk_open) {
    draw_set_color(c_black);
    draw_set_alpha(0.7);
    draw_rectangle(0, 0, _gw, _gh, false);

    var _pk_w = 920;
    var _pk_h = 480;
    var _pk_x = (_gw - _pk_w) * 0.5;
    var _pk_y = (_gh - _pk_h) * 0.5;
    var _pk_cx = _pk_x + _pk_w * 0.5;

    // Panel background
    draw_set_alpha(0.92);
    draw_set_color(make_color_rgb(20, 20, 40));
    draw_rectangle(_pk_x, _pk_y, _pk_x + _pk_w, _pk_y + _pk_h, false);
    draw_set_color(make_color_rgb(80, 120, 200));
    draw_rectangle(_pk_x + 2, _pk_y + 2, _pk_x + _pk_w - 2, _pk_y + _pk_h - 2, true);

    // Title
    _menu_text_gui(_pk_cx, _pk_y + 30, scr_tr("ENTRE L'ADRESSE IP", "ENTER IP ADDRESS"), 0.55, make_color_rgb(255, 232, 60), fa_center);

    // Text display
    var _td_x = _pk_x + 30;
    var _td_y = _pk_y + 65;
    var _td_w = _pk_w - 60;
    var _td_h = 44;
    draw_set_alpha(0.85);
    draw_set_color(make_color_rgb(10, 10, 25));
    draw_rectangle(_td_x, _td_y, _td_x + _td_w, _td_y + _td_h, false);
    draw_set_color(make_color_rgb(60, 90, 160));
    draw_rectangle(_td_x, _td_y, _td_x + _td_w, _td_y + _td_h, true);

    var _display_txt = vk_text + "_";
    draw_set_font(mario_u);
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text_transformed(_td_x + 10, _td_y + _td_h * 0.5, _display_txt, 0.48, 0.48, 0);

    // Keyboard keys
    var _key_w = 52;
    var _key_h = 52;
    var _key_gap = 6;
    var _kb_x = _pk_x + 32;
    var _kb_y = _pk_y + 130;

    for (var _kr = 0; _kr < array_length(vk_keys); _kr++) {
        var _row_keys = vk_keys[_kr];
        var _row_w = array_length(_row_keys) * (_key_w + _key_gap) - _key_gap;
        var _row_x = _kb_x + (_pk_w - 64 - _row_w) * 0.5;

        for (var _kc = 0; _kc < array_length(_row_keys); _kc++) {
            var _kx = _row_x + _kc * (_key_w + _key_gap);
            var _ky = _kb_y + _kr * (_key_h + _key_gap);
            var _is_sel = (_kr == vk_row && _kc == vk_col);
            var _kcol = _is_sel ? make_color_rgb(255, 232, 60) : c_white;

            draw_set_alpha(1);
            if (_is_sel) {
                draw_set_color(make_color_rgb(255, 232, 60));
                draw_rectangle(_kx - 3, _ky - 3, _kx + _key_w + 3, _ky + _key_h + 3, false);
            }

            draw_set_color(make_color_rgb(30, 30, 55));
            draw_rectangle(_kx, _ky, _kx + _key_w, _ky + _key_h, false);

            draw_set_color(make_color_rgb(80, 100, 160));
            draw_rectangle(_kx, _ky, _kx + _key_w, _ky + _key_h, true);

            draw_set_font(mario_u);
            draw_set_alpha(1);
            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_color(c_black);
            draw_text_transformed(_kx + _key_w * 0.5 + 2, _ky + _key_h * 0.5 + 2, _row_keys[_kc], 0.32, 0.32, 0);
            draw_set_color(_kcol);
            draw_text_transformed(_kx + _key_w * 0.5, _ky + _key_h * 0.5, _row_keys[_kc], 0.32, 0.32, 0);
        }
    }

    // Controls hint
    var _hint_y = _pk_y + _pk_h - 24;
    _menu_text_gui(_pk_cx, _hint_y, "DPAD: " + scr_tr("DEPLACER", "MOVE") + "  |  A: " + scr_tr("LETTRE", "KEY") + "  |  B: " + scr_tr("ANNULER", "CANCEL"), 0.32, make_color_rgb(180, 200, 240), fa_center);
}

if (_intro_flash) {
    var _white_progress = clamp(_intro_timer / max(1, _white_duration), 0, 1);
    var _white_ease = _white_progress * _white_progress * (3 - 2 * _white_progress);
    var _white_alpha = 1 - _white_ease;

    if (_white_alpha > 0) {
        draw_set_color(c_white);
        draw_set_alpha(_white_alpha);
        draw_rectangle(0, 0, _gw, _gh, false);
    }
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_color(c_white);
gpu_set_alphatestenable(true);
gpu_set_zwriteenable(true);
gpu_set_ztestenable(true);

