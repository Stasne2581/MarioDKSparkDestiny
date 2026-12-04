if (door_triggered && !door_animating) {
    door_animating = true;
    door_cycle = 0;
    door_frame = 0;
    door_timer = 0;
    if (variable_instance_exists(id, "door_trigger_x")) {
        image_xscale = (door_trigger_x < x) ? 1 : -1;
    }
}

if (door_animating) {
    door_timer++;
    if (door_timer >= door_frame_delays[door_cycle]) {
        door_timer = 0;
        door_frame++;
        if (door_frame >= 8) {
            door_frame = 0;
            door_cycle++;
            if (door_cycle >= 3) {
                door_animating = false;
                door_cycle = 0;
                door_frame = 0;
            }
        }
    }
}

door_triggered = false;
image_index = door_frame;

// Unstuck Mario/DK if trapped inside door when not animating
if (!door_animating) {
    for (var _p = 0; _p < 2; _p++) {
        var _pl = _p == 0 ? instance_find(oPlayer, 0) : instance_find(oDonkey_kong, 0);
        if (_pl == noone) continue;
        with (_pl) {
            if (place_meeting(x, y, oSpiningDoor_dive)) {
                var _best_dx = 0;
                var _best_dy = 0;
                var _best_score = 999999;
                for (var _r = 1; _r <= 72; _r++) {
                    for (var _dx = -_r; _dx <= _r; _dx++) {
                        var _dy = -_r;
                        if (!place_meeting(x + _dx, y + _dy, oSpiningDoor_dive)) {
                            var _score = _dx * _dx + _dy * _dy;
                            if (_score < _best_score) { _best_score = _score; _best_dx = _dx; _best_dy = _dy; }
                        }
                        _dy = _r;
                        if (!place_meeting(x + _dx, y + _dy, oSpiningDoor_dive)) {
                            var _score = _dx * _dx + _dy * _dy;
                            if (_score < _best_score) { _best_score = _score; _best_dx = _dx; _best_dy = _dy; }
                        }
                    }
                    for (var _dy = -_r + 1; _dy < _r; _dy++) {
                        var _dx = -_r;
                        if (!place_meeting(x + _dx, y + _dy, oSpiningDoor_dive)) {
                            var _score = _dx * _dx + _dy * _dy;
                            if (_score < _best_score) { _best_score = _score; _best_dx = _dx; _best_dy = _dy; }
                        }
                        _dx = _r;
                        if (!place_meeting(x + _dx, y + _dy, oSpiningDoor_dive)) {
                            var _score = _dx * _dx + _dy * _dy;
                            if (_score < _best_score) { _best_score = _score; _best_dx = _dx; _best_dy = _dy; }
                        }
                    }
                    if (_best_score < 999999) break;
                }
                if (_best_score < 999999) {
                    x += _best_dx;
                    y += _best_dy;
                    hspd = 0;
                    vspd = 0;
                    xspd = 0;
                    yspd = 0;
                }
            }
        }
    }
}
