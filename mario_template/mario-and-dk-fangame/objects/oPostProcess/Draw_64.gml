application_surface_draw_enable(false);

if (!surface_exists(application_surface))
{
    application_surface_draw_enable(true);
    exit;
}

var gui_w = display_get_gui_width();
var gui_h = display_get_gui_height();

if (gui_w <= 0) gui_w = surface_get_width(application_surface);
if (gui_h <= 0) gui_h = surface_get_height(application_surface);

var time_seconds = current_time * 0.001;
var mode = round(shader_mode);
var intensity = max(0, effect_intensity);

draw_set_color(c_white);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);
gpu_set_ztestenable(false);
gpu_set_zwriteenable(false);
gpu_set_alphatestenable(false);

if (os_type == os_switch)
{
    draw_surface_stretched(application_surface, 0, 0, gui_w, gui_h);

    if (mode == 1 && intensity > 0)
    {
        draw_set_color(make_color_rgb(103, 111, 123));
        draw_set_alpha(0.050 * intensity);
        draw_rectangle(0, 0, gui_w, gui_h, false);
    }
    else if (mode == 2 && intensity > 0)
    {
        draw_set_color(make_color_rgb(255, 206, 138));
        draw_set_alpha(0.045 * clamp(sunny_strength * intensity, 0, 1));
        draw_rectangle(0, 0, gui_w, gui_h, false);
    }
    else if (mode == 3 && intensity > 0)
    {
        draw_set_color(make_color_rgb(235, 140, 60));
        draw_set_alpha(0.06 * intensity);
        draw_rectangle(0, 0, gui_w, gui_h, false);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    gpu_set_blendmode(bm_normal);
    gpu_set_alphatestenable(true);
    gpu_set_zwriteenable(true);
    gpu_set_ztestenable(true);
    scr_android_controls_draw_gui();
    exit;
}

if (mode == 1)
{
    shader_set(sh_weather_post);
    shader_set_uniform_f(weather_post_time, time_seconds);
    shader_set_uniform_f(weather_post_resolution, gui_w, gui_h);
    shader_set_uniform_f(weather_post_intensity, 0.68 * intensity);
    shader_set_uniform_f(weather_post_cloud_strength, cloud_strength * intensity);
    shader_set_uniform_f(weather_post_vignette_strength, 0.20 * intensity);
    shader_set_uniform_f(weather_post_saturation, lerp(1, 0.86, clamp(intensity, 0, 1)));
    shader_set_uniform_f(weather_post_brightness, lerp(1, 0.97, clamp(intensity, 0, 1)));
    draw_surface_stretched(application_surface, 0, 0, gui_w, gui_h);
    shader_reset();


}
else if (mode == 2)
{
    var sunny_amount = clamp(sunny_strength * intensity, 0, 1);

    shader_set(sh_sunny_post);
    shader_set_uniform_f(sunny_post_time, time_seconds);
    shader_set_uniform_f(sunny_post_resolution, gui_w, gui_h);
    shader_set_uniform_f(sunny_post_intensity, sunny_strength * intensity);
    shader_set_uniform_f(sunny_post_saturation, lerp(1, 1.04, sunny_amount));
    shader_set_uniform_f(sunny_post_warmth, 0.95 * sunny_strength * intensity);
    shader_set_uniform_f(sunny_post_bloom, 0.16 * sunny_strength * intensity);
    draw_surface_stretched(application_surface, 0, 0, gui_w, gui_h);
    shader_reset();
}
else if (mode == 3)
{
    shader_set(sh_sunset_post);
    shader_set_uniform_f(sunset_post_time, time_seconds);
    shader_set_uniform_f(sunset_post_resolution, gui_w, gui_h);
    shader_set_uniform_f(sunset_post_intensity, intensity);
    draw_surface_stretched(application_surface, 0, 0, gui_w, gui_h);
    shader_reset();
}
else
{
    draw_surface_stretched(application_surface, 0, 0, gui_w, gui_h);
}

draw_set_alpha(1);
draw_set_color(c_white);
gpu_set_blendmode(bm_normal);
gpu_set_alphatestenable(true);
gpu_set_zwriteenable(true);
gpu_set_ztestenable(true);
scr_android_controls_draw_gui();
