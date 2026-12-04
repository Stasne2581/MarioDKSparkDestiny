if (!variable_instance_exists(id, "pulley_spacing")) pulley_spacing = 176;
if (!variable_instance_exists(id, "platform_spacing")) platform_spacing = 176;
if (!variable_instance_exists(id, "pulley_y_offset")) pulley_y_offset = -68;
if (!variable_instance_exists(id, "platform_y_offset")) platform_y_offset = -8;
if (!variable_instance_exists(id, "max_drop")) max_drop = 40;
if (!variable_instance_exists(id, "balance_speed")) balance_speed = 3;
if (!variable_instance_exists(id, "balance_accel")) balance_accel = 0.035;
if (!variable_instance_exists(id, "balance_drag")) balance_drag = 0.9;
if (!variable_instance_exists(id, "platform_xscale")) platform_xscale = 1;
if (!variable_instance_exists(id, "rider_snap")) rider_snap = 6;
if (!variable_instance_exists(id, "ball_rotate_speed")) ball_rotate_speed = 12;

balance_offset = 0;
balance_target = 0;
balance_velocity = 0;
ball_angle = 0;

left_platform = instance_create_depth(x - platform_spacing * 0.5, y + platform_y_offset, depth, oBalance_plat_collision);
left_platform.owner = id;
left_platform.side_index = -1;
left_platform.image_xscale = platform_xscale;
left_platform.image_yscale = 1;
left_platform.visible = false;

right_platform = instance_create_depth(x + platform_spacing * 0.5, y + platform_y_offset, depth, oBalance_plat_collision);
right_platform.owner = id;
right_platform.side_index = 1;
right_platform.image_xscale = platform_xscale;
right_platform.image_yscale = 1;
right_platform.visible = false;
