var _default_water_z = -10000;
var _has_height = variable_instance_exists(id, "height_ground_z");
var _has_water = variable_instance_exists(id, "water_z");

if (_has_height) {
    if (_has_water && height_ground_z == _default_water_z && water_z != _default_water_z) {
        height_ground_z = water_z;
    }
} else if (_has_water) {
    height_ground_z = water_z;
} else {
    height_ground_z = _default_water_z;
}

water_z = height_ground_z;
z = height_ground_z;

if (!variable_instance_exists(id, "water_alpha")) {
    water_alpha = 0.7;
}

if (!variable_instance_exists(id, "water_switch_scale_factor")) {
    water_switch_scale_factor = 0.35;
}

image_alpha = water_alpha;
