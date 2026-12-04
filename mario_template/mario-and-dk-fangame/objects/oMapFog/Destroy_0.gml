with (all) {
    if (variable_instance_exists(id, "__mapfog_original_visible")) {
        visible = __mapfog_original_visible;
    }
}

if (variable_instance_exists(id, "map_fog_tile_layers")) {
    for (var _layer_i = 0; _layer_i < array_length(map_fog_tile_layers); _layer_i++) {
        if (!map_fog_tile_layer_saved[_layer_i]) continue;

        var _layer_id = map_fog_tile_layer_ids[_layer_i];
        if (_layer_id == -1 && string_length(map_fog_tile_layers[_layer_i]) > 0) {
            _layer_id = layer_get_id(map_fog_tile_layers[_layer_i]);
        }

        if (_layer_id != -1) {
            layer_set_visible(_layer_id, map_fog_tile_layer_visible[_layer_i]);
        }
    }
}

if (variable_instance_exists(id, "map_fog_skip_map") && map_fog_skip_map >= 0) {
    ds_map_destroy(map_fog_skip_map);
    map_fog_skip_map = -1;
}
