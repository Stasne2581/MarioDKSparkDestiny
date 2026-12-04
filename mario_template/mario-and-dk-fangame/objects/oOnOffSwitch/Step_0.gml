if (global.is_paused || global.is_freeze) exit;

if (!variable_global_exists("on_off_state")) global.on_off_state = true;
if (!variable_global_exists("on_off_toggle_count")) global.on_off_toggle_count = 0;

if (onoff_hit_cooldown > 0) onoff_hit_cooldown--;
if (onoff_bump > 0) onoff_bump = max(0, onoff_bump - 0.7);

var _hit = onoff_hit_requested;
onoff_hit_requested = false;

var _actors = [instance_find(oPlayer, 0), instance_find(oDonkey_kong, 0)];
for (var _i = 0; _i < array_length(_actors); _i++) {
    var _a = _actors[_i];
    if (_a == noone || !instance_exists(_a)) continue;

    var _controlled = true;
    if (_a.object_index == oPlayer) {
        _controlled = !variable_instance_exists(_a, "mario_is_controlled")
            || _a.mario_is_controlled
            || (variable_global_exists("noDK") && global.noDK);
    } else if (_a.object_index == oDonkey_kong) {
        _controlled = variable_instance_exists(_a, "dk_is_controlled") && _a.dk_is_controlled;
    }

    if (!_controlled) continue;

    var _overlap_x = _a.bbox_right > bbox_left && _a.bbox_left < bbox_right;
    var _from_below = _overlap_x && _a.yspd < 0 && _a.bbox_top <= bbox_bottom + 4 && _a.bbox_bottom > bbox_bottom;
    var _ground_pound = _overlap_x
        && variable_instance_exists(_a, "air_attack_type")
        && _a.air_attack_type == "ground_pound"
        && _a.yspd > 0
        && _a.bbox_bottom >= bbox_top - 8
        && _a.bbox_top < bbox_top + 4;

    if (_from_below || _ground_pound) {
        _hit = true;
        _a.yspd = _from_below ? 0 : min(_a.yspd, 1);
    }
}

var _shell = instance_place(x, y, obj_koopa);
if (_shell != noone
&& variable_instance_exists(_shell, "is_shell")
&& _shell.is_shell
&& variable_instance_exists(_shell, "is_shell_moving")
&& _shell.is_shell_moving) {
    _hit = true;
}

if (_hit && onoff_hit_cooldown <= 0 && !global.on_off_toggle_this_frame) {
    global.on_off_state = !global.on_off_state;
    global.on_off_toggle_count++;
    global.on_off_toggle_this_frame = true;
    onoff_hit_cooldown = 10;
    onoff_bump = 6;
    scr_online_send_onoff_state();

    var _snd = asset_get_index("switch_button_sound");
    if (_snd == -1) _snd = asset_get_index("snd_qblock");
    if (_snd != -1) audio_play_sound(_snd, 1, false);
}

sprite_index = global.on_off_state ? spr_onoff_switch_on : spr_onoff_switch_off;
