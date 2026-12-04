if (variable_instance_exists(id, "fade_gui_camera") && fade_gui_camera != -1) {
    camera_destroy(fade_gui_camera);
    fade_gui_camera = -1;
}
