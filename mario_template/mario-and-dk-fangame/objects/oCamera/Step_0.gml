if (variable_global_exists("player_dead") && global.player_dead) exit;

if (keyboard_check_pressed(vk_f8)) {
    free_cam = !free_cam;
}
if (keyboard_check_pressed(vk_f2)) {
    var _vk_blocked = instance_exists(oPlay) && variable_instance_exists(oPlay, "vk_open") && oPlay.vk_open;
    if (!_vk_blocked) {
        global.players_visible = !global.players_visible;
        if (instance_exists(oPlayer)) oPlayer.visible = global.players_visible;
        if (instance_exists(oDonkey_kong)) oDonkey_kong.visible = global.players_visible;
    }
}

if (free_cam) {
    if (keyboard_check(vk_f9)) {
        camWidth = min(camWidth + 4, 1920);
        camHeight = min(camHeight + 2.25, 1080);
    }
    if (keyboard_check(vk_f10)) {
        camWidth = max(camWidth - 4, 120);
        camHeight = max(camHeight - 2.25, 67.5);
    }

    if (keyboard_check(ord("W"))) y -= free_cam_speed;
    if (keyboard_check(ord("S"))) y += free_cam_speed;
    if (keyboard_check(ord("A"))) x -= free_cam_speed;
    if (keyboard_check(ord("D"))) x += free_cam_speed;

    camera_set_view_size(view_camera[0], camWidth, camHeight);
    camera_set_view_pos(view_camera[0], x - camWidth * 0.5, y - camHeight * 0.5);
    exit;
}
var _online_camera_active = scr_online_gameplay_active();

if (variable_global_exists("pipe_camera_active") && global.pipe_camera_active) {
    var _pipe_target_x = global.pipe_camera_x;
    var _pipe_target_y = global.pipe_camera_y;
    var _pipe_duration = variable_global_exists("pipe_camera_duration") ? max(1, global.pipe_camera_duration) : 60;

    global.pipe_camera_elapsed++;

    if (global.pipe_camera_elapsed <= 0) {
        camWidth += (camW_normal - camWidth) * cam_zoom_lerp;
        camHeight += (camH_normal - camHeight) * cam_zoom_lerp;
        camera_set_view_size(view_camera[0], camWidth, camHeight);
        camera_set_view_pos(view_camera[0], x - camWidth * 0.3, y - camHeight * 0.3);
        exit;
    }

    var _t = clamp(global.pipe_camera_elapsed / _pipe_duration, 0, 1);
    var _smooth = _t * _t * (3 - 2 * _t);

    camWidth += (camW_normal - camWidth) * cam_zoom_lerp;
    camHeight += (camH_normal - camHeight) * cam_zoom_lerp;

    x = lerp(global.pipe_camera_start_x, _pipe_target_x, _smooth);
    y = lerp(global.pipe_camera_start_y, _pipe_target_y, _smooth);

    x = clamp(x, camWidth * 0.5, room_width - camWidth * 0.5);
    y = clamp(y, camHeight * 0.5, room_height - camHeight * 0.5);

    camera_set_view_size(view_camera[0], camWidth, camHeight);
    camera_set_view_pos(view_camera[0], x - camWidth * 0.3, y - camHeight * 0.3);

    if (_t >= 1) {
        global.pipe_camera_active = false;
    }

    exit;
}

// ─────────────────────────────
// CHOIX DE LA TAILLE CIBLE
// ─────────────────────────────
var targetW, targetH;

// 🔑 SI ZOOM ACTIF → PRIORITÉ ABSOLUE
if (global.camera_zoom_target != 1) {

    targetW = camW_normal / global.camera_zoom_target;
    targetH = camH_normal / global.camera_zoom_target;

    // Focus forcé
    xToo = lerp(xToo, global.camera_zoom_focus_x, cam_zoom_lerp);
    yToo = lerp(yToo, global.camera_zoom_focus_y, cam_zoom_lerp);

}
else {
    // Mode normal / rocket
    if (global.inRocket) {
        targetW = camW_rocket;
        targetH = camH_rocket;
    } else if (!_online_camera_active
        && scr_multiplayer_active()
        && instance_exists(oPlayer)
        && instance_exists(oDonkey_kong)
        && scr_coop_actor_camera_active(instance_find(oPlayer, 0))
        && scr_coop_actor_camera_active(instance_find(oDonkey_kong, 0))) {
        var _mario_cam = instance_find(oPlayer, 0);
        var _dk_cam = instance_find(oDonkey_kong, 0);
        var _coop_dist = point_distance(_mario_cam.x, _mario_cam.y, _dk_cam.x, _dk_cam.y);
        var _coop_zoom = clamp((_coop_dist - 170) / 470, 0, 1);
        targetW = lerp(camW_normal * 1.04, camW_normal * 1.72, _coop_zoom);
        targetH = lerp(camH_normal * 1.04, camH_normal * 1.72, _coop_zoom);
    } else {
        targetW = camW_normal;
        targetH = camH_normal;
    }

    // Détermine qui suivre
    if (_online_camera_active && !global.inRocket) {
        var _online_follow = scr_online_actor_instance_by_name(string(global.online_local_character));
        if (_online_follow == noone && instance_exists(oPlayer)) _online_follow = instance_find(oPlayer, 0);

        if (_online_follow != noone) {
            xToo = _online_follow.x - 75;
            yToo = _online_follow.y - 75;
        }
    } else if (scr_multiplayer_active() && instance_exists(oPlayer) && instance_exists(oDonkey_kong) && !global.inRocket) {
        var _mario_follow = instance_find(oPlayer, 0);
        var _dk_follow = instance_find(oDonkey_kong, 0);
        var _mario_active = scr_coop_actor_camera_active(_mario_follow);
        var _dk_active = scr_coop_actor_camera_active(_dk_follow);

        if (_mario_active && _dk_active) {
            xToo = (_mario_follow.x + _dk_follow.x) * 0.5 - 75;
            yToo = (_mario_follow.y + _dk_follow.y) * 0.5 - 75;
        } else if (_mario_active) {
            xToo = _mario_follow.x - 75;
            yToo = _mario_follow.y - 75;
        } else if (_dk_active) {
            xToo = _dk_follow.x - 75;
            yToo = _dk_follow.y - 75;
        }
    } else {
    var follow;
    if (global.inRocket) {
        follow = rocket_barrel;
    } else if (controlled_oPlayer) {
        follow = oPlayer;
    } else {
        follow = oDonkey_kong;
    }

    if (follow != noone) {
        xToo = follow.x - 75;

        // Zone morte verticale + suivis strict
        if (!variable_instance_exists(id, "cam_v_centered")) {
            cam_v_centered = true;
            cam_v_margin = 0.30;
            yToo = follow.y - 75;
        } else {
            var view_top = y - camHeight * 0.3;
            var view_bottom = y + camHeight * 0.7;
            var margin_v = camHeight * cam_v_margin;

            if (follow.y < view_top + margin_v) {
                yToo = follow.y + camHeight * 0.3 - margin_v;
            } else if (follow.y > view_bottom - margin_v) {
                yToo = follow.y - camHeight * 0.7 + margin_v;
            } else {
                yToo = y;
            }
        }
    }
    }
}

// ─────────────────────────────
// INTERPOLATION TAILLE
// ─────────────────────────────
camWidth  += (targetW - camWidth) * cam_zoom_lerp;
camHeight += (targetH - camHeight) * cam_zoom_lerp;

// ─────────────────────────────
// INTERPOLATION POSITION
// ─────────────────────────────
x += (xToo - x) / 10;
y = yToo;

// ─────────────────────────────
// CLAMP — oCameraLimit override si présent
// ─────────────────────────────
if (instance_exists(camera_limit)) {
    var _cl = instance_find(camera_limit, 0);
    if (_cl.limit_left) x = max(x, _cl.bbox_left + camWidth * 0.3);
    if (_cl.limit_right) x = min(x, _cl.bbox_right - camWidth * 0.7);
    if (_cl.limit_top) y = max(y, _cl.bbox_top + camHeight * 0.3);
    if (_cl.limit_bottom) y = min(y, _cl.bbox_bottom - camHeight * 0.7);
} else {
    x = clamp(x, camWidth * 0.5, room_width - camWidth * 0.5);
    y = clamp(y, camHeight * 0.5, room_height - camHeight * 0.5);
}

// ─────────────────────────────
// APPLIQUER À LA VUE
// ─────────────────────────────
camera_set_view_size(view_camera[0], camWidth, camHeight);
camera_set_view_pos(view_camera[0], x - camWidth * 0.3, y - camHeight * 0.3);

if (scr_multiplayer_active() && !_online_camera_active) {
    var _view_x = x - camWidth * 0.3;
    var _view_y = y - camHeight * 0.3;
    scr_coop_camera_drag_actor(instance_find(oPlayer, 0), _view_x, _view_y, camWidth, camHeight);
    scr_coop_camera_drag_actor(instance_find(oDonkey_kong, 0), _view_x, _view_y, camWidth, camHeight);
}
