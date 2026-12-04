function scr_fade_in(){
// Assigne le sprite
sprite_index = side_fade_in;

// Démarre l’animation automatiquement
image_index = 1;     // commence à la première frame
image_speed = 1;   // vitesse de l’animation


transition_started = false


if (!transition_started) {
    transition_started = true;
    image_index = 0;
}


}