// Quand l’animation est terminée, change de room
if (image_index >= image_number - 1) {
    audio_stop_all()
    room_goto(next_room);
}

if (!transition_started) {
    transition_started = true;
    image_index = 0;
}
