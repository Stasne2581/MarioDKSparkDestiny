/// --- Step Event oOptions ---

// ─────────────────────────────
// 1) DELAY AVANT SLIDE IN
// ─────────────────────────────
if (!slide_in_done && !sliding_in) {
    delay_timer++;
    if (delay_timer >= delay_time) {
        sliding_in = true;
    }
    exit;
}

// ─────────────────────────────
// 2) SLIDE IN (bas → centre)
// ─────────────────────────────
if (sliding_in) {
    y = lerp(y, target_y, slide_speed);

    if (abs(y - target_y) < 1) {
        y = target_y;
        sliding_in = false;
        slide_in_done = true;
    }
    exit;
}

// ─────────────────────────────
// 3) INPUT SORTIE (Z / A)
// ─────────────────────────────
var slide_key =
    scr_bind_select_pressed();

if (slide_key && slide_in_done && !sliding_out) {
    sliding_out = true;
    
}

// ─────────────────────────────
// 4) SLIDE OUT (centre → bas)
// ─────────────────────────────
if (sliding_out) {
    y = lerp(y, room_height + sprite_height, slide_speed);

    if (y > room_height + sprite_height - 2) {
        y = room_height + sprite_height;
        sliding_out = false;
    }
}
