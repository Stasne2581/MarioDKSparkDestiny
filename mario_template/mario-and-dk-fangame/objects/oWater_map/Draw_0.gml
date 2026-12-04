if (variable_global_exists("start_menu_fade_out_active") && global.start_menu_fade_out_active) {
    exit;
}

// Matrice 3D
water_z = height_ground_z;
z = height_ground_z;

if (os_type == os_switch) {
    var _draw_x = x;
    var _draw_y = y;
    var _draw_z = scr_map3d_get_z(id);
    var _comp_x = 0;
    var _comp_y = 0;
    var _comp_z = 0;

    if (variable_instance_exists(id, "editor_3d_x_offset")) _draw_x += editor_3d_x_offset;
    if (variable_instance_exists(id, "editor_3d_y_offset")) _draw_y += editor_3d_y_offset;
    if (variable_instance_exists(id, "editor_3d_z_offset")) _draw_z += editor_3d_z_offset;

    gpu_set_zwriteenable(false);
    gpu_set_tex_filter(false);
    matrix_set(matrix_world, matrix_build(_draw_x + _comp_x, _draw_y + _comp_y, _draw_z + _comp_z, 0, 0, 0, 1, 1, 1));
    draw_sprite_ext(sprite_index, 0, 0, 0, image_xscale, image_yscale, 0, c_white, image_alpha);
    matrix_set(matrix_world, matrix_build_identity());
    gpu_set_zwriteenable(true);
    exit;
}

gpu_set_tex_filter(true);
gpu_set_tex_repeat(true);

shader_set(shd_water);

var displacement_sampler = shader_get_sampler_index(shd_water, "displacementMap");
texture_set_stage(displacement_sampler, sprite_get_texture(spr_water_displace, 0));
var time_uniform = shader_get_uniform(shd_water, "time");
shader_set_uniform_f(time_uniform, current_time / 900);
var fog_enabled_uniform = shader_get_uniform(shd_water, "map_fog_clip_enabled");
var fog_center_uniform = shader_get_uniform(shd_water, "map_fog_center");
var fog_radius_uniform = shader_get_uniform(shd_water, "map_fog_radius");
var fog_feather_uniform = shader_get_uniform(shd_water, "map_fog_feather");

var _fog = instance_exists(oMapFog) ? instance_find(oMapFog, 0) : noone;
if (_fog != noone && _fog.enabled > 0 && _fog.hide_behind_fog > 0) {
    var _fog_x = _fog.x + _fog.editor_3d_x_offset;
    var _fog_y = _fog.y + _fog.editor_3d_y_offset;
    var _clip_x = max(32, _fog.cull_radius_x > 0 ? _fog.cull_radius_x : _fog.fog_radius_x + _fog.fog_feather);
    var _clip_y = max(32, _fog.cull_radius_y > 0 ? _fog.cull_radius_y : _fog.fog_radius_y + _fog.fog_feather);

    shader_set_uniform_f(fog_enabled_uniform, 1);
    shader_set_uniform_f(fog_center_uniform, _fog_x, _fog_y);
    shader_set_uniform_f(fog_radius_uniform, _clip_x, _clip_y);
    shader_set_uniform_f(fog_feather_uniform, max(0, _fog.fog_feather));
} else {
    shader_set_uniform_f(fog_enabled_uniform, 0);
}

scr_map3d_draw_ground();
scr_map3d_draw_sprite_asset(spr_water_blue, 100, 100, 100, 100, 100, 100, 100, image_xscale, image_yscale, c_white, image_alpha);

shader_reset();
gpu_set_tex_repeat(false);
gpu_set_tex_filter(false);
