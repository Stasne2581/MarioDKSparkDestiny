if (scr_pipe_apply_arrival(id)) {
    exit;
}

if (global.tp_target == "A") {
    var tp = instance_find(oPlayer_A_tp, 0);
    if (tp != noone) {
        x = tp.x;
        y = tp.y + 16;
        audio_play_sound(pipe_enter, 2, false);
        pipe_state = "anim_out";
        pipe_timer = 0;
        pipe_duration = 14;
        sprite_index = going_left ? mario_idle : mario_idle_l;
        image_index = 0;
        image_speed = 0;
    }
    global.tp_target = "";
}
