if (!variable_instance_exists(id, "limit_z")) {
    limit_z = 0;
}
if (!variable_instance_exists(id, "limit_margin")) limit_margin = 0;
if (!variable_instance_exists(id, "limit_direction")) limit_direction = "below";
if (!variable_instance_exists(id, "transition_speed")) transition_speed = 1.5;
if (!variable_instance_exists(id, "floor_snap_z_offset")) floor_snap_z_offset = 200;

z = limit_z;
floor_limit_state = 0;
floor_limit_image = 0;
floor_limit_cooldown = 0;
floor_limit_target_floor = noone;
floor_limit_player = noone;
floor_limit_is_above = (string_lower(string(limit_direction)) == "above" || string_lower(string(limit_direction)) == "haut" || string_lower(string(limit_direction)) == "up");
floor_limit_fade_in_frames = max(0, sprite_get_number(side_fade_in) - 1);
floor_limit_fade_out_frames = max(0, sprite_get_number(side_fade_out) - 1);

if (!variable_global_exists("floor_limit_transition_active")) {
    global.floor_limit_transition_active = false;
}
