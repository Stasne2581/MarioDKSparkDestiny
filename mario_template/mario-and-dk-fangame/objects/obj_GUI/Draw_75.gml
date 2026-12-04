if (variable_global_exists("player_death_transition_active") && global.player_death_transition_active) {
    var _transition_frame = min(floor(global.player_death_transition_image), sprite_get_number(transition_in_level_round) - 1);

    draw_sprite(
        transition_in_level_round,
        _transition_frame,
        display_get_gui_width() * 0.5,
        display_get_gui_height() * 0.5
    );
}
