follow_delay = 20;
follow_buffer = [];
follow_y_offset = -1;
coop_player_slot = scr_multiplayer_active() ? scr_coop_actor_input_slot("dk") : 2;

sprite_index = dk_idle;
image_speed = 0.2;
image_xscale = 0.9;
image_yscale = 0.9;

facing_left = false;
facing = 1;
moverDir = 0;
moveSpd = 1.5;
xspd = 0;
yspd = 0;
zspd = 0;
z = variable_global_exists("height_player_z") ? global.height_player_z : 499;
floor_to_player_z = 200;
floor_height_step_margin = 2;
floor_height_step_ready = false;
ground_z = z;
on_ground_z = true;
zgrav = 0.2;
zjump = 4;
jump_move_t = 0;
jump_move_duration = 30;
jump_move_spd = 0;
jump_target_offset = 20;
jump_cooldown = 0;
is_jumping = false;
jump_timer = 0;
jump_duration = 160;
jump_start_x = 0;
jump_start_y = 0;
jump_start_z = 0;
jump_target_x = 0;
jump_target_y = 0;
jump_target_z = 0;
jump_height = 10;
world_jump_wait_release = false;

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

var _player = instance_find(oPlayer_world, 0);
if (_player != noone) {
    x = _player.x;
    y = _player.y + follow_y_offset;
    z = variable_instance_exists(_player, "z") ? _player.z : z;
    facing_left = variable_instance_exists(_player, "facing") && _player.facing < 0;
}

for (var i = 0; i < follow_delay; i++) {
    array_push(follow_buffer, {
        x: x,
        y: y,
        z: z,
        facing_left: facing_left,
        is_jumping: false,
        on_ground_z: true
    });
}
