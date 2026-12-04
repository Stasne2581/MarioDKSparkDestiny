if ((variable_global_exists("start_menu_active") && global.start_menu_active)
    || (variable_global_exists("start_menu_fade_out_active") && global.start_menu_fade_out_active)) {
    floor_limit_state = 0;
    floor_limit_image = 0;
    floor_limit_target_floor = noone;
    global.floor_limit_transition_active = false;
    exit;
}

z = limit_z;

if (floor_limit_player == noone || !instance_exists(floor_limit_player)) {
    floor_limit_player = instance_find(oPlayer_world, 0);
}
var _player = floor_limit_player;
if (_player == noone) exit;

if (floor_limit_cooldown > 0) {
    floor_limit_cooldown--;
}

if (floor_limit_state == 0) {
    if (!global.floor_limit_transition_active && floor_limit_cooldown <= 0) {
        var _passed_limit = floor_limit_is_above ? (_player.z <= limit_z - limit_margin) : (_player.z >= limit_z + limit_margin);

        if (_passed_limit) {
            floor_limit_state = 1;
            floor_limit_image = 0;
            floor_limit_target_floor = scr_world_floor_nearest(_player.x, _player.y);
            global.floor_limit_transition_active = true;

            _player.xspd = 0;
            _player.yspd = 0;
            _player.zspd = 0;
        }
    }
} else if (floor_limit_state == 1) {
    floor_limit_image += transition_speed;

    if (floor_limit_image >= floor_limit_fade_in_frames) {
        var _target_floor = scr_world_floor_nearest(_player.x, _player.y);
        if (_target_floor == noone) _target_floor = floor_limit_target_floor;

        if (variable_instance_exists(_player, "last_safe_x")) {
            _player.x = _player.last_safe_x;
            _player.y = _player.last_safe_y;
            _player.z = _player.last_safe_z;
            _player.ground_z = _player.last_safe_z;
            _player.zspd = 0;
            _player.on_ground_z = true;
            _player.standing_z_platform = noone;
            _player.jump_cooldown = 6;
            _player.xspd = 0;
            _player.yspd = 0;
            global.height_player_z = _player.last_safe_z;
        } else {
            scr_world_floor_snap_player_to(_player, _target_floor, floor_snap_z_offset);
        }

        floor_limit_state = 2;
        floor_limit_image = 0;
    }
} else if (floor_limit_state == 2) {
    floor_limit_image += transition_speed;

    if (floor_limit_image >= floor_limit_fade_out_frames) {
        floor_limit_state = 0;
        floor_limit_image = 0;
        floor_limit_cooldown = max(1, room_speed div 2);
        floor_limit_target_floor = noone;
        global.floor_limit_transition_active = false;
    }
}
