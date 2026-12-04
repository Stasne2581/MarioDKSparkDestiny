if (!variable_global_exists("checkpoint_active")) global.checkpoint_active = false;
if (!variable_global_exists("checkpoint_room")) global.checkpoint_room = noone;
if (!variable_global_exists("checkpoint_id")) global.checkpoint_id = "";
if (checkpoint_id == "") checkpoint_id = string(id);

var _touching = place_meeting(x, y, oPlayer) || place_meeting(x, y, oDonkey_kong);
if (_touching) {
    var _new_checkpoint = !global.checkpoint_active
        || global.checkpoint_room != room
        || global.checkpoint_id != checkpoint_id;

    global.checkpoint_x = x;
    global.checkpoint_y = y;
    global.checkpoint_room = room;
    global.checkpoint_id = checkpoint_id;
    global.checkpoint_active = true;

    global.checkpoint_coins = global.coins;
    global.checkpoint_coinss = global.coinss;
    if (variable_global_exists("have_hammer")) global.checkpoint_have_hammer = global.have_hammer;

    var _m = instance_find(oPlayer, 0);
    if (_m != noone) {
        global.checkpoint_leaf_powered = variable_instance_exists(_m, "is_leaf_powered") && _m.is_leaf_powered;
    }

    if (_new_checkpoint || !sound_played) {
        audio_play_sound(checkpoint_flag, 2, false);
        sound_played = true;
    }
}

if (global.checkpoint_active && global.checkpoint_room == room && global.checkpoint_id == checkpoint_id) {
    sprite_index = sCheckpoint_taken;
} else {
    sprite_index = sCheckpoint;
}
