if (!variable_global_exists("temp_switch_timer")) global.temp_switch_timer = 0;

var _active = global.temp_switch_timer > 0 && !collected;
visible = _active;
image_alpha = _active ? 1 : 0;
if (!_active) exit;

if (place_meeting(x, y, oPlayer) || place_meeting(x, y, oDonkey_kong)) {
    collected = true;
    global.coins += 1;
    global.coinss += 1;
    audio_play_sound(coin_sound, 2, false);
    instance_create_depth(x, y, depth, oCoinTakeAnim);
    instance_destroy();
}
