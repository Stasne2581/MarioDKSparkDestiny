xspd = 0;
yspd = 0;
grav = 0.275;
termVel = 8;
walk_speed = 0.5;
shell_speed = 4;
shell_revive_time = room_speed * 8;
shell_move_grav = 0.14;
revive_turn_lock = 0;
revive_unstuck_pixels = 12;
bounce_sound_ref = 96;
bounce_sound_max = 320;
bounce_sound_factor = 1;
bounce_sound_gain = 10;

facing = -1; // commence vers la gauche
is_dead = false;
death_timer = 0;

hit_sfx_played = false;

controlled_oPlayer = true;
time_dispawn = room_speed * 2;
sprite_index = koopa_green_walk_l;
is_shell = false;
shell_timer = shell_revive_time;
is_shell_moving = false;
held_by = noone;
hold_offset_x = 12;
hold_offset_y = -10;
shell_ignore_player = noone;
shell_ignore_timer = 0;
shell_combo_owner = noone;
koopa_shell_combo = 0;
mask_index = spr_mask_goomba;

on_ground = false;
image_angle = 0;

if (!variable_instance_exists(id, "koopa_type")) koopa_type = 0;
if (!variable_instance_exists(id, "koopa_color")) koopa_color = 0;
if (!variable_instance_exists(id, "parakoopa_direction")) parakoopa_direction = "left";
if (!variable_instance_exists(id, "parakoopa_fly_axis")) parakoopa_fly_axis = "vertical";
if (!variable_instance_exists(id, "parakoopa_range")) parakoopa_range = 48;
if (!variable_instance_exists(id, "parakoopa_speed")) parakoopa_speed = 0.05;
if (!variable_instance_exists(id, "parakoopa_jump_power")) parakoopa_jump_power = 5;
if (!variable_instance_exists(id, "parakoopa_jump_interval_seconds")) parakoopa_jump_interval_seconds = 0.65;

koopa_type = clamp(round(koopa_type), 0, 1);
koopa_color = clamp(round(koopa_color), 0, 1);
parakoopa_start_x = x;
parakoopa_start_y = y;
parakoopa_phase = random(pi * 2);
parakoopa_jump_timer = irandom(max(1, round(parakoopa_jump_interval_seconds * room_speed)));

var _para_dir = string_lower(string(parakoopa_direction));
if (koopa_type == 1) {
    if (_para_dir == "right" || _para_dir == "droite" || _para_dir == "e") facing = 1;
    if (_para_dir == "left" || _para_dir == "gauche" || _para_dir == "o" || _para_dir == "w") facing = -1;
}
