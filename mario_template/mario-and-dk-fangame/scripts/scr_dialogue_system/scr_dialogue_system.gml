function scr_dialogue_start(_toad) {
    if (!variable_global_exists("dialogue_active")) global.dialogue_active = false;
    if (global.dialogue_active) return false;

    if (!variable_global_exists("dialogue_cooldown")) global.dialogue_cooldown = 0;
    if (global.dialogue_cooldown > 0) return false;

    global.dialogue_active = true;
    global.dialogue_toad = _toad;
    global.dialogue_state = "opening";
    global.dialogue_alpha = 0;
    global.dialogue_slide_y = 30;
    global.dialogue_pause = 0;
    global.dialogue_input_cooldown = 30;
    global.dialogue_prev_char_index = 0;

    global.dialogue_pages = [];
    var _dt = _toad.dialogue_text;
    if (is_array(_dt)) {
        for (var _i = 0; _i < array_length(_dt); _i++) {
            var _s = string_trim(_dt[_i]);
            if (_s != "") array_push(global.dialogue_pages, _s);
        }
    } else if (is_string(_dt) && _dt != "") {
        var _parts = string_split(_dt, "|");
        for (var _i = 0; _i < array_length(_parts); _i++) {
            var _s = string_trim(_parts[_i]);
            if (_s != "") array_push(global.dialogue_pages, _s);
        }
    }

    global.dialogue_page_index = 0;
    global.dialogue_text = array_length(global.dialogue_pages) > 0 ? global.dialogue_pages[0] : "";
    global.dialogue_char_index = 0;
    global.dialogue_finished = false;

    global.dialogue_has_choice = _toad.has_choice;
    global.dialogue_choices = [];

    var _choice_vars = [_toad.choice_1, _toad.choice_2, _toad.choice_3, _toad.choice_4];
    for (var _i = 0; _i < 4; _i++) {
        var _c = _choice_vars[_i];
        if (is_array(_c)) {
            for (var _j = 0; _j < array_length(_c); _j++) {
                var _s = string_trim(_c[_j]);
                if (_s != "") array_push(global.dialogue_choices, _s);
            }
        } else if (is_string(_c) && _c != "") {
            array_push(global.dialogue_choices, _c);
        }
    }

    global.dialogue_choice_index = 0;
    global.dialogue_selected_choice = -1;
    global.dialogue_choosing_response = false;
    return true;
}

function scr_dialogue_end() {
    global.dialogue_active = false;
    global.dialogue_toad = noone;
    global.dialogue_text = "";
    global.dialogue_timer = 0;
    global.dialogue_char_index = 0;
    global.dialogue_finished = false;
    global.dialogue_cooldown = 60;
    global.dialogue_state = "none";
    global.dialogue_alpha = 0;
    global.dialogue_slide_y = 0;
    global.dialogue_pages = [];
    global.dialogue_page_index = 0;
    global.dialogue_choices = [];
    global.dialogue_choice_index = 0;
    global.dialogue_selected_choice = -1;
    global.dialogue_choosing_response = false;
    global.dialogue_input_cooldown = 0;
}

function scr_dialogue_is_active() {
    if (!variable_global_exists("dialogue_active")) return false;
    return global.dialogue_active;
}

function scr_dialogue_draw() {
    if (!global.dialogue_active) return;

    var _gui_w = display_get_gui_width();
    var _gui_h = display_get_gui_height();

    var _box_w = _gui_w * 0.7;
    var _box_h = 140;
    var _box_x = (_gui_w - _box_w) * 0.5;
    var _box_y = _gui_h - _box_h - 10;

    if (!variable_global_exists("dialogue_state")) global.dialogue_state = "none";
    if (!variable_global_exists("dialogue_alpha")) global.dialogue_alpha = 0;
    if (!variable_global_exists("dialogue_slide_y")) global.dialogue_slide_y = 30;

    if (global.dialogue_input_cooldown > 0) global.dialogue_input_cooldown--;

    var _on_last_page = (global.dialogue_page_index >= array_length(global.dialogue_pages) - 1);
    var _is_choosing = (global.dialogue_finished && global.dialogue_has_choice
        && array_length(global.dialogue_choices) > 0 && !global.dialogue_choosing_response
        && _on_last_page);

    var _can_input = (global.dialogue_input_cooldown <= 0);

    switch (global.dialogue_state) {
        case "opening":
            global.dialogue_alpha = min(global.dialogue_alpha + 0.06, 1);
            global.dialogue_slide_y = max(global.dialogue_slide_y - 2, 0);
            if (global.dialogue_alpha >= 1 && global.dialogue_slide_y <= 0) {
                global.dialogue_state = "open";
                audio_play_sound(open_dialogue_snd, 1, false);
            }
            break;

        case "open":
            if (_can_input) {
                if (_is_choosing) {
                    var _max_idx = array_length(global.dialogue_choices) - 1;
                    var _up_pressed = keyboard_check_pressed(vk_up)
                        || (variable_global_exists("bind_up") && keyboard_check_pressed(global.bind_up));
                    var _down_pressed = keyboard_check_pressed(vk_down)
                        || (variable_global_exists("bind_down") && keyboard_check_pressed(global.bind_down));
                    if (scr_dialogue_has_gamepad()) {
                        if (variable_global_exists("bind_gp_up") && global.bind_gp_up >= 2000 && global.bind_gp_up < 2004) {
                            if (!variable_global_exists("dialogue_axis_up_was")) global.dialogue_axis_up_was = 0;
                            if (!variable_global_exists("dialogue_axis_down_was")) global.dialogue_axis_down_was = 0;
                            var _axis_up_now = 0;
                            var _axis_down_now = 0;
                            switch (global.bind_gp_up - 2000) {
                                case 0: _axis_up_now = (scr_gamepad_axis_value(gp_axislh) < -0.5) ? 1 : 0; break;
                                case 1: _axis_up_now = (scr_gamepad_axis_value(gp_axislh) > 0.5) ? 1 : 0; break;
                                case 2: _axis_up_now = (scr_gamepad_axis_value(gp_axislv) < -0.5) ? 1 : 0; break;
                                case 3: _axis_up_now = (scr_gamepad_axis_value(gp_axislv) > 0.5) ? 1 : 0; break;
                            }
                            switch (global.bind_gp_down - 2000) {
                                case 0: _axis_down_now = (scr_gamepad_axis_value(gp_axislh) < -0.5) ? 1 : 0; break;
                                case 1: _axis_down_now = (scr_gamepad_axis_value(gp_axislh) > 0.5) ? 1 : 0; break;
                                case 2: _axis_down_now = (scr_gamepad_axis_value(gp_axislv) < -0.5) ? 1 : 0; break;
                                case 3: _axis_down_now = (scr_gamepad_axis_value(gp_axislv) > 0.5) ? 1 : 0; break;
                            }
                            _up_pressed = _up_pressed || (_axis_up_now == 1 && global.dialogue_axis_up_was == 0);
                            _down_pressed = _down_pressed || (_axis_down_now == 1 && global.dialogue_axis_down_was == 0);
                            global.dialogue_axis_up_was = _axis_up_now;
                            global.dialogue_axis_down_was = _axis_down_now;
                        } else {
                            _up_pressed = _up_pressed || scr_gamepad_button_check_pressed(gp_padu);
                            _down_pressed = _down_pressed || scr_gamepad_button_check_pressed(gp_padd);
                        }
                        if (variable_global_exists("bind_gp_up") && global.bind_gp_up >= 1000 && global.bind_gp_up < 2000) {
                            _up_pressed = _up_pressed || scr_gamepad_button_check_pressed(global.bind_gp_up - 1000);
                        }
                        if (variable_global_exists("bind_gp_down") && global.bind_gp_down >= 1000 && global.bind_gp_down < 2000) {
                            _down_pressed = _down_pressed || scr_gamepad_button_check_pressed(global.bind_gp_down - 1000);
                        }
                    }
                    if (_up_pressed) {
                        global.dialogue_choice_index = max(0, global.dialogue_choice_index - 1);
                    }
                    if (_down_pressed) {
                        global.dialogue_choice_index = min(_max_idx, global.dialogue_choice_index + 1);
                    }
                    if (scr_bind_select_pressed()) {
                        audio_play_sound(accept_snd, 1, false);
                        global.dialogue_selected_choice = global.dialogue_choice_index;
                        var _response = "";
                        var _resp_var = "";
                        if (global.dialogue_selected_choice == 0 && variable_instance_exists(global.dialogue_toad, "dialogue_text_2")) {
                            _resp_var = global.dialogue_toad.dialogue_text_2;
                        } else if (global.dialogue_selected_choice == 1 && variable_instance_exists(global.dialogue_toad, "dialogue_text_3")) {
                            _resp_var = global.dialogue_toad.dialogue_text_3;
                        }
                        if (is_array(_resp_var)) {
                            _response = array_length(_resp_var) > 0 ? _resp_var[0] : "";
                        } else if (is_string(_resp_var)) {
                            _response = _resp_var;
                        }
                        if (_response != "") {
                            global.dialogue_text = _response;
                            global.dialogue_char_index = 0;
                            global.dialogue_finished = false;
                            global.dialogue_choosing_response = true;
                            global.dialogue_pause = 0;
                            global.dialogue_input_cooldown = 10;
                        } else {
                            global.dialogue_state = "closing";
                        }
                    }
                } else {
                    if (scr_bind_select_pressed()) {
                        if (!global.dialogue_finished) {
                            global.dialogue_char_index = string_length(global.dialogue_text);
                            global.dialogue_finished = true;
                            global.dialogue_pause = 0;
                        } else if (global.dialogue_choosing_response) {
                            global.dialogue_state = "closing";
                        } else {
                            audio_play_sound(accept_snd, 1, false);
                            global.dialogue_page_index++;
                            if (global.dialogue_page_index < array_length(global.dialogue_pages)) {
                                global.dialogue_text = global.dialogue_pages[global.dialogue_page_index];
                                global.dialogue_char_index = 0;
                                global.dialogue_finished = false;
                                global.dialogue_pause = 0;
                                global.dialogue_input_cooldown = 10;
                            } else {
                                if (global.dialogue_has_choice && array_length(global.dialogue_choices) > 0) {
                                    global.dialogue_finished = true;
                                } else {
                                    global.dialogue_state = "closing";
                                }
                            }
                        }
                    }
                }
            }
            break;

        case "closing":
            global.dialogue_alpha = max(global.dialogue_alpha - 0.08, 0);
            global.dialogue_slide_y = min(global.dialogue_slide_y + 3, 30);
            if (global.dialogue_alpha <= 0) {
                audio_play_sound(exit_dialogue_snd, 1, false);
                with (global.dialogue_toad) {
                    in_dialogue = false;
                }
                scr_dialogue_end();
                return;
            }
            break;
    }

    var _a = global.dialogue_alpha;
    var _off = global.dialogue_slide_y;
    var _draw_x = _box_x;
    var _draw_y = _box_y + _off;

    draw_set_alpha(_a);

    var _panel = asset_get_index("btn_example");
    if (_panel != -1) {
        draw_sprite_stretched(_panel, 0, _draw_x, _draw_y, _box_w, _box_h);
    } else {
        draw_set_color(c_black);
        draw_roundrect(_draw_x, _draw_y, _draw_x + _box_w, _draw_y + _box_h, false);
    }

    if (global.dialogue_state == "open" && !_is_choosing) {
        if (global.dialogue_pause > 0) {
            global.dialogue_pause--;
        } else {
            var _prev_char = floor(global.dialogue_char_index);
            global.dialogue_char_index = min(global.dialogue_char_index + 0.4, string_length(global.dialogue_text));
            var _new_char = floor(global.dialogue_char_index);
            if (_new_char > _prev_char && _new_char <= string_length(global.dialogue_text)) {
                audio_play_sound(text_snd, 2, false, 0.3);
            }
            if (global.dialogue_char_index >= string_length(global.dialogue_text)) {
                global.dialogue_finished = true;
            } else {
                var _idx = min(floor(global.dialogue_char_index), string_length(global.dialogue_text));
                var _ch = string_char_at(global.dialogue_text, _idx);
                if (_ch == "." || _ch == "?" || _ch == "!") {
                    global.dialogue_pause = 25;
                } else if (_ch == ",") {
                    global.dialogue_pause = 12;
                }
            }
        }
    }

    var _shown = string_copy(global.dialogue_text, 1, global.dialogue_char_index);

    draw_set_font(mario_ds);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_text_ext(_draw_x + 20, _draw_y + 15, _shown, 22, _box_w - 40);

    if (_is_choosing) {
        var _cx = _draw_x + _box_w - 20;
        var _cy = _draw_y + 15;

        if (!variable_global_exists("dialogue_indicator_y")) global.dialogue_indicator_y = _cy;
        var _target_y = _cy + global.dialogue_choice_index * 24;
        global.dialogue_indicator_y = lerp(global.dialogue_indicator_y, _target_y, 0.3);

        for (var _i = 0; _i < array_length(global.dialogue_choices); _i++) {
            var _ry = _cy + _i * 24;
            var _sel = (_i == global.dialogue_choice_index);

            draw_set_halign(fa_right);
            draw_set_valign(fa_top);

            if (_sel) {
                draw_set_color(make_color_rgb(255, 224, 48));
                draw_set_alpha(_a);
            } else {
                draw_set_color(c_white);
                draw_set_alpha(_a * 0.6);
            }

            draw_text(_cx, _ry, global.dialogue_choices[_i]);
        }

        var _spr = Sprite40;
        var _bounce = sin(current_time * 0.003) * 2;
        var _ind_y = global.dialogue_indicator_y + _bounce;
        var _sel_text = global.dialogue_choices[global.dialogue_choice_index];
        var _ind_x = _cx - string_width(_sel_text) - 44;
        draw_sprite_ext(_spr, 0, _ind_x, _ind_y, 1.8, 1.8, 0, c_white, _a);
    }

    if (global.dialogue_finished && !_is_choosing && global.dialogue_state == "open") {
        var _pulse = 1 + sin(current_time * 0.005) * 0.15;
        var _circ_x = _draw_x + _box_w - 36;
        var _circ_y = _draw_y + _box_h - 28;
        var _circ_r = 20 * _pulse;
        draw_set_alpha(_a * 0.85);
        draw_set_color(c_white);
        draw_circle(_circ_x, _circ_y, _circ_r, false);
        var _spr = scr_dialogue_key_sprite();
        if (_spr != -1) {
            var _spr_scale = (_circ_r * 2) / max(sprite_get_width(_spr), sprite_get_height(_spr));
            draw_sprite_ext(_spr, 0, _circ_x, _circ_y, _spr_scale * _pulse, _spr_scale * _pulse, 0, c_white, _a);
        } else {
            var _key_name = scr_dialogue_key_name();
            draw_set_color(c_black);
            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_font(mario_ds);
            draw_text_transformed(_circ_x, _circ_y, _key_name, _pulse, _pulse, 0);
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
        }
    }

    draw_set_alpha(1);
}

function scr_dialogue_key_name() {
    var _bind = variable_global_exists("bind_select") ? global.bind_select : ord("Z");

    if (_bind >= 1000) {
        var _button = _bind - 1000;
        switch (_button) {
            case gp_face1: return "A";
            case gp_face2: return "B";
            case gp_face3: return "X";
            case gp_face4: return "Y";
        }
        return "Btn";
    }

    if (_bind >= ord("A") && _bind <= ord("Z")) return string_upper(chr(_bind));
    if (_bind >= ord("0") && _bind <= ord("9")) return chr(_bind);

    switch (_bind) {
        case vk_space: return "Space";
        case vk_enter: return "Enter";
    }

    return "?";
}

function scr_dialogue_key_sprite() {
    if (!scr_dialogue_has_gamepad()) return -1;

    var _bind = variable_global_exists("bind_select") ? global.bind_select : ord("Z");
    if (_bind >= 1000) {
        var _button = _bind - 1000;
        switch (_button) {
            case gp_face1:     return A_btn;
            case gp_face2:     return B_btn;
            case gp_face3:     return X_btn;
            case gp_face4:     return Y_btn;
            case gp_shoulderl: return lb_btn;
            case gp_shoulderlb: return lt_btn;
            case gp_shoulderr: return rb_btn;
            case gp_shoulderrb: return rt_btn;
            case gp_select:    return screen_shot_btn;
            case gp_start:     return start_btn;
        }
    }

    var _gp_bind = variable_global_exists("bind_gp_select") ? global.bind_gp_select : 1000 + gp_face1;
    if (_gp_bind >= 1000) {
        var _button = _gp_bind - 1000;
        switch (_button) {
            case gp_face1:     return A_btn;
            case gp_face2:     return B_btn;
            case gp_face3:     return X_btn;
            case gp_face4:     return Y_btn;
            case gp_shoulderl: return lb_btn;
            case gp_shoulderlb: return lt_btn;
            case gp_shoulderr: return rb_btn;
            case gp_shoulderrb: return rt_btn;
            case gp_select:    return screen_shot_btn;
            case gp_start:     return start_btn;
        }
    }

    return A_btn;
}

function scr_dialogue_has_gamepad() {
    for (var _i = 0; _i < 12; _i++) {
        if (gamepad_is_connected(_i)) return true;
    }
    return false;
}

function scr_bind_sprite_from_gp(_gp_bind) {
    if (_gp_bind < 1000 || _gp_bind >= 2000) return -1;
    var _button = _gp_bind - 1000;
    switch (_button) {
        case gp_face1:     return A_btn;
        case gp_face2:     return B_btn;
        case gp_face3:     return X_btn;
        case gp_face4:     return Y_btn;
        case gp_shoulderl: return lb_btn;
        case gp_shoulderlb: return lt_btn;
        case gp_shoulderr: return rb_btn;
        case gp_shoulderrb: return rt_btn;
        case gp_select:    return screen_shot_btn;
        case gp_start:     return start_btn;
    }
    return -1;
}

function scr_3d_to_gui(_wx, _wy, _wz) {
    var _cam = view_camera[0];
    if (_cam == -1) return [-1, -1];

    var _vp = matrix_multiply(
        camera_get_view_mat(_cam),
        camera_get_proj_mat(_cam)
    );

    var _vx = _vp[0]*_wx + _vp[4]*_wy + _vp[8]*_wz  + _vp[12];
    var _vy = _vp[1]*_wx + _vp[5]*_wy + _vp[9]*_wz  + _vp[13];
    var _vz = _vp[2]*_wx + _vp[6]*_wy + _vp[10]*_wz + _vp[14];
    var _vw = _vp[3]*_wx + _vp[7]*_wy + _vp[11]*_wz + _vp[15];

    if (_vw == 0) return [-1, -1];

    var _nx = _vx / _vw;
    var _ny = _vy / _vw;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();

    var _sx = (1 + _nx) * 0.5 * _gw;
    var _sy = (1 - _ny) * 0.5 * _gh;

    return [_sx, _sy];
}
