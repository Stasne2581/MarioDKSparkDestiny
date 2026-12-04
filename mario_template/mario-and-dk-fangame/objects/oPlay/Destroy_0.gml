if (variable_instance_exists(id, "menu_gui_camera") && menu_gui_camera != -1) {
    camera_destroy(menu_gui_camera);
    menu_gui_camera = -1;
}
