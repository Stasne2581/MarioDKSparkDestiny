if ((variable_global_exists("is_paused") && global.is_paused) || (variable_global_exists("is_freeze") && global.is_freeze)) {
    image_speed = 0;
    exit;
}

image_speed = 0.35;

if (is_dead) {
    image_alpha -= 0.12;
    if (image_alpha <= 0) instance_destroy();
    exit;
}

x += xspd;
y += yspd;
image_angle += 18;
fire_life--;

if (fire_life <= 0
    || x < -128 || x > room_width + 128
    || y < -128 || y > room_height + 128
    || place_meeting(x, y, oWall)
    || place_meeting(x, y, Brick_block)
    || place_meeting(x, y, oQblock)) {
    instance_destroy();
    exit;
}

var _p = instance_place(x, y, oPlayer);
if (_p != noone && (!variable_instance_exists(_p, "invincible") || !_p.invincible)) {
    _p.hp -= 1;
    _p.invincible = true;
    _p.inv_timer = _p.inv_duration;
    instance_destroy();
    exit;
}

var _dk = instance_place(x, y, oDonkey_kong);
if (_dk != noone && (!variable_instance_exists(_dk, "invincible") || !_dk.invincible)) {
    _dk.hp -= 1;
    _dk.invincible = true;
    _dk.inv_timer = _dk.inv_duration;
    instance_destroy();
}
