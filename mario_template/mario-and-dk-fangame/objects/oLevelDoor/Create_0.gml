sprite_index = spr_level_door;
mask_index = spr_level_door;
image_speed = 0;
depth = -35;

if (!variable_instance_exists(id, "door_type")) door_type = 0;
if (!variable_instance_exists(id, "door_id")) door_id = "";
if (!variable_instance_exists(id, "target_door_id")) target_door_id = "";
if (!variable_instance_exists(id, "target_room")) target_room = "";
if (!variable_instance_exists(id, "target_music")) target_music = "";
if (!variable_instance_exists(id, "target_x")) target_x = 0;
if (!variable_instance_exists(id, "target_y")) target_y = 0;
if (!variable_instance_exists(id, "enter_distance")) enter_distance = 8;
if (!variable_instance_exists(id, "enter_frames")) enter_frames = 8;

pipe_type = clamp(round(door_type), 0, 1);
pipe_id = string(door_id);
target_pipe_id = string(target_door_id);
pipe_direction = "up";
pipe_enter_distance = max(0, enter_distance);
pipe_enter_frames = max(1, enter_frames);
pipe_entry_width = 46;
pipe_entry_depth = 22;
camera_travel_speed = 1;
door_cooldown = 0;
door_open_timer = 0;
door_open_amount = 0;
door_up_was_down = false;
