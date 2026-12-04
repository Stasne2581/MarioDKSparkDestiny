function scr_prefetch_common_sprites() {
    var _list = [
        "mario_idle", "mario_idle_l", "mario_walk", "mario_walk_l",
        "mario_run", "mario_run_l", "mario_sprint", "mario_sprint_l",
        "mario_jump1", "mario_jump1_l", "mario_jump2", "mario_jump2_l",
        "mario_jump_fall", "mario_jump_fall_l",
        "mario_jump_sprint1", "mario_jump_sprint1_l",
        "mario_jump_sprint2", "mario_jump_sprint2_l",
        "mario_jump_sprint_fall", "mario_jump_sprint_fall_l",
        "mario_jump_hit", "mario_jump_hit_l",
        "mario_roll", "mario_roll_l",
        "mario_skid", "mario_skid_l",
        "mario_slide", "mario_slide_l",
        "mario_crouch", "mario_crouch_l",
        "mario_damage",
        "mario_climb",
        "mario_swim", "mario_swim_l",
        "mario_groundpound", "mario_groundpound_l",
        "dive", "dive_l",
        "mario_hammer", "mario_hammer_l",
        "dk_idle", "dk_idle_l", "dk_walk", "dk_walk_l",
        "goomba_walk", "goomba_walk_l",
        "koopa_green_walk", "koopa_green_walk_l",
        "koopa_green_in_shell",
        "spr_level_pipe",
        "transition_in_level_round", "transition_after_level_round"
    ];

    for (var _i = 0; _i < array_length(_list); _i++) {
        var _spr = asset_get_index(_list[_i]);
        if (_spr >= 0) {
            sprite_prefetch(_spr);
        }
    }
}
