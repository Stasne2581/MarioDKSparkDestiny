shader_set(sh_water_depth);

var u_time = shader_get_uniform(sh_water_depth, "u_time");
shader_set_uniform_f(u_time, current_time / 1000);

// Dessine le sprite du fond d’eau
draw_sprite_stretched(mer6, 0, 0, 0, room_width, room_height);

shader_reset();
