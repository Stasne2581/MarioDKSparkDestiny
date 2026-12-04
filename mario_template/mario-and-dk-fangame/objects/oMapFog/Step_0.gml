map_fog_tile_layers = [tile_layer_1, tile_layer_2, tile_layer_3];

for (var _layer_i = 0; _layer_i < array_length(map_fog_tile_layers); _layer_i++) {
    var _layer_name = map_fog_tile_layers[_layer_i];
    if (string_length(_layer_name) <= 0) continue;

    var _layer_id = layer_get_id(_layer_name);
    map_fog_tile_layer_ids[_layer_i] = _layer_id;

    if (_layer_id != -1) {
        if (!map_fog_tile_layer_saved[_layer_i]) {
            map_fog_tile_layer_visible[_layer_i] = layer_get_visible(_layer_id);
            map_fog_tile_layer_saved[_layer_i] = true;
        }

        var _hide_layer = enabled > 0 && hide_tile_layers > 0;
        layer_set_visible(_layer_id, _hide_layer ? false : map_fog_tile_layer_visible[_layer_i]);
    }
}

if (enabled <= 0 || hide_behind_fog <= 0) {
    if (!variable_instance_exists(id, "fog_restored") || !fog_restored) {
        with (all) {
            if (variable_instance_exists(id, "__mapfog_original_visible")) {
                visible = __mapfog_original_visible;
            }
        }
        fog_restored = true;
    }
    exit;
}

fog_restored = false;

fog_world_x = x + editor_3d_x_offset;
fog_world_y = y + editor_3d_y_offset;
fog_draw_z = fog_z + editor_3d_z_offset;

fog_tick += 1;
var _fog_update_interval = max(1, round(update_interval));
if (os_type == os_switch) {
    _fog_update_interval = max(_fog_update_interval, 48);
}

if (fog_tick < _fog_update_interval) {
    exit;
}
fog_tick = 0;

if (map_fog_skip_map < 0) {
    map_fog_skip_map = ds_map_create();
    for (var _si = 0; _si < array_length(map_fog_skip_objects); _si++) {
        ds_map_add(map_fog_skip_map, map_fog_skip_objects[_si], true);
    }
}

global.__mapfog_x = fog_world_x;
global.__mapfog_y = fog_world_y;
global.__mapfog_cull_x = max(32, cull_radius_x > 0 ? cull_radius_x : fog_radius_x + fog_feather);
global.__mapfog_cull_y = max(32, cull_radius_y > 0 ? cull_radius_y : fog_radius_y + fog_feather);
global.__mapfog_skip_map = map_fog_skip_map;

with (all) {
    var _skip = false;

    if (variable_instance_exists(id, "map_fog_ignore") && map_fog_ignore) {
        _skip = true;
    }

    if (!_skip && ds_map_exists(global.__mapfog_skip_map, object_index)) {
        _skip = true;
    }

    if (!_skip) {
        if (!variable_instance_exists(id, "__mapfog_original_visible")) {
            __mapfog_original_visible = visible;
        }

        if (!__mapfog_original_visible) {
            visible = false;
        } else {
            var _ix = (bbox_left + bbox_right) * 0.5;
            var _iy = (bbox_top + bbox_bottom) * 0.5;
            var _extent = point_distance(_ix, _iy, bbox_right, bbox_bottom);
            var _dx = max(0, abs(_ix - global.__mapfog_x) - _extent);
            var _dy = max(0, abs(_iy - global.__mapfog_y) - _extent);
            var _outside = sqrt(
                sqr(_dx / global.__mapfog_cull_x)
                + sqr(_dy / global.__mapfog_cull_y)
            );

            visible = (_outside <= 1);
        }
    }
}
