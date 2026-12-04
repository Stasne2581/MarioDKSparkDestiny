// Démarre l’animation une seule fois
if (!transition_started) {
    transition_started = true;
    image_index = 0;
}

// Avance automatiquement l’animation
// Quand l’animation est terminée
if (image_index >= image_number - 1) {
    // Stop tous les sons si nécessaire
    audio_stop_all();

    // Changer de room
    room_goto(next_room);

    // Détruire l’objet
    instance_destroy();
}
