/// --- Step Event oCursor_select_2 ---

// ─────────────────────────────
// 1) DELAY AVANT SLIDE IN
// ─────────────────────────────
if (!slide_done && !sliding_in) {
    delay_timer++;
    if (delay_timer >= delay_time) sliding_in = true;
    // PAS de exit ici
}


// ─────────────────────────────
// 2) SLIDE IN (haut → centre, CASCADE)
// ─────────────────────────────
if (sliding_in) {
    var all_done = true;

    for (var i = 0; i < item_count; i++) {
        if (item_delay[i] > 0) {
            item_delay[i]--;
            all_done = false;
        } else {
            item_offset[i] = lerp(item_offset[i], target_offset, slide_speed);
            if (abs(item_offset[i] - target_offset) > 0.5) all_done = false;
        }
    }

    if (all_done) {
        sliding_in = false;
        slide_done = true;
    }

    exit; // OK ici
}


// ─────────────────────────────
// 3) SLIDE OUT (centre → haut) — RETOUR SEULEMENT
// ─────────────────────────────
if (sliding_out && is_back) {

    var finished = true;

    for (var i = 0; i < item_count; i++) {
        item_offset[i] = lerp(item_offset[i], -room_height, slide_speed);
        if (item_offset[i] > -room_height + 2) finished = false;
    }

    if (finished) {
        room_goto(next_room);
    }

    exit;
}


// ─────────────────────────────
// 4) INPUTS
// ─────────────────────────────

var upKey     = global.key_up

var downKey   = global.key_down

var selectKey = global.key_select

var backKey   = global.key_sprint

// Cooldown
if (nav_cooldown > 0) nav_cooldown--;

var max_cursor = item_count;

if (nav_cooldown <= 0) {

    // Navigation
    if (downKey && cursor_index < max_cursor) {
        cursor_index++;
        audio_play_sound(menu_switch_sound, 4, false);
        nav_cooldown = nav_delay;
    }

    if (upKey && cursor_index > 1) {
        cursor_index--;
        audio_play_sound(menu_switch_sound, 4, false);
        nav_cooldown = nav_delay;
    }

    // ─────────────
    // SÉLECTION (PAS DE SLIDE)
    // ─────────────
    if (selectKey) {

    global.current_save_slot = cursor_index;

    if (variable_global_exists("level_names")) {
        if (os_type == os_switch) {
            load_game_switch(global.current_save_slot);
        } else {
            load_game(global.current_save_slot);
        }
    }

    audio_play_sound(entering_sound, 4, false);
    room_goto(save_select_1);

    nav_cooldown = nav_delay;
}

    // ─────────────
    // RETOUR (AVEC SLIDE OUT)
    // ─────────────
    if (backKey) {
        is_back = true;
        sliding_out = true;
        next_room = game_start;
        nav_cooldown = nav_delay;
    }
}
