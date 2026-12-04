/// --- Step Event oCursor_select ---

// ─────────────────────────────
// 1) DELAY AVANT SLIDE IN
// ─────────────────────────────
if (!slide_done_y && !sliding_in) {
    slide_timer++;
    if (slide_timer >= slide_delay) {
        sliding_in = true;
    }
    exit;
}

// ─────────────────────────────
// 2) SLIDE IN (bas → centre)
// ─────────────────────────────
if (sliding_in) {
    y = lerp(y, target_y, slide_speed_y);

    if (abs(y - target_y) < 0.5) {
        y = target_y;
        sliding_in = false;
        slide_done_y = true;
    }
    exit;
}

// ─────────────────────────────
// 3) SLIDE OUT (centre → bas)
// ─────────────────────────────
if (sliding_out) {
    y = lerp(y, room_height + sprite_height, slide_speed_y);

    if (y > room_height + sprite_height - 2) {
        y = room_height + sprite_height;

        if (next_room != noone) {
            room_goto(next_room);
        }
    }
    exit;
}


// ─────────────────────────────
// 4) INPUTS (quand animation finie)
// ─────────────────────────────
var upKey     = global.key_up
var downKey   = global.key_down
var selectKey = global.key_select
// cooldown
if (nav_cooldown > 0) nav_cooldown--;

if (nav_cooldown <= 0) {

    if (cursor_play) {
        if (downKey) {
            cursor_play = false;
            audio_play_sound(menu_switch_sound, 4, false);
            nav_cooldown = nav_delay;
        }
        if (selectKey) {
            audio_play_sound(other_menu_switch, 4, false);
            sliding_out = true;
            next_room = save_select;
        }
    }
    else {
        if (upKey) {
            cursor_play = true;
            audio_play_sound(menu_switch_sound, 4, false);
            nav_cooldown = nav_delay;
        }
        if (selectKey) {
            audio_play_sound(other_menu_switch, 4, false);
            sliding_out = true;
            next_room = optionsroom;
        }
    }
}
