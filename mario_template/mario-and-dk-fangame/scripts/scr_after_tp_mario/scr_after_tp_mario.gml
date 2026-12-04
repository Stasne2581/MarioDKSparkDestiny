function scr_after_tp_mario(){
if (tp_falling) {
    sprite_index = facing_left ? mario_roll_l : mario_roll;
    image_index = 1;
    yspd = min(yspd + grav, termVel);
    y += yspd;

    // Contact hitbox DK → Mario
    if (bbox_bottom >= dk_kong.bbox_top) {

        // Alignement parfait
        y += dk_kong.bbox_top - bbox_bottom;

        tp_falling = false;
        yspd = 0;

        // Réactive collisions
        mask_index = sprite_index;

        // Retour normal
        sprite_index = mario_idle;
        image_speed = 1;
        
        
    }

    exit;
}


}