var _draw_z = variable_instance_exists(id, "z") ? z : 0;
if (!variable_instance_exists(id, "shadow_z_off")) shadow_z_off = 0;
if (!variable_instance_exists(id, "shadow_y_off_y")) shadow_y_off_y = 0;

scr_world_shadow_draw_flat_sprite(palm_tree, 0, x, y + shadow_y_off_y, _draw_z + shadow_z_off, image_angle, image_xscale, image_yscale, image_alpha, 0.45);
