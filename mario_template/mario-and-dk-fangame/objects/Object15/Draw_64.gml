if (variable_global_exists("start_menu_active") && global.start_menu_active) {
    exit;
}

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _in_worldmap = (room == asset_get_index("worldmap1"));

// Shake
var shake_x = 0;
var shake_y = 0;

if (coins_shake_timer > 0) {
    shake_x = irandom_range(-coins_shake_power, coins_shake_power);
    shake_y = irandom_range(-coins_shake_power, coins_shake_power);
}

draw_set_font(Font2);

if (_in_worldmap) {
    // === WORLD MAP HUD ===

    // Coin icon + count (top-left)
    var _coin_icon_x = 38;
    var _coin_icon_y = 75;
    var _coin_spr = Sprite41;
    draw_sprite_ext(_coin_spr, 0, _coin_icon_x, _coin_icon_y, 3.8, 3.8, 0, c_white, 1);
    var _coin_count_x = _coin_icon_x + 48 + shake_x;
    var _coin_count_y = _coin_icon_y - 50 + shake_y;
    var _digit_w = sprite_get_width(chiffrevrai) * 1.8;
    var _coin_num_str = string(global.coins);
    var _x_xpos = _coin_count_x - _digit_w * 0.2;
    draw_sprite_ext(X, 0, _x_xpos, _coin_count_y + 55, 1, 1, 0, c_white, 1);
    // Number
    draw_nombre_piece(global.coins + shake_x, _coin_count_x, _coin_count_y, 1.8);

    // Lives (top-right)
    if (!scr_multiplayer_active()) {
        draw_nombre_piece(global.life, _gw - 120, 20, 1.8);
    }

    // === BOTTOM-RIGHT: Menu + Map buttons ===
    var _btn_w = 120;
    var _btn_h = 44;
    var _btn_spacing = 16;
    var _map_btn_x = _gw - _btn_w - 24;
    var _map_btn_y = _gh - _btn_h - 24;
    var _menu_btn_x = _map_btn_x - _btn_w - _btn_spacing;
    var _menu_btn_y = _map_btn_y;

    draw_set_alpha(0.65);
    draw_set_color(make_color_rgb(30, 40, 60));
    draw_roundrect(_map_btn_x, _map_btn_y, _map_btn_x + _btn_w, _map_btn_y + _btn_h, false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_font(mario_ds);
    draw_set_color(c_white);
    draw_text_transformed(_map_btn_x + _btn_w * 0.5, _map_btn_y + _btn_h * 0.5, "MAP", 0.55, 0.55, 0);

    draw_set_alpha(0.65);
    draw_set_color(make_color_rgb(30, 40, 60));
    draw_roundrect(_menu_btn_x, _menu_btn_y, _menu_btn_x + _btn_w, _menu_btn_y + _btn_h, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_text_transformed(_menu_btn_x + _btn_w * 0.5, _menu_btn_y + _btn_h * 0.5, "MENU", 0.55, 0.55, 0);

    // Key prompts on buttons
    var _has_gamepad = scr_gamepad_any_connected();
    draw_set_font(mario_ds);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(make_color_rgb(180, 190, 210));

    // MAP button key prompt
    var _map_key_label = "";
    var _map_key_spr = -1;
    if (_has_gamepad && variable_global_exists("bind_gp_map") && global.bind_gp_map >= 1000) {
        _map_key_spr = scr_bind_sprite_from_gp(global.bind_gp_map);
    } else if (variable_global_exists("bind_map")) {
        _map_key_label = scr_controls_menu_key_name(global.bind_map);
    }
    if (_map_key_spr != -1) {
        draw_sprite_ext(_map_key_spr, 0, _map_btn_x + _btn_w - 14, _map_btn_y + _btn_h * 0.5, 0.55, 0.55, 0, c_white, 0.7);
    } else if (_map_key_label != "") {
        draw_text_transformed(_map_btn_x + _btn_w - 14, _map_btn_y + _btn_h * 0.5, _map_key_label, 0.45, 0.45, 0);
    }

    // MENU button key prompt — shows Start button on gamepad, "Esc" on keyboard
    if (_has_gamepad) {
        var _menu_spr = scr_bind_sprite_from_gp(1000 + gp_start);
        if (_menu_spr != -1) {
            draw_sprite_ext(_menu_spr, 0, _menu_btn_x + _btn_w - 14, _menu_btn_y + _btn_h * 0.5, 0.55, 0.55, 0, c_white, 0.7);
        }
    } else {
        draw_text_transformed(_menu_btn_x + _btn_w - 14, _menu_btn_y + _btn_h * 0.5, "Esc", 0.45, 0.45, 0);
    }

    draw_set_halign(fa_center);

    // === MAP VIEW: Level number labels ===
    if (variable_global_exists("map_view_active") && global.map_view_active && instance_exists(obj_camera)) {
        var _cam_tr = instance_find(obj_camera, 0).map_view_transition;
        if (_cam_tr > 0.3) {
            var _label_alpha = clamp((_cam_tr - 0.3) / 0.4, 0, 1);
            var _bubble_objects = [
                asset_get_index("oLevel_bubble_1"),
                asset_get_index("oLevel_bubble_2"),
                asset_get_index("oToad_level_bubble")
            ];
            for (var _bi = 0; _bi < array_length(_bubble_objects); _bi++) {
                var _bobj = _bubble_objects[_bi];
                if (_bobj == -1 || !object_exists(_bobj)) continue;
                var _bcount = instance_number(_bobj);
                for (var _bj = 0; _bj < _bcount; _bj++) {
                    var _bubble = instance_find(_bobj, _bj);
                    if (_bubble == noone) continue;
                    var _broom = "";
                    if (variable_instance_exists(_bubble, "level_room")) _broom = _bubble.level_room;
                    var _bnum = scr_level_display_number(_broom);
                    if (_bnum == "?" || _bnum == "") continue;
                    var _bz = variable_instance_exists(_bubble, "cube_z") ? _bubble.cube_z : 0;
                    var _proj = scr_3d_to_gui(_bubble.x, _bubble.y - 28, _bz + 40);
                    var _psx = _proj[0];
                    var _psy = _proj[1];
                    if (_psx < -100 || _psx > _gw + 100 || _psy < -100 || _psy > _gh + 100) continue;
                    draw_set_font(mario_ds);
                    draw_set_halign(fa_center);
                    draw_set_valign(fa_middle);
                    draw_set_color(c_black);
                    draw_set_alpha(_label_alpha * 0.6);
                    draw_text_transformed(_psx + 1, _psy + 1, _bnum, 0.85, 0.85, 0);
                    draw_set_color(c_white);
                    draw_set_alpha(_label_alpha);
                    draw_text_transformed(_psx, _psy, _bnum, 0.85, 0.85, 0);
                }
            }
        }
    }

} else {
    // === LEVEL HUD (original behavior) ===

    if (!scr_multiplayer_active()) {
        draw_nombre_piece(global.life, 1060, 20, 2);
    }
}

if (show_oneup) {
    var offset_y = -40;
    draw_set_font(Fontgame_copyright);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_yellow);
    draw_text(x, y + offset_y, "1UP");
    var dk = instance_find(oDonkey_kong, 0);
    if (dk != noone) {
        draw_text(dk.x, dk.y + offset_y, "1UP");
    }
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_color(c_white);

scr_android_controls_draw_gui();
