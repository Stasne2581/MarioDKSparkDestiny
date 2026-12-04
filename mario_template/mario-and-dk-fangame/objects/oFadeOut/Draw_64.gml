if (!variable_global_exists("start_menu_fade_out_active") || !global.start_menu_fade_out_active) {
    exit;
}

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

gpu_set_ztestenable(false);
gpu_set_zwriteenable(false);
gpu_set_alphatestenable(false);
gpu_set_blendmode(bm_normal);
gpu_set_tex_repeat(false);
gpu_set_tex_filter(false);
shader_reset();

if (!variable_instance_exists(id, "fade_gui_camera") || fade_gui_camera == -1) {
    fade_gui_camera = camera_create_view(0, 0, _gw, _gh, 0, noone, -1, -1, -1, -1);
}

camera_set_view_pos(fade_gui_camera, 0, 0);
camera_set_view_size(fade_gui_camera, _gw, _gh);
camera_apply(fade_gui_camera);

draw_sprite_stretched(
    side_fade_out,
    image_index,
    0,
    0,
    _gw,
    _gh
);

gpu_set_alphatestenable(true);
gpu_set_zwriteenable(true);
gpu_set_ztestenable(true);
