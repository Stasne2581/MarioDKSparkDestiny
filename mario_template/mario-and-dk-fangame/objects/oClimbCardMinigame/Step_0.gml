function _card_minigame_actor() {
    var _mario = instance_find(oPlayer, 0);
    if (_mario != noone) {
        if (!variable_instance_exists(_mario, "mario_is_controlled") || _mario.mario_is_controlled) {
            return _mario;
        }
    }

    var _dk = instance_find(oDonkey_kong, 0);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled) {
        return _dk;
    }

    return _mario;
}

for (var _p = 0; _p < array_length(card_pop); _p++) {
    card_pop[_p] = max(0, card_pop[_p] - 0.08);
}

if (reveal_cooldown > 0) reveal_cooldown--;

if (minigame_state == "play") {
    var _actor = _card_minigame_actor();
    var _sprint_pressed = (variable_global_exists("key_sprint_pressed") && global.key_sprint_pressed)
        || keyboard_check_pressed(ord("X"))
        || scr_gamepad_button_check_pressed(gp_face3);

    if (_actor != noone && reveal_cooldown <= 0 && _sprint_pressed) {
        var _cols = card_cols;
        var _rows = card_rows;
        var _gap_x = max(8, (board_width - (_cols * card_width)) / max(1, _cols + 1));
        var _gap_y = max(8, ((board_height - ground_height - 34) - (_rows * card_height)) / max(1, _rows + 1));
        var _grid_w = _cols * card_width + (_cols - 1) * _gap_x;
        var _grid_h = _rows * card_height + (_rows - 1) * _gap_y;
        var _start_x = x + (board_width - _grid_w) * 0.5;
        var _start_y = y + max(16, (board_height - ground_height - _grid_h) * 0.5);
        var _px = (_actor.bbox_left + _actor.bbox_right) * 0.5;
        var _py = (_actor.bbox_top + _actor.bbox_bottom) * 0.5;
        var _padding = max(0, card_reveal_padding);
        var _best = -1;
        var _best_dist = 1000000000;

        for (var _i = 0; _i < array_length(card_values); _i++) {
            if (card_revealed[_i]) continue;

            var _c = _i mod _cols;
            var _r = _i div _cols;
            var _x1 = _start_x + _c * (card_width + _gap_x);
            var _y1 = _start_y + _r * (card_height + _gap_y);
            var _x2 = _x1 + card_width;
            var _y2 = _y1 + card_height;

            if (_px >= _x1 - _padding && _px <= _x2 + _padding && _py >= _y1 - _padding && _py <= _y2 + _padding) {
                var _dist = point_distance(_px, _py, (_x1 + _x2) * 0.5, (_y1 + _y2) * 0.5);
                if (_dist < _best_dist) {
                    _best = _i;
                    _best_dist = _dist;
                }
            }
        }

        if (_best >= 0) {
            card_revealed[_best] = true;
            card_pop[_best] = 1;
            flips_used++;
            active_player = _actor;
            reveal_cooldown = 8;

            if (card_values[_best] == 0) {
                bowser_hits++;
            }

            if (flips_used >= card_changes) {
                minigame_state = "drop";
                climb_enabled = false;
                drop_timer = 0;

                if (variable_instance_exists(_actor, "is_climbing")) _actor.is_climbing = false;
                if (variable_instance_exists(_actor, "climb_x")) _actor.climb_x = 0;
                if (variable_instance_exists(_actor, "climb_y")) _actor.climb_y = 0;
                if (variable_instance_exists(_actor, "climb_moving")) _actor.climb_moving = false;
                if (variable_instance_exists(_actor, "gravity_normal")) _actor.grav = _actor.gravity_normal;
                if (variable_instance_exists(_actor, "yspd")) _actor.yspd = max(_actor.yspd, 0.75);
            }
        }
    }
}
else if (minigame_state == "drop") {
    var _actor = active_player;
    if (_actor == noone || !instance_exists(_actor)) _actor = _card_minigame_actor();

    if (_actor != noone) {
        if (variable_instance_exists(_actor, "is_climbing")) _actor.is_climbing = false;
        if (variable_instance_exists(_actor, "gravity_normal")) _actor.grav = _actor.gravity_normal;
        if (variable_instance_exists(_actor, "yspd")) _actor.yspd = max(_actor.yspd, 0.25);
    }

    drop_timer++;
    if (_actor == noone || (variable_instance_exists(_actor, "on_ground") && _actor.on_ground) || drop_timer >= room_speed * 2) {
        minigame_state = "results";
        result_timer = 0;
        reward_lives = max(0, card_changes - bowser_hits);
        result_lives_awarded = false;

        var _icon_done = card_changes * result_icon_step;
        var _bowser_done = _icon_done + bowser_hits * result_bowser_step;
        result_text_time = _bowser_done + room_speed * 2;
        result_return_time = result_text_time + room_speed * 5;
    }
}
else if (minigame_state == "results") {
    result_timer++;

    var _actor = active_player;
    if (_actor != noone && instance_exists(_actor)) {
        if (variable_instance_exists(_actor, "can_move")) _actor.can_move = false;
        if (variable_instance_exists(_actor, "xspd")) _actor.xspd = 0;
        if (variable_instance_exists(_actor, "yspd")) _actor.yspd = 0;
        if (variable_instance_exists(_actor, "wanted_xspd")) _actor.wanted_xspd = 0;
        if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;
    }

    if (!result_lives_awarded && result_timer >= result_text_time) {
        if (scr_multiplayer_active()) {
            var _reward_slot = (_actor != noone && instance_exists(_actor) && _actor.object_index == oDonkey_kong) ? 2 : 1;
            scr_coop_life_set(_reward_slot, scr_coop_life_get(_reward_slot) + reward_lives);
            if (_actor != noone && instance_exists(_actor) && variable_instance_exists(_actor, "life")) {
                _actor.life = scr_coop_life_get(_reward_slot);
            }
        } else {
            if (!variable_global_exists("life")) global.life = 0;
            global.life += reward_lives;
        }

        global.life_bar_shake_timer = max(variable_global_exists("life_bar_shake_timer") ? global.life_bar_shake_timer : 0, 16);
        global.life_bar_shake_power = 5;

        if (!scr_multiplayer_active() && instance_exists(oPlayer)) {
            with (oPlayer) {
                if (variable_instance_exists(id, "life")) life = global.life;
            }
        }

        result_lives_awarded = true;
    }

    if (!transition_started && result_timer >= result_return_time) {
        transition_started = true;

        var _room_asset = asset_get_index(string(return_room));
        if (_room_asset < 0) _room_asset = worldmap1;

        scr_room_music_stop_current();
        global.circle_transition_kind = "minigame_return";
        global.circle_transition_next_room = _room_asset;
        global.circle_transition_close_sprite = transition_in_level_round;
        global.circle_transition_open_sprite = transition_after_level_round;
        global.circle_transition_speed = 0.55;

        if (!instance_exists(oCircleTransition)) {
            instance_create_depth(0, 0, -1000000, oCircleTransition);
        }
    }
}
