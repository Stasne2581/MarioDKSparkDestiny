if (!variable_global_exists("res_w")) global.res_w = 1366;
if (!variable_global_exists("res_h")) global.res_h = 768;

cam = camera_create_view(0, 0, global.res_w, global.res_h);

view_enabled = true;
view_visible[0] = true;
view_set_camera(0, cam);

// Projection perspective pour voir les sols et les murs en vraie 3D.
proj_mat = matrix_build_projection_perspective_fov(
    55,
    global.res_w / global.res_h,
    1,
    5000
);
camera_set_proj_mat(cam, proj_mat);

// Position initiale caméra
title_menu_camera_x = 1400;
title_menu_camera_y = 2400;
title_menu_camera_z = 900;
title_menu_camera_x_offset = -350;
title_menu_distance_xy = 1180;
title_menu_distance_z = -1180;
title_menu_angle_x = 25;

if (variable_global_exists("start_menu_active") && global.start_menu_active) {
    from_x = title_menu_camera_x;
    from_y = title_menu_camera_y;
    from_z = title_menu_camera_z;
} else if (instance_exists(oPlayer_world)) {
    from_x = oPlayer_world.x;
    from_y = oPlayer_world.y;
    from_z = global.height_player_z;
} else {
    from_x = title_menu_camera_x;
    from_y = title_menu_camera_y;
    from_z = title_menu_camera_z;
}

cam_distance_xy = 60;
cam_distance_z = -90;
cam_angle_x = 25;

// Map view
global.map_view_active = false;
map_view_transition = 0;
map_view_distance_xy = 1000;
map_view_distance_z = -700;
map_view_angle_x = 20;
map_view_angle_z = 0;
map_view_look_x = 1600;
map_view_look_y = 2800;
map_view_fov = 55;

gpu_set_ztestenable(true);
gpu_set_alphatestenable(true);
