var _expand = 1;
var p = collision_rectangle(bbox_left - _expand, bbox_top - _expand, bbox_right + _expand, bbox_bottom + _expand, oPlayer, false, true);
if (p == noone) {
    p = collision_rectangle(bbox_left - _expand, bbox_top - _expand, bbox_right + _expand, bbox_bottom + _expand, oDonkey_kong, false, true);
    if (p != noone && (!variable_instance_exists(p, "dk_is_controlled") || !p.dk_is_controlled)) {
        p = noone;
    }
}

if (p != noone && !p.invincible) {
    p.hp -= 1;
    p.invincible = true;
    p.inv_timer = p.inv_duration;
}