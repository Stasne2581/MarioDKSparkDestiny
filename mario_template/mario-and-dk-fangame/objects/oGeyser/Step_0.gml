var prev_y = y;
var prev_top = bbox_top;
var prev_left = bbox_left;
var prev_right = bbox_right;

// Logique du mouvement
switch (state) {
    case 0: // Monte un peu
        if (!state_initialized) {
            motion_from_y = y;
            motion_to_y = y_start - 16;
            motion_duration = rise_small_duration;
            motion_timer = 0;
            motion_curve = 0;
            state_initialized = true;
        }
        break;

    case 1: // Redescend un peu
        if (!state_initialized) {
            motion_from_y = y;
            motion_to_y = y_start;
            motion_duration = dip_duration;
            motion_timer = 0;
            motion_curve = 0;
            state_initialized = true;
        }
        break;

    case 2: // Monte encore
        if (!state_initialized) {
            motion_from_y = y;
            motion_to_y = y_start - 32;
            motion_duration = rise_big_duration;
            motion_timer = 0;
            motion_curve = 0;
            state_initialized = true;
        }
        break;

    case 3: // Tombe vite
        if (!state_initialized) {
            motion_from_y = y;
            motion_to_y = y_start + 128;
            motion_duration = drop_duration;
            motion_timer = 0;
            motion_curve = 2;
            state_initialized = true;
        }
        break;

    case 4: // Pause
        if (!state_initialized) {
            timer = pause_duration;
            state_initialized = true;
        }

        vspd = 0;
        timer--;

        if (timer <= 0) {
            state = 5;
            state_initialized = false;
        }
        break;

    case 5: // Remonte vite
        if (!state_initialized) {
            motion_from_y = y;
            motion_to_y = y_start;
            motion_duration = return_duration;
            motion_timer = 0;
            motion_curve = 1;
            state_initialized = true;
        }
        break;
}

if (state != 4) {
    motion_timer++;

    var t = clamp(motion_timer / max(1, motion_duration), 0, 1);
    var ease = t * t * (3 - 2 * t);

    if (motion_curve == 1) {
        ease = t * t;
    } else if (motion_curve == 2) {
        ease = 1 - sqr(1 - t);
    }

    y = motion_from_y + (motion_to_y - motion_from_y) * ease;
    vspd = y - prev_y;

    if (t >= 1) {
        y = motion_to_y;
        vspd = y - prev_y;
        state_initialized = false;

        switch (state) {
            case 0: state = 1; break;
            case 1: state = 2; break;
            case 2: state = 3; break;
            case 3: state = 4; break;
            case 5: state = 0; break;
        }
    }
}

var delta_y = y - prev_y;
if (delta_y == 0) exit;

var carry_snap = max(4, abs(delta_y) + 2);

var p = instance_find(oPlayer, 0);
if (p != noone)
{
    var p_overlaps_x = p.bbox_right > prev_left && p.bbox_left < prev_right;
    var p_was_on_top = p_overlaps_x && p.bbox_bottom >= prev_top - carry_snap && p.bbox_bottom <= prev_top + carry_snap;
    var p_overlaps_body = p_overlaps_x && p.bbox_bottom > bbox_top && p.bbox_top < bbox_bottom;
    var p_pushed_from_inside = delta_y < 0 && p_overlaps_body && p.bbox_top < bbox_top;

    if (p_was_on_top || p_pushed_from_inside)
    {
        p.y += delta_y;

        if (delta_y < 0)
        {
            var p_push_limit = max(8, abs(delta_y) + 8);

            while (
                p.bbox_right > bbox_left &&
                p.bbox_left < bbox_right &&
                p.bbox_bottom > bbox_top &&
                p.bbox_top < bbox_bottom &&
                p_push_limit > 0
            )
            {
                p.y -= 1;
                p_push_limit--;
            }
        }

        if (p_was_on_top)
        {
            p.on_ground = true;
            p.canJump = max(p.canJump, 2);
            if (p.yspd > 0) p.yspd = 0;
            if (variable_instance_exists(p, "wanted_yspd") && p.wanted_yspd > 0) p.wanted_yspd = 0;
            if (variable_instance_exists(p, "geyser_support_timer")) {
                p.geyser_support_timer = max(p.geyser_support_timer, 3);
            }
            global.on_ground = true;
        }
    }
}

var dk = instance_find(oDonkey_kong, 0);
if (dk != noone)
{
    var dk_overlaps_x = dk.bbox_right > prev_left && dk.bbox_left < prev_right;
    var dk_was_on_top = dk_overlaps_x && dk.bbox_bottom >= prev_top - carry_snap && dk.bbox_bottom <= prev_top + carry_snap;
    var dk_overlaps_body = dk_overlaps_x && dk.bbox_bottom > bbox_top && dk.bbox_top < bbox_bottom;
    var dk_pushed_from_inside = delta_y < 0 && dk_overlaps_body && dk.bbox_top < bbox_top;

    if (dk_was_on_top || dk_pushed_from_inside)
    {
        dk.y += delta_y;

        if (delta_y < 0)
        {
            var dk_push_limit = max(8, abs(delta_y) + 8);

            while (
                dk.bbox_right > bbox_left &&
                dk.bbox_left < bbox_right &&
                dk.bbox_bottom > bbox_top &&
                dk.bbox_top < bbox_bottom &&
                dk_push_limit > 0
            )
            {
                dk.y -= 1;
                dk_push_limit--;
            }
        }

        if (dk_was_on_top)
        {
            if (variable_instance_exists(dk, "yspd") && dk.yspd > 0) dk.yspd = 0;
        }
    }
}
