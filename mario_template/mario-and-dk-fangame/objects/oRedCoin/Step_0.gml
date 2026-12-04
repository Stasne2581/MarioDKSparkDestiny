if (!variable_instance_exists(id, "red_coin_active")) red_coin_active = false;
if (!variable_instance_exists(id, "red_coin_challenge")) red_coin_challenge = noone;
if (!variable_instance_exists(id, "collected")) collected = false;

var _red_coin_active = red_coin_active;
var _red_coin_challenge = red_coin_challenge;
var _collected = collected;

if (!_red_coin_active || _collected) {
    visible = false;
    image_alpha = 0;
    exit;
}

visible = true;
image_alpha = 1;

if (place_meeting(x, y, oPlayer) || place_meeting(x, y, oDonkey_kong)) {
    collected = true;
    red_coin_active = false;

    if (!variable_global_exists("red_coin_counter")) global.red_coin_counter = 0;
    if (!variable_global_exists("red_coin_target")) global.red_coin_target = 8;
    if (!variable_global_exists("red_coin_reward_challenge")) global.red_coin_reward_challenge = noone;
    global.red_coin_counter += 1;

    var _popup = instance_create_depth(x, y - 18, -100000, oRedCoinNumberPopup);
    _popup.number_value = global.red_coin_counter;

    global.coins += 1;
    global.coinss += 1;

    var _snd_num = asset_get_index("red_coin_" + string(clamp(global.red_coin_counter, 1, 8)));
    if (_snd_num != -1) {
        var _red_snd = audio_play_sound(_snd_num, 2, false);
        audio_sound_gain(_red_snd, 2.6, 0);
    } else {
        audio_play_sound(coin_sound, 2, false);
    }

    var _target = max(8, global.red_coin_target);
    if (global.red_coin_counter >= 8 && global.red_coin_reward_challenge != _red_coin_challenge) {
        global.red_coin_reward_challenge = _red_coin_challenge;
        instance_create_depth(x, y, -1000000, oRedCoinLifeReward);
    }

    instance_create_depth(x, y, depth, oCoinTakeAnim);
    instance_destroy();
}
