sprite_index = level_bubble;
image_index = 0;
image_speed = 0;








transition_sprite = transition_in_level_round;
level_room = "Level_1_3__1"; // la room que cette bulle représente
transition_started = false;
transition_finished = false;
transition_image = 0;
transition_speed = 0.4;
music_gain = 1;
music_fade_speed = 0.02;
target_room = inter1_3; // room à charger après la transition
if (height_ground_z == 0) height_ground_z = 201; // garde la valeur placée dans l'éditeur si elle existe

// hauteur VISUELLE uniquement
