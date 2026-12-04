var prev_y = y;

if (!got_hit) {
    var p = scr_block_find_hitter(id, 8, 10);

    if (p != noone) {
        var ground_pound_hit = scr_block_hitter_ground_pound(p);
        var hit_from_below = scr_block_hitter_from_below(p, id);
        var shell_from_below = scr_block_shell_hits_from_below(p, id, 8, 10);
        var shell_hit = scr_block_hitter_is_shell(p);

        if (hit_from_below || shell_from_below || shell_hit || ground_pound_hit) {
            is_hit = true;
            hit_from_ground_pound = ground_pound_hit;
            anim_timer = max(anim_timer, 10);

            if (hit_from_below || shell_from_below) {
                scr_block_stop_hitter_y(p);
            }
        }
    }
}

if (is_hit) {
    if (!got_hit) {
        got_hit = true;
        sprite_index = Q_block_dead;
        image_index = 0;
        image_speed = 0;
        audio_play_sound(q_block_opening, 1, false);
    }

    if (anim_timer > 0) {
        anim_timer--;

        if (hit_from_ground_pound) {
            y = (anim_timer > 5) ? y_start + 4 : y_start;
        } else {
            y = (anim_timer > 5) ? y_start - 4 : y_start;
        }
    } else {
        y = y_start;
    }
} else {
    if (sprite_index != Q_block) {
        sprite_index = Q_block;
        image_index = 0;
    }
    image_speed = 0.8;
    y = y_start;
}

var delta_y = y - prev_y;
if (delta_y != 0) {
    var m = instance_place(x, y - 2, oPlayer);
    if (m != noone) {
        m.y += delta_y;
    }

    var dk = instance_place(x, y - 2, oDonkey_kong);
    if (dk != noone) {
        dk.y += delta_y;
    }
}

if (anim_timer <= 0) {
    hit_from_ground_pound = false;
}

scr_online_track_block_state(id);
