shader_set(sh_water);

var u_time = shader_get_uniform(sh_water, "u_time");
shader_set_uniform_f(u_time, current_time / 1000);

// -- OPTION ÉTAPE 5 : effet de transparence ou mouvement --
draw_set_alpha(0.9); // par ex. légère transparence
draw_self();
draw_set_alpha(1);

shader_reset();
