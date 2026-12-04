image_speed = 0;
mask_index = spr_level_pipe;
piranha_instance = noone;

if (!variable_instance_exists(id, "pipe_color")) pipe_color = 0;
if (!variable_instance_exists(id, "pipe_direction")) pipe_direction = "down";
if (!variable_instance_exists(id, "piranha")) piranha = 0;
if (!variable_instance_exists(id, "pipe_entry_width")) pipe_entry_width = 36;
if (!variable_instance_exists(id, "pipe_entry_depth")) pipe_entry_depth = 22;

var _frame_count = max(1, sprite_get_number(spr_level_pipe));
image_index = clamp(round(pipe_color), 0, _frame_count - 1);
