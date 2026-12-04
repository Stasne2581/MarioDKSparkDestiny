if (global.coins > coins_prev) {
    coins_shake_timer = 6;
    coins_shake_power = 4;

    // Check rollover
    if (global.coinss > 99) {
        global.coinss = 0;
        if (scr_multiplayer_active()) {
            scr_coop_life_set(1, scr_coop_life_get(1) + 1);
            scr_coop_life_set(2, scr_coop_life_get(2) + 1);
        } else {
            global.life += 1;
        }

        // Message et son 1UP
        show_oneup = true;
        oneup_timer = 0;
        audio_play_sound(one_up_sound, 1, false);
    }
}

coins_prev = global.coins;

// Décrément du shake
if (coins_shake_timer > 0) coins_shake_timer--;

// Timer du message 1UP
if (show_oneup) {
    oneup_timer++;
    if (oneup_timer >= oneup_duration) {
        show_oneup = false;
        oneup_timer = 0;
    }
}
