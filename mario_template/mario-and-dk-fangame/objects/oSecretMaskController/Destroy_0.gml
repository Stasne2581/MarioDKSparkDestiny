if (variable_instance_exists(id, "secret_layer_id") && secret_layer_id != -1) {
    if (variable_instance_exists(id, "secret_tile_base_visible")) {
        layer_set_visible(secret_layer_id, secret_tile_base_visible);
    } else {
        layer_set_visible(secret_layer_id, true);
    }
}

if (surface_exists(secret_surface)) {
    surface_free(secret_surface);
    secret_surface = -1;
    surface_ready = false;
}
