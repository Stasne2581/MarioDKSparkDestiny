function scr_mario_record_follow_frame() {
    if (!variable_instance_exists(id, "action_buffer")) action_buffer = [];

    var action = {
        x: x,
        y: y,
        xspd: variable_instance_exists(id, "xspd") ? xspd : 0,
        yspd: variable_instance_exists(id, "yspd") ? yspd : 0,
        moveDir: variable_instance_exists(id, "moveDir") ? moveDir : 0,
        facing_left: variable_instance_exists(id, "going_left") && going_left,
        on_ground: variable_instance_exists(id, "on_ground") && on_ground,
        air_attack_type: variable_instance_exists(id, "air_attack_type") ? air_attack_type : "",
        sprite_index: sprite_index,
        image_index: image_index,
        image_speed: image_speed,
        leaf_flying: variable_instance_exists(id, "leaf_flying") && leaf_flying,
        leaf_gliding: variable_instance_exists(id, "leaf_gliding") && leaf_gliding,
        jump_pressed: variable_global_exists("key_jump_pressed") && global.key_jump_pressed,
        jump_held: variable_global_exists("key_jump_held") && global.key_jump_held,
        jump_released: variable_global_exists("key_jump_released") && global.key_jump_released,
        crouch_pressed: variable_global_exists("key_crouch_pressed") && global.key_crouch_pressed,
        crouch_held: variable_global_exists("key_crouch_held") && global.key_crouch_held,
        crouch_released: variable_global_exists("key_crouch_released") && global.key_crouch_released,
        up: variable_global_exists("key_up") && global.key_up,
        down: variable_global_exists("key_down") && global.key_down,
        left: variable_global_exists("key_left") && global.key_left,
        right: variable_global_exists("key_right") && global.key_right,
        dive: variable_global_exists("key_dive") && global.key_dive,
        sprint_held: variable_global_exists("key_sprint_held") && global.key_sprint_held
    };

    array_push(action_buffer, action);

    var max_buffer = max(90, delay_frames + 45);
    if (array_length(action_buffer) > max_buffer) {
        array_delete(action_buffer, 0, array_length(action_buffer) - max_buffer);
    }
}

function scr_dk_restore_follow_globals(_old) {
    global.key_left = _old.left;
    global.key_right = _old.right;
    global.key_up = _old.up;
    global.key_down = _old.down;
    global.key_jump_pressed = _old.jump_pressed;
    global.key_jump_held = _old.jump_held;
    global.key_jump_released = _old.jump_released;
    global.key_crouch_pressed = _old.crouch_pressed;
    global.key_crouch_held = _old.crouch_held;
    global.key_crouch_released = _old.crouch_released;
    global.key_dive = _old.dive;
    global.key_sprint_held = _old.sprint_held;
}

function scr_follow_action_get(_action, _name, _fallback) {
    if (is_struct(_action) && variable_struct_exists(_action, _name)) {
        return variable_struct_get(_action, _name);
    }

    return _fallback;
}

function follow_dk() {
    if (scr_multiplayer_active()) return false;

    var mario_bros = instance_find(oPlayer, 0);
    if (mario_bros == noone) return false;
    if (!variable_instance_exists(mario_bros, "action_buffer")) return false;

    var len = array_length(mario_bros.action_buffer);
    if (len <= delay_frames) return false;

    var idx = len - delay_frames - 1;
    if (idx < 0) idx = 0;
    if (idx >= len) return false;

    var action = mario_bros.action_buffer[idx];
    if (!is_struct(action)) return false;

    if (!variable_struct_exists(action, "x") || !variable_struct_exists(action, "y")) {
        return false;
    }

    x = scr_follow_action_get(action, "x", x);
    y = scr_follow_action_get(action, "y", y);
    xspd = scr_follow_action_get(action, "xspd", 0);
    yspd = scr_follow_action_get(action, "yspd", 0);
    moveDir = scr_follow_action_get(action, "moveDir", 0);
    on_ground = scr_follow_action_get(action, "on_ground", false);
    going_left = scr_follow_action_get(action, "facing_left", going_left);
    facing_left = going_left;

    is_rolling = false;
    is_punching = false;
    roll_timer = 0;
    roll_speed = 0;
    tp_falling = false;
    air_attack_type = "";
    is_air_attacking = false;
    is_diving = false;
    image_angle = 0;
    if (variable_instance_exists(id, "invincible")) invincible = false;

    var action_air = scr_follow_action_get(action, "air_attack_type", "");
    leaf_flying = scr_follow_action_get(action, "leaf_flying", false);
    leaf_gliding = scr_follow_action_get(action, "leaf_gliding", false);
    var target_sprite;

    if (!on_ground) {
        target_sprite = going_left ? dk_jump_l : dk_jump;
        jump_state = yspd < 0 ? "jump_start" : "fall";
    } else if (action_air == "ground_pound" || action_air == "ground_pound_idle") {
        target_sprite = going_left ? dk_idle_l : dk_idle;
        jump_state = "idle";
    } else if (abs(xspd) > 0.1 || moveDir != 0) {
        target_sprite = going_left ? dk_run_l : dk_run;
        jump_state = "run";
    } else {
        target_sprite = going_left ? dk_idle_l : dk_idle;
        jump_state = "idle";
    }

    if (scr_leaf_power_actor_enabled()) {
        var _leaf_air = leaf_flying || leaf_gliding || !on_ground;
        target_sprite = _leaf_air
            ? (going_left ? spr_leaf_dk_fly_l : spr_leaf_dk_fly)
            : (going_left ? spr_leaf_dk_l : spr_leaf_dk);
    }

    if (sprite_index != target_sprite) {
        sprite_index = target_sprite;
        image_index = 0;
    }

    var frame_count = sprite_get_number(sprite_index);
    if (frame_count > 0) {
        image_index = clamp(scr_follow_action_get(action, "image_index", image_index), 0, frame_count - 1);
    }

    image_speed = scr_follow_action_get(action, "image_speed", image_speed);
    return true;
}

function scr_dk_launch_place_mario(_dk, _mario) {
    if (_dk == noone || _mario == noone) return;
    if (!instance_exists(_dk) || !instance_exists(_mario)) return;

    var launch_left = variable_instance_exists(_dk, "dk_launch_locked_left") ? _dk.dk_launch_locked_left : _dk.going_left;
    var back_dir = launch_left ? 1 : -1;
    _mario.x = _dk.x + back_dir * 22;
    _mario.y = _dk.y - 20;
    _mario.xspd = 0;
    _mario.yspd = 0;
    _mario.wanted_xspd = 0;
    _mario.wanted_yspd = 0;
    _mario.going_left = launch_left;
    _mario.image_alpha = 1;
    _mario.dk_launch_aiming = true;
    _mario.dk_launched_by_dk = false;
    _mario.mario_is_controlled = false;
    _mario.sprite_index = launch_left ? mario_idle_l : mario_idle;
    _mario.image_speed = 0.2;
    _mario.image_angle = 0;
}

function scr_dk_launch_request_wait() {
    var mario_bros = instance_find(oPlayer, 0);
    if (mario_bros == noone) return false;

    dk_launch_waiting_mario = true;
    dk_launch_wait_timer = 0;
    dk_launch_locked_left = going_left;
    dk_launch_aiming = false;
    xspd = 0;
    yspd = 0;
    wanted_xspd = 0;
    wanted_yspd = 0;
    is_rolling = false;
    roll_timer = 0;
    is_punching = false;
    dk_punch_timer = 0;
    if (variable_instance_exists(id, "invincible")) invincible = false;
    return true;
}

function scr_dk_launch_update_wait() {
    if (!variable_instance_exists(id, "dk_launch_waiting_mario")) dk_launch_waiting_mario = false;
    if (!dk_launch_waiting_mario) return false;

    dk_launch_wait_timer++;
    xspd = 0;
    yspd = 0;
    wanted_xspd = 0;
    wanted_yspd = 0;
    is_rolling = false;
    roll_timer = 0;
    is_punching = false;
    dk_punch_timer = 0;

    var mario_bros = instance_find(oPlayer, 0);
    if (mario_bros == noone || !instance_exists(mario_bros)) {
        dk_launch_waiting_mario = false;
        return false;
    }

    if (scr_coop_actor_is_out(mario_bros)) {
        return true;
    }

    if (point_distance(x, y, mario_bros.x, mario_bros.y) <= 48 || place_meeting(x, y, oPlayer)) {
        dk_launch_waiting_mario = false;
        scr_dk_launch_start_aim();
    }

    return true;
}

function scr_dk_launch_start_aim() {
    var mario_bros = instance_find(oPlayer, 0);
    if (mario_bros == noone) return false;

    dk_launch_waiting_mario = false;
    dk_launch_aiming = true;
    dk_launch_angle = 0;
    dk_launch_angle_dir = 1;
    dk_launch_power = 5.8;
    dk_launch_locked_left = going_left;
    dk_launch_aim_snd = audio_play_sound(aim_snd, 20, true);
    scr_dk_launch_place_mario(id, mario_bros);
    return true;
}

function scr_dk_launch_cancel() {
    if (variable_instance_exists(id, "dk_launch_waiting_mario")) dk_launch_waiting_mario = false;
    if (variable_instance_exists(id, "dk_launch_aiming")) dk_launch_aiming = false;
    if (variable_instance_exists(id, "dk_launch_wait_timer")) dk_launch_wait_timer = 0;
    if (variable_instance_exists(id, "dk_waiting_for_mario_land")) dk_waiting_for_mario_land = false;
    if (variable_instance_exists(id, "dk_launch_aim_snd") && dk_launch_aim_snd != -1) {
        audio_stop_sound(dk_launch_aim_snd);
        dk_launch_aim_snd = -1;
    }

    var mario_bros = instance_find(oPlayer, 0);
    if (mario_bros != noone && instance_exists(mario_bros)) {
        if (variable_instance_exists(mario_bros, "dk_launch_aiming")) mario_bros.dk_launch_aiming = false;
        if (variable_instance_exists(mario_bros, "dk_launched_by_dk")) mario_bros.dk_launched_by_dk = false;
        if (variable_instance_exists(mario_bros, "mario_is_controlled")) mario_bros.mario_is_controlled = false;
        if (variable_instance_exists(mario_bros, "can_move")) mario_bros.can_move = true;
        if (variable_instance_exists(mario_bros, "dk_throw_bounce_count")) mario_bros.dk_throw_bounce_count = 0;
        if (variable_instance_exists(mario_bros, "dk_throw_timer")) mario_bros.dk_throw_timer = 0;
        mario_bros.image_alpha = 1;
        mario_bros.image_angle = 0;
    }

    dk_is_controlled = true;
    xspd = 0;
    yspd = 0;
    wanted_xspd = 0;
    wanted_yspd = 0;
    return true;
}

function scr_dk_launch_update_aim() {
    if (!variable_instance_exists(id, "dk_launch_aiming")) dk_launch_aiming = false;
    if (!dk_launch_aiming) return false;

    var mario_bros = instance_find(oPlayer, 0);
    if (mario_bros == noone) {
        dk_launch_aiming = false;
        return false;
    }

    if (!variable_instance_exists(id, "dk_launch_angle")) dk_launch_angle = 0;
    if (!variable_instance_exists(id, "dk_launch_angle_dir")) dk_launch_angle_dir = 1;
    if (!variable_instance_exists(id, "dk_launch_power")) dk_launch_power = 5.8;

    scr_dk_launch_place_mario(id, mario_bros);

    dk_launch_angle += dk_launch_angle_dir * 1.8;
    if (dk_launch_angle >= 45) {
        dk_launch_angle = 45;
        dk_launch_angle_dir = -1;
    } else if (dk_launch_angle <= -45) {
        dk_launch_angle = -45;
        dk_launch_angle_dir = 1;
    }

    if (variable_global_exists("key_ability_dk") && global.key_ability_dk) {
        if (variable_instance_exists(id, "dk_launch_aim_snd") && dk_launch_aim_snd != -1) {
            audio_stop_sound(dk_launch_aim_snd);
            dk_launch_aim_snd = -1;
        }
        audio_play_sound(aim_sumbit_snd, 20, false);

        var launch_left = variable_instance_exists(id, "dk_launch_locked_left") ? dk_launch_locked_left : going_left;
        var launch_dir = launch_left ? 180 - dk_launch_angle : dk_launch_angle;
        var launch_xspd = lengthdir_x(dk_launch_power, launch_dir);
        var launch_yspd = lengthdir_y(dk_launch_power, launch_dir);

        mario_bros.dk_launch_aiming = false;
        mario_bros.dk_launched_by_dk = true;
        mario_bros.mario_is_controlled = true;
        mario_bros.can_move = true;
        mario_bros.air_attack_type = "";
        mario_bros.is_air_attacking = false;
        mario_bros.is_diving = false;
        mario_bros.dive_initialized = false;
        mario_bros.xspd = launch_xspd;
        mario_bros.yspd = launch_yspd;
        mario_bros.wanted_xspd = launch_xspd;
        mario_bros.wanted_yspd = launch_yspd;
        mario_bros.on_ground = false;
        mario_bros.canJump = 0;
        mario_bros.going_left = launch_left;
        mario_bros.sprite_index = launch_left ? mario_roll_l : mario_roll;
        mario_bros.image_index = 0;
        mario_bros.image_speed = 0.8;
        mario_bros.image_angle = 0;
        mario_bros.dk_throw_bounce_count = 0;
        mario_bros.dk_throw_timer = 0;
        mario_bros.dk_throw_roll_angle = 0;

        if (variable_instance_exists(mario_bros, "action_buffer")) {
            mario_bros.action_buffer = [];
            for (var i = 0; i <= delay_frames; i++) {
                array_push(mario_bros.action_buffer, {
                    x: x,
                    y: y,
                    xspd: xspd,
                    yspd: yspd,
                    moveDir: 0,
                    facing_left: launch_left,
                    on_ground: on_ground,
                    air_attack_type: "",
                    sprite_index: sprite_index,
                    image_index: image_index,
                    image_speed: image_speed
                });
            }
        }

        dk_is_controlled = false;
        going_left = launch_left;
        is_rolling = false;
        roll_timer = 0;
        is_punching = false;
        dk_punch_timer = 0;

        audio_play_sound(dive_sfx, 20, false, 10);
        dk_launch_aiming = false;
        return true;
    }

    return true;
}

function scr_mario_dk_launch_step() {
    if (!variable_instance_exists(id, "dk_launch_aiming")) dk_launch_aiming = false;
    if (!variable_instance_exists(id, "dk_launched_by_dk")) dk_launched_by_dk = false;

    if (dk_launch_aiming) {
        xspd = 0;
        yspd = 0;
        wanted_xspd = 0;
        wanted_yspd = 0;
        return true;
    }

    if (dk_launched_by_dk) {
        mario_is_controlled = true;

        if (!variable_instance_exists(id, "dk_throw_bounce_count")) dk_throw_bounce_count = 0;
        if (!variable_instance_exists(id, "dk_throw_timer")) dk_throw_timer = 0;
        if (!variable_instance_exists(id, "dk_throw_roll_angle")) dk_throw_roll_angle = 0;

        dk_throw_timer++;

        var _jump_pressed = variable_global_exists("key_jump_pressed") && global.key_jump_pressed;
        if (_jump_pressed) {
            dk_launched_by_dk = false;
            dk_throw_bounce_count = 0;
            dk_throw_timer = 0;
            image_angle = 0;
            image_speed = 1;
            sprite_index = going_left ? mario_idle_l : mario_idle;
            return false;
        }

        if (dk_throw_timer > room_speed * 1) {
            dk_launched_by_dk = false;
            dk_throw_bounce_count = 0;
            dk_throw_timer = 0;
            image_angle = 0;
            image_speed = 1;
            yspd = 0;
            sprite_index = going_left ? mario_idle_l : mario_idle;
            return false;
        }

        var _old_x = x;
        var _old_y = y;

        x += xspd;
        y += yspd;

        var _hit_any = false;

        if (place_meeting(x, y, oWall) || place_meeting(x, y, Brick_block) || place_meeting(x, y, oQblock)) {
            var _check_h = place_meeting(x, _old_y, oWall) || place_meeting(x, _old_y, Brick_block) || place_meeting(x, _old_y, oQblock);
            var _check_v = place_meeting(_old_x, y, oWall) || place_meeting(_old_x, y, Brick_block) || place_meeting(_old_x, y, oQblock);

            if (_check_h && !_check_v) {
                x = _old_x;
                xspd = -xspd;
                _hit_any = true;
            } else if (_check_v && !_check_h) {
                y = _old_y;
                yspd = -yspd;
                _hit_any = true;
            } else {
                x = _old_x;
                y = _old_y;
                xspd = -xspd;
                yspd = -yspd;
                _hit_any = true;
            }

            if (_hit_any) dk_throw_bounce_count++;
        }

        if (dk_throw_bounce_count >= 3) {
            dk_launched_by_dk = false;
            dk_throw_bounce_count = 0;
            dk_throw_timer = 0;
            image_angle = 0;
            image_speed = 1;
            yspd = 0;
            sprite_index = going_left ? mario_idle_l : mario_idle;
            return false;
        }

        dk_throw_roll_angle += xspd > 0 ? -15 : (xspd < 0 ? 15 : (yspd > 0 ? -15 : 15));
        image_angle = dk_throw_roll_angle;

        sprite_index = going_left ? mario_roll_l : mario_roll;
        image_speed = 0.8;

        going_left = xspd < 0;

        wanted_xspd = xspd;
        wanted_yspd = yspd;

        return true;
    }

    return false;
}
