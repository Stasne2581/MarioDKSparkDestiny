if (!variable_global_exists("red_coin_counter")) global.red_coin_counter = 0;
if (!variable_global_exists("red_coin_target")) global.red_coin_target = 0;
if (!variable_global_exists("red_coin_challenge")) global.red_coin_challenge = noone;

if (triggered && challenge_timer > 0) {
    if (timer_sound_id != noone) {
        if (audio_is_playing(timer_sound_id)) {
            challenge_timer = max(challenge_timer, 1);
        } else {
            challenge_timer = 0;
        }
    } else {
        challenge_timer--;
    }

    if (challenge_timer <= 0 && !timer_cleanup_done && global.red_coin_challenge == id) {
        timer_cleanup_done = true;
        with (oRedCoin) {
            if (!variable_instance_exists(id, "red_coin_challenge")) red_coin_challenge = noone;
            if (!variable_instance_exists(id, "collected")) collected = false;
            if (red_coin_challenge == other.id && !collected) {
                instance_destroy();
            }
        }
    }
}

if (triggered) exit;

var _touching = place_meeting(x, y, oPlayer) || place_meeting(x, y, oDonkey_kong);
if (!_touching) exit;

triggered = true;
image_alpha = 0.35;
global.red_coin_counter = 0;
global.red_coin_target = 0;
global.red_coin_challenge = id;
activated_count = 0;
timer_cleanup_done = false;

var _timer_sound = asset_get_index("ring_timer");
if (_timer_sound != -1) {
    challenge_timer = max(1, ceil(audio_sound_length(_timer_sound) * room_speed));
    timer_sound_id = audio_play_sound(_timer_sound, 2, false);
    audio_sound_gain(timer_sound_id, 2.4, 0);
} else if (challenge_seconds > 0) {
    challenge_timer = max(1, round(challenge_seconds * room_speed));
    timer_sound_id = noone;
}

if (challenge_id != "") {
    with (oRedCoin) {
        if (!variable_instance_exists(id, "red_coin_active")) red_coin_active = false;
        if (!variable_instance_exists(id, "red_coin_challenge")) red_coin_challenge = noone;
        if (!variable_instance_exists(id, "collected")) collected = false;
        if (challenge_id == other.challenge_id) {
            red_coin_active = true;
            red_coin_challenge = other.id;
            collected = false;
            visible = true;
            image_alpha = 1;
            other.activated_count = other.activated_count + 1;
        }
    }
} else {
    var _list = ds_list_create();
    var _count = collision_circle_list(x, y, spawn_radius, oRedCoin, false, true, _list, false);
    var _limit = min(8, _count);

    for (var i = 0; i < _limit; i++) {
        var _coin = _list[| i];
        if (_coin != noone && instance_exists(_coin)) {
            _coin.red_coin_active = true;
            _coin.red_coin_challenge = id;
            _coin.collected = false;
            _coin.visible = true;
            _coin.image_alpha = 1;
            activated_count++;
        }
    }

    ds_list_destroy(_list);
}

global.red_coin_target = activated_count;

if (asset_get_index("anneau_touche") != -1) {
    audio_play_sound(anneau_touche, 2, false);
}
