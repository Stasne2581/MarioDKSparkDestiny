if (!variable_instance_exists(id, "respawn_seconds")) respawn_seconds = 2;
if (!variable_instance_exists(id, "require_leaf")) require_leaf = 1;
if (!variable_instance_exists(id, "flight_time_bonus")) flight_time_bonus = 2.5;

ring_active = true;
ring_respawn_timer = 0;
image_speed = 0;
image_alpha = 1;
