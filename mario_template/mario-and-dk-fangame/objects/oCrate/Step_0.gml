if (crate_destroyed) {
    var _snd = asset_get_index("block_break_sound");
    if (_snd == -1) _snd = asset_get_index("snd_break");
    if (_snd != -1) audio_play_sound(_snd, 2, false);
    instance_destroy();
    exit;
}

var _top_hit = ds_list_create();
var _mario_count = collision_rectangle_list(bbox_left, bbox_top - 8, bbox_right, bbox_top + 10, oPlayer, false, true, _top_hit, false);
for (var i = 0; i < _mario_count; i++) {
    var _p = _top_hit[| i];
    if (_p != noone && variable_instance_exists(_p, "air_attack_type")) {
        var _ground_pound = _p.air_attack_type == "ground_pound"
            || (variable_instance_exists(_p, "is_ground_pounding") && _p.is_ground_pounding);

        if (_ground_pound && _p.yspd >= 0) {
            _p.yspd = -3;
            crate_destroyed = true;
        }
    }
}
ds_list_clear(_top_hit);

var _dk_count = collision_rectangle_list(bbox_left, bbox_top - 8, bbox_right, bbox_top + 10, oDonkey_kong, false, true, _top_hit, false);
for (var j = 0; j < _dk_count; j++) {
    var _dk = _top_hit[| j];
    if (_dk != noone && variable_instance_exists(_dk, "air_attack_type")) {
        var _dk_ground_pound = _dk.air_attack_type == "ground_pound"
            || (variable_instance_exists(_dk, "is_ground_pounding") && _dk.is_ground_pounding);

        if (_dk_ground_pound && _dk.yspd >= 0) {
            _dk.yspd = -3;
            crate_destroyed = true;
        }
    }
}

ds_list_destroy(_top_hit);
