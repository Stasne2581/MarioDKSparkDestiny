if (moving_down) {
    if (y < target_y) {
        y += 4; // vitesse du mouvement
        if (y >= target_y) {
            y = target_y;
            moving_down = false;
        }
    }
}

