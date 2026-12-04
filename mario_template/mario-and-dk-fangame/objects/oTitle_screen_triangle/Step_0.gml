if (!slide_done) {

    // Interpolation fluide vers le centre
    x = lerp(x, target_x, slide_speed);

    // Sécurité : quand on est assez proche, on stop
    if (abs(x - target_x) < 0.5) {
        x = target_x;
        slide_done = true;
    }
}
