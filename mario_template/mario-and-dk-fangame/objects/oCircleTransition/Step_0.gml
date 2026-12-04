if (phase == "close") {
    transition_image += transition_speed;

    if (transition_image >= sprite_get_number(close_sprite) - 1) {
        transition_image = sprite_get_number(close_sprite) - 1;
        scr_prefetch_common_sprites();
        phase = "loading";

        if (next_room != noone && next_room >= 0) {
            audio_stop_all();
            room_goto(next_room);
        } else {
            phase = "open";
            transition_image = 0;
        }
    }
}
else if (phase == "open") {
    transition_image += transition_speed;

    if (transition_image >= sprite_get_number(open_sprite) - 1) {
        if (transition_kind == "pipe_room") {
            global.pipe_transition_busy = false;
        }

        instance_destroy();
    }
}
