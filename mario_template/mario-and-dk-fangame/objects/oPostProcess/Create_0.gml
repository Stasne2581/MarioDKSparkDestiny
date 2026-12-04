depth = 1000000;

application_surface_draw_enable(false);

if (!variable_instance_exists(id, "shader_mode")) shader_mode = 1;
if (!variable_instance_exists(id, "effect_intensity")) effect_intensity = 1;

if (room == worldmap1) shader_mode = 3;
if (room == worldmap1) global.world_map_shadows_enabled = true;

if (!variable_instance_exists(id, "cloud_strength")) cloud_strength = 0.46;
if (!variable_instance_exists(id, "sunny_strength")) sunny_strength = 1;

scr_game_options_ensure();

weather_post_time = shader_get_uniform(sh_weather_post, "u_time");
weather_post_resolution = shader_get_uniform(sh_weather_post, "u_resolution");
weather_post_intensity = shader_get_uniform(sh_weather_post, "u_intensity");
weather_post_cloud_strength = shader_get_uniform(sh_weather_post, "u_cloud_strength");
weather_post_vignette_strength = shader_get_uniform(sh_weather_post, "u_vignette_strength");
weather_post_saturation = shader_get_uniform(sh_weather_post, "u_saturation");
weather_post_brightness = shader_get_uniform(sh_weather_post, "u_brightness");



sunny_post_time = shader_get_uniform(sh_sunny_post, "u_time");
sunny_post_resolution = shader_get_uniform(sh_sunny_post, "u_resolution");
sunny_post_intensity = shader_get_uniform(sh_sunny_post, "u_intensity");
sunny_post_saturation = shader_get_uniform(sh_sunny_post, "u_saturation");
sunny_post_warmth = shader_get_uniform(sh_sunny_post, "u_warmth");
sunny_post_bloom = shader_get_uniform(sh_sunny_post, "u_bloom");

sunset_post_time = shader_get_uniform(sh_sunset_post, "u_time");
sunset_post_resolution = shader_get_uniform(sh_sunset_post, "u_resolution");
sunset_post_intensity = shader_get_uniform(sh_sunset_post, "u_intensity");
