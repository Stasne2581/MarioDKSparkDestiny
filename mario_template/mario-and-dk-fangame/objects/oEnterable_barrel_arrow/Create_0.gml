if (!variable_instance_exists(id, "barrel_direction")) barrel_direction = "N";
if (!variable_instance_exists(id, "barrel_type")) barrel_type = 0;
if (!variable_instance_exists(id, "barrel_launch_speed")) barrel_launch_speed = 12;
if (!variable_instance_exists(id, "auto_fire_seconds")) auto_fire_seconds = 0.75;

barrel_type = clamp(floor(barrel_type), 0, 2);

switch (barrel_type) {
    case 1: sprite_index = barrel_arrow_type1; break;
    case 2: sprite_index = barrel_arrow_type2; break;
    default: sprite_index = barrel_arrow_type0; break;
}

image_speed = 0;
image_angle = scr_barrel_sprite_angle(barrel_direction);
