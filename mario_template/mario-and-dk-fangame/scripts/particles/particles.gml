function particles() {
    // ───────── PARTICULES DE FREINAGE ─────────
    if (is_braking) {
        var _x = x;
        var _y = y + 13;

        if (brake_dst == true) {
            var p = instance_create_layer(_x, _y, "Particles", brake_dust);

            // Inversion selon direction
            p.image_xscale = going_left ? 1 : -1;

            brake_dst = false;
        }
    }

    // ───────── PARTICULES DE CHUTE ─────────
    if (jump_dust) {
        fall_dst = true
        var _x2 = x;
        var _y2 = y + 13; // ajuster si nécessaire pour le sol

        if (fall_dst == true) {
            var f = instance_create_layer(_x2, _y2, "Particles", fall_dust);

            // Inversion selon direction
            f.image_xscale = going_left ? 1 : -1;

            fall_dst = false; // reset flag pour éviter plusieurs particules par step
        }
    }
}