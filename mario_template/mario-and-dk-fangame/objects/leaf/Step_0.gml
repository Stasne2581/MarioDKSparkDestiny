if (collected) exit;

var _collector = noone;

if (place_meeting(x, y, oPlayer)) {
    _collector = instance_place(x, y, oPlayer);
}

if (_collector == noone && instance_exists(oDonkey_kong) && place_meeting(x, y, oDonkey_kong)) {
    _collector = instance_place(x, y, oDonkey_kong);
}

if (_collector != noone)
{
    collected = true;
    scr_leaf_power_collect(_collector);
    instance_destroy();
}
