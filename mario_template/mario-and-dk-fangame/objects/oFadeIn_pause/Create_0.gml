// Assigne le sprite
sprite_index = side_fade_in;

// Initialisation de l’animation
image_index = 0;       // commence à la première frame
image_speed = 1;       // vitesse de l’animation
transition_started = false;

// Room de destination après la transition
// On prend la room sauvegardée si elle existe, sinon la room actuelle
if (variable_global_exists("saved_room")) {
    next_room = global.saved_room;
} else {
    next_room = room;
}
