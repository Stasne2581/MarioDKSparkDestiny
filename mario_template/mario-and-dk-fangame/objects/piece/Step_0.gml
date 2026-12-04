sprite_index = Sprite41;
image_speed = 0.5;

if (!variable_global_exists("temp_switch_timer")) global.temp_switch_timer = 0;
if (!variable_instance_exists(id, "temp_coin_brick")) temp_coin_brick = noone;
if (!variable_instance_exists(id, "temp_coin_brick_broken")) temp_coin_brick_broken = false;

if (global.temp_switch_timer > 0) {
    visible = false;

    if (!temp_coin_brick_broken) {
        var _brick_x = x - 8;
        var _brick_y = y - 16;

        if (temp_coin_brick == noone) {
            temp_coin_brick = instance_create_depth(_brick_x, _brick_y, depth, Brick_block_vrai);
            if (temp_coin_brick != noone) {
                temp_coin_brick.from_temp_coin = true;
                temp_coin_brick.owner_coin = id;
            }
        } else if (!instance_exists(temp_coin_brick)) {
            temp_coin_brick_broken = true;
            temp_coin_brick = noone;
        } else {
            temp_coin_brick.x = _brick_x;
            temp_coin_brick.y = _brick_y;
            temp_coin_brick.y_start = _brick_y;
            temp_coin_brick.from_temp_coin = true;
            temp_coin_brick.owner_coin = id;
        }
    }

    exit;
}

if (temp_coin_brick != noone && !instance_exists(temp_coin_brick)) {
    temp_coin_brick_broken = true;
    temp_coin_brick = noone;
}

if (temp_coin_brick_broken) {
    visible = false;
    temp_coin_brick = noone;
    exit;
}

visible = true;
if (temp_coin_brick != noone && instance_exists(temp_coin_brick)) {
    with (temp_coin_brick) instance_destroy();
}
temp_coin_brick = noone;

if (place_meeting(x, y, oPlayer)) {
    global.coins += 1;
    global.coinss += 1;
    audio_play_sound(coin_sound, 2, false);
    instance_create_depth(x, y, depth, oCoinTakeAnim);
    instance_destroy();
}

if (place_meeting(x, y, oDonkey_kong)) {
    global.coins += 1;
    global.coinss += 1;
    audio_play_sound(coin_sound, 2, false);
    instance_create_depth(x, y, depth, oCoinTakeAnim);
    instance_destroy();
}
