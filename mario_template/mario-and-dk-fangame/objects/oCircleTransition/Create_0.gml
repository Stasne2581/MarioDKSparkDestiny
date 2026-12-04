phase = "close";
transition_image = 0;
transition_speed = variable_global_exists("circle_transition_speed") ? global.circle_transition_speed : 0.45;
close_sprite = variable_global_exists("circle_transition_close_sprite") ? global.circle_transition_close_sprite : transition_in_level_round;
open_sprite = variable_global_exists("circle_transition_open_sprite") ? global.circle_transition_open_sprite : transition_after_level_round;
next_room = variable_global_exists("circle_transition_next_room") ? global.circle_transition_next_room : worldmap1;
transition_kind = variable_global_exists("circle_transition_kind") ? global.circle_transition_kind : "room";
