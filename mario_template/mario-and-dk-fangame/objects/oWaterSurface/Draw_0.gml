shader_set(sh_water_surface);

var u_time = shader_get_uniform(sh_water_surface, "u_time");
shader_set_uniform_f(u_time, current_time / 1000);

draw_sprite_stretched(mer_full, 0, 0, 0, room_width, room_height);

shader_reset();
