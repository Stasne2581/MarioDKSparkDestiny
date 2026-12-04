function mario_jump() {
    var default_ground_z = 499;
    var floor_to_player_z = 200;

    if (!variable_instance_exists(id, "standing_z_platform")) standing_z_platform = noone;

    var platform1 = instance_place(x, y, oPlat_3d);
    var floor1 = noone;
    var touching_platform_floor = false;
    var next_ground_z = default_ground_z;

    if (platform1 != noone && variable_instance_exists(platform1, "height_ground_z")) {
        var _platform_ground_z = platform1.height_ground_z + floor_to_player_z;
        var _min_stand_height = 0;

        if (variable_instance_exists(platform1, "platform_min_stand_height")) {
            _min_stand_height = platform1.platform_min_stand_height;
        }

        var _below_platform = z - _platform_ground_z;
        var _already_on_platform = (standing_z_platform == platform1) && on_ground_z;

        if (_already_on_platform || _below_platform <= _min_stand_height) {
            floor1 = platform1;
            touching_platform_floor = true;
            next_ground_z = _platform_ground_z;
        }
    }

    if (floor1 == noone) {
        var _floor_list = ds_list_create();
        var _floor_count = collision_rectangle_list(
            bbox_left,
            bbox_top,
            bbox_right,
            bbox_bottom,
            floor_height,
            false,
            true,
            _floor_list,
            false
        );
        var _best_ground_z = 1000000000;
        var _step_margin = variable_instance_exists(id, "floor_height_step_margin") ? floor_height_step_margin : 2;
        var _current_ground_z = variable_instance_exists(id, "ground_z") ? ground_z : default_ground_z;
        var _height_step_ready = variable_instance_exists(id, "floor_height_step_ready") && floor_height_step_ready;

        for (var _floor_i = 0; _floor_i < _floor_count; _floor_i++) {
            var _candidate_floor = _floor_list[| _floor_i];

            if (_candidate_floor == noone) continue;
            if (_candidate_floor.object_index == oPlat_3d) continue;
            if (!variable_instance_exists(_candidate_floor, "height_ground_z")) continue;
            if (!scr_world_floor_active_for_z(_candidate_floor, z)) continue;

            var _candidate_ground_z = _candidate_floor.height_ground_z + floor_to_player_z;
            if (!_height_step_ready) {
                floor1 = _candidate_floor;
                _best_ground_z = _candidate_ground_z;
                break;
            }

            var _candidate_is_higher = _height_step_ready && _candidate_ground_z < _current_ground_z - _step_margin;
            var _can_reach_candidate = !_candidate_is_higher || z <= _candidate_ground_z + _step_margin;

            if (_can_reach_candidate && _candidate_ground_z < _best_ground_z) {
                floor1 = _candidate_floor;
                _best_ground_z = _candidate_ground_z;
            }
        }

        ds_list_destroy(_floor_list);
    }

    var touching_floor = (floor1 != noone);
    var touching_level_bubble = place_meeting(x, y, oLevel_bubble_parent);

    if (touching_floor && variable_instance_exists(floor1, "height_ground_z")) {
        next_ground_z = floor1.height_ground_z + floor_to_player_z;
        floor_height_step_ready = true;
    }

    ground_z = next_ground_z;
    var stick_to_platform = touching_platform_floor && (standing_z_platform == floor1) && on_ground_z && zspd >= 0;

    if (jump_cooldown > 0) {
        jump_cooldown--;
    }

    if (on_ground_z) {
        if (z < ground_z && !stick_to_platform) {
            on_ground_z = false;
            zspd = max(0, zspd);
            standing_z_platform = noone;
        } else {
            if (z > ground_z || stick_to_platform) {
                z = ground_z;
            }

            if (variable_instance_exists(id, "last_safe_x")) {
                last_safe_x = x;
                last_safe_y = y;
                last_safe_z = z;
            }

            zspd = 0;

            var _is_world = (object_index == oPlayer_world || object_index == oDonkey_kong_world);

            var _jump_held_direct = _is_world
                ? (variable_global_exists("key_world_jump_held") && global.key_world_jump_held)
                : (variable_global_exists("key_jump_held")
                    ? global.key_jump_held
                    : (keyboard_check(ord("Z")) || scr_gamepad_button_check(gp_face1)));
            if (variable_instance_exists(id, "world_jump_wait_release") && world_jump_wait_release) {
                if (!_jump_held_direct) {
                    world_jump_wait_release = false;
                    
                }
            }

            var jump_pressed = false;
            if (!variable_instance_exists(id, "world_jump_wait_release") || !world_jump_wait_release) {
                jump_pressed = _is_world
                    ? (variable_global_exists("key_world_jump_pressed") && global.key_world_jump_pressed)
                    : (variable_global_exists("key_jump_pressed")
                        ? global.key_jump_pressed
                        : (keyboard_check_pressed(ord("Z")) || scr_gamepad_button_check_pressed(gp_face1)));
            }

            if (touching_floor && !touching_level_bubble && jump_pressed && jump_cooldown <= 0) {
                if (variable_instance_exists(id, "last_safe_x")) {
                    last_safe_x = x;
                    last_safe_y = y;
                    last_safe_z = z;
                }
                zspd = -abs(zjump);
                on_ground_z = false;
                standing_z_platform = noone;
                if (_is_world) audio_play_sound(jump, 1, false);
            } else {
                standing_z_platform = touching_platform_floor ? floor1 : noone;
            }
        }
    }

    if (!on_ground_z) {
        var _prev_z = z;

        z += zspd;
        zspd += zgrav;

        var _can_land = (zspd >= 0 && z >= ground_z);
        if (touching_platform_floor) {
            _can_land = _can_land && (zspd >= 0);
        }

        if (_can_land) {
            z = ground_z;
            zspd = 0;
            on_ground_z = true;
            jump_cooldown = 6;
            standing_z_platform = touching_platform_floor ? floor1 : noone;
        }
    }

    var can_snap_to_ground = !(touching_platform_floor && !on_ground_z && zspd < 0);

    if (z > ground_z && can_snap_to_ground) {
        z = ground_z;
        zspd = 0;
        on_ground_z = true;
        standing_z_platform = touching_platform_floor ? floor1 : noone;
    }

    global.height_player_z = z;
}
