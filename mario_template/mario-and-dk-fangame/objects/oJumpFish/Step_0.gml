if ((variable_global_exists("is_paused") && global.is_paused) || (variable_global_exists("is_freeze") && global.is_freeze)) {
    image_speed = 0;
    exit;
}
image_speed = 0.18;

if (is_dead) {
    yspd += grav;
    y += yspd;
    if (y > room_height + 64) instance_destroy();
    exit;
}

var _p = noone;
var _mario = instance_place(x, y, oPlayer);
if (_mario != noone && (!variable_instance_exists(_mario, "mario_is_controlled") || _mario.mario_is_controlled)) _p = _mario;
if (_p == noone) {
    var _dk = instance_place(x, y, oDonkey_kong);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled) _p = _dk;
}

if (_p != noone) {
    if (_p.yspd > 0 && _p.bbox_bottom <= bbox_top + 8) {
        _p.stomp_bounce_pending = true;
        is_dead = true;
        yspd = -3;
        scr_enemy_combo_register(_p);
    } else if (!variable_instance_exists(_p, "invincible") || !_p.invincible) {
        _p.hp -= 1;
        _p.invincible = true;
        _p.inv_timer = _p.inv_duration;
    }
}

var _speed = max(0.05, swim_speed);
var _range = max(8, swim_range);
var _next_x = x + facing * _speed;

if (abs(_next_x - home_x) > _range
    || place_meeting(_next_x, y, oWall)
    || place_meeting(_next_x, y, Brick_block)
    || place_meeting(_next_x, y, oQblock)) {
    facing *= -1;
    _next_x = x + facing * _speed;
}

x = _next_x;
swim_phase += swim_bob_speed;
y = home_y + sin(swim_phase) * swim_bob_height;
xspd = facing * _speed;
yspd = cos(swim_phase) * swim_bob_height * swim_bob_speed;
image_xscale = facing;
