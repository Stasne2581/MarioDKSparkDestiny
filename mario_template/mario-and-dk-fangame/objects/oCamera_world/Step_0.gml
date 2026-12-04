// Si on n'a pas encore trouvé le joueur, on le cherche
if (follow == noone) {
    if (scr_online_gameplay_active() && string(global.online_local_character) == "dk" && instance_exists(oDonkey_kong_world)) {
        follow = oDonkey_kong_world;
    } else if (instance_exists(oPlayer_world)) {
        follow = oPlayer_world;
    }
}

// Si le joueur existe, suivre
var _online_follow = noone;
if (scr_online_gameplay_active()) {
    _online_follow = scr_online_actor_instance_by_name(string(global.online_local_character));
}

if (_online_follow != noone) {
    xToo = _online_follow.x;
    yToo = _online_follow.y;
} else if (instance_exists(follow)) {
    xToo = follow.x;
    yToo = follow.y;
}

// interpolation douce
x += (xToo - x) * 0.1;
y += (yToo - y) * 0.1;

// centre la caméra
var cam_x = x - camWidth  / 2;
var cam_y = y - camHeight / 2;

// limites de room
cam_x = clamp(cam_x, 0, room_width  - camWidth);
cam_y = clamp(cam_y, 0, room_height - camHeight);

// appliquer à la vue
camera_set_view_pos(view_get_camera(0), cam_x, cam_y);


