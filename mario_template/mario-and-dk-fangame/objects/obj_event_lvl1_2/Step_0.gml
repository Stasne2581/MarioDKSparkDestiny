if (moving_up) {

    if (y > target_y) {
        y -= speed_y;

        if (y <= target_y) {
            y = target_y;
            moving_up = false;
        }
    }
    else {
        y = target_y;
        moving_up = false;
    }
}
