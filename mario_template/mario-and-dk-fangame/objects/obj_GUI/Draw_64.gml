// Don't draw level HUD on world map
if (room == asset_get_index("worldmap1")) exit;

if (scr_multiplayer_active() && instance_exists(oPlayer) && instance_exists(oDonkey_kong)) {
    var _mario_gui = instance_find(oPlayer, 0);
    var _dk_gui = instance_find(oDonkey_kong, 0);
    var _shake_x = 0;
    var _shake_y = 0;

    if (variable_global_exists("life_bar_shake_timer") && global.life_bar_shake_timer > 0) {
        if (!variable_global_exists("option_screen_shake") || global.option_screen_shake) {
            var _shake_power = variable_global_exists("life_bar_shake_power") ? global.life_bar_shake_power : 4;
            _shake_x = irandom_range(-_shake_power, _shake_power);
            _shake_y = irandom_range(-_shake_power, _shake_power);
        }
        global.life_bar_shake_timer--;
    }

    var _mario_frame = clamp(_mario_gui.hpmax - _mario_gui.hp, 0, 3);
    var _dk_frame = clamp(_dk_gui.hpmax - _dk_gui.hp, 0, 3);

    if (variable_instance_exists(_mario_gui, "coop_state") && _mario_gui.coop_state != "alive") {
        _mario_frame = min(3, sprite_get_number(healt_bar) - 1);
    }

    if (variable_instance_exists(_dk_gui, "coop_state") && _dk_gui.coop_state != "alive") {
        _dk_frame = min(3, sprite_get_number(healt_bar) - 1);
    }
    draw_sprite_ext(healt_bar, _mario_frame, 34 + _shake_x, 20 + _shake_y, 3.2, 3.2, 0, c_white, 1);
    draw_sprite_ext(healt_bar, _dk_frame, 1100 + _shake_x, 20 + _shake_y, 4, 4, 0, c_white, 1);

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_nombre_piece(scr_coop_life_get(1), 52, 108, 1.7);
    draw_nombre_piece(scr_coop_life_get(2), 1118, 110, 1.9);
}
else if (instance_exists(oPlayer)) {
    var _hp = variable_global_exists("player_hp") ? global.player_hp : oPlayer.hp;
    var _hpmax = variable_global_exists("player_hpmax") ? global.player_hpmax : oPlayer.hpmax;
    var frame = _hpmax - _hp;
    frame = clamp(frame, 0, 3);

    var bar_x = 1160;
    var bar_y = 20;
    var scale = 3.5;

    if (variable_global_exists("life_bar_shake_timer") && global.life_bar_shake_timer > 0) {
        if (!variable_global_exists("option_screen_shake") || global.option_screen_shake) {
            var _shake_power = variable_global_exists("life_bar_shake_power") ? global.life_bar_shake_power : 4;
            bar_x += irandom_range(-_shake_power, _shake_power);
            bar_y += irandom_range(-_shake_power, _shake_power);
        }
        global.life_bar_shake_timer--;
    }

    draw_sprite_ext(healt_bar, frame, bar_x, bar_y, scale, scale, 0, c_white, 1);
}

// Star coins — left side, below coin counter
var _level_index = variable_global_exists("current_level") ? global.current_level : get_level_index();
var _star_flags = [0, 0, 0];

if (_level_index >= 0
    && variable_global_exists("level_stars")
    && is_array(global.level_stars)
    && array_length(global.level_stars) > _level_index) {

    var _level_stars = global.level_stars[_level_index];
    if (is_array(_level_stars)) {
        for (var _i = 0; _i < 3; _i++) {
            _star_flags[_i] = (_i < array_length(_level_stars) && _level_stars[_i] == 1) ? 1 : 0;
        }
    }
}

var _slot_x = 32;
var _slot_y = 95;
var _slot_gap = 38;
var _star_scale = 1.08;

for (var _slot = 0; _slot < 3; _slot++) {
    var _spr = (_star_flags[_slot] == 1) ? star_coin : empty_star_coin;
    draw_sprite_ext(_spr, 0, _slot_x + _slot * _slot_gap, _slot_y, _star_scale, _star_scale, 0, c_white, 1);
}

scr_leaf_power_draw_p_meter(38, 116, 3);

scr_android_controls_draw_gui();
