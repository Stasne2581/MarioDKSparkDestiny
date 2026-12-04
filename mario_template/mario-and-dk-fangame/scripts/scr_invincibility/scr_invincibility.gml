function scr_invincibility(){
/// scr_invincibility()

if (invincible) {
    inv_timer -= 1;

    if (inv_timer <= 0) {
        invincible = false;
    }
}

}
