if (scr_online_apply_remote_actor_state(id, "dk")) {
    exit;
}

if (!scr_multiplayer_active()
    && variable_global_exists("level_completed")
    && is_array(global.level_completed)
    && array_length(global.level_completed) > 0
    && global.level_completed[0] != 2) {
    global.noDK = true;
}

if (!scr_multiplayer_active() && variable_global_exists("noDK") && global.noDK) {
    instance_destroy();
    exit;
}

if (variable_global_exists("world_map_paused") && global.world_map_paused) {
    image_speed = 0;
    exit;
}

if (scr_multiplayer_active()) {
    coop_player_slot = scr_coop_actor_input_slot("dk");
    scr_multiplayer_apply_player_input(coop_player_slot, "dk");
    movements_and_inputs();

    var nx = x + xspd;
    var ny = y + yspd;
    var layer_obj = oWall;

    if (variable_global_exists("collisions_layer")) {
        if (global.collisions_layer == 1) {
            layer_obj = oWall_event_world1;
        } else if (global.collisions_layer == 2) {
            layer_obj = oWall_2;
        }
    }

    if (!place_meeting(nx, y, layer_obj)
        && !scr_world_floor_blocks_player_at(id, nx, y)
        && !scr_world_qblock_blocks_player_at(id, nx, y)) {
        x = nx;
    } else {
        xspd = 0;
    }

    if (!place_meeting(x, ny, layer_obj)
        && !scr_world_floor_blocks_player_at(id, x, ny)
        && !scr_world_qblock_blocks_player_at(id, x, ny)) {
        y = ny;
    } else {
        yspd = 0;
    }

    scr_world_player_unstuck_from_wall(96, 2);
    mario_jump();
    scr_world_qblock_try_hit_from_actor(id);

    facing_left = facing < 0;
    var _move_amount_coop = point_distance(0, 0, xspd, yspd);
    var _airborne_coop = (variable_instance_exists(id, "is_jumping") && is_jumping)
        || (variable_instance_exists(id, "on_ground_z") && !on_ground_z)
        || abs(zspd) > 0.1;

    if (_airborne_coop) {
        var _jump_sprite_coop = facing_left ? dk_jump_l : dk_jump;
        if (sprite_index != _jump_sprite_coop) {
            sprite_index = _jump_sprite_coop;
            image_index = 0;
        }
        image_speed = 0.25;
    } else if (_move_amount_coop > 0.1) {
        var _run_sprite_coop = facing_left ? dk_run_l : dk_run;
        if (sprite_index != _run_sprite_coop) {
            sprite_index = _run_sprite_coop;
            image_index = 0;
        }
        image_speed = 0.45;
    } else {
        var _idle_sprite_coop = facing_left ? dk_idle_l : dk_idle;
        if (sprite_index != _idle_sprite_coop) {
            sprite_index = _idle_sprite_coop;
            image_index = 0;
        }
        image_speed = 0.2;
    }

    scr_online_send_actor_state("dk", id);
    exit;
}

var _player = instance_find(oPlayer_world, 0);
if (_player == noone) {
    image_speed = 0;
    exit;
}

if (!variable_instance_exists(id, "follow_buffer")) follow_buffer = [];
if (!variable_instance_exists(id, "follow_delay")) follow_delay = 15;
if (!variable_instance_exists(id, "follow_y_offset")) follow_y_offset = -1;
if (!variable_instance_exists(id, "z")) z = variable_global_exists("height_player_z") ? global.height_player_z : 499;
if (!variable_instance_exists(id, "facing_left")) facing_left = false;

var _player_z = variable_instance_exists(_player, "z") ? _player.z : z;
var _player_facing_left = variable_instance_exists(_player, "facing") && _player.facing < 0;
var _player_is_jumping = variable_instance_exists(_player, "is_jumping") && _player.is_jumping;
var _player_on_ground_z = !variable_instance_exists(_player, "on_ground_z") || _player.on_ground_z;

array_push(follow_buffer, {
    x: _player.x,
    y: _player.y + follow_y_offset,
    z: _player_z,
    facing_left: _player_facing_left,
    is_jumping: _player_is_jumping,
    on_ground_z: _player_on_ground_z
});

if (array_length(follow_buffer) <= follow_delay) {
    exit;
}

var _target = follow_buffer[0];
array_delete(follow_buffer, 0, 1);

var _old_x = x;
var _old_y = y;
var _old_z = z;

x = _target.x;
y = _target.y;
z = _target.z;
xspd = x - _old_x;
yspd = y - _old_y;
zspd = z - _old_z;

if (abs(xspd) > 0.05) {
    facing_left = xspd < 0;
} else {
    facing_left = _target.facing_left;
}

var _move_amount = point_distance(_old_x, _old_y, x, y);
var _airborne = _target.is_jumping || !_target.on_ground_z || abs(zspd) > 0.1;

if (_airborne) {
    var _jump_sprite = facing_left ? dk_jump_l : dk_jump;
    if (sprite_index != _jump_sprite) {
        sprite_index = _jump_sprite;
        image_index = 0;
    }
    image_speed = 0.25;
} else if (_move_amount > 0.1) {
    var _run_sprite = facing_left ? dk_run_l : dk_run;
    if (sprite_index != _run_sprite) {
        sprite_index = _run_sprite;
        image_index = 0;
    }
    image_speed = 0.45;
} else {
    var _idle_sprite = facing_left ? dk_idle_l : dk_idle;
    if (sprite_index != _idle_sprite) {
        sprite_index = _idle_sprite;
        image_index = 0;
    }
    image_speed = 0.2;
}
