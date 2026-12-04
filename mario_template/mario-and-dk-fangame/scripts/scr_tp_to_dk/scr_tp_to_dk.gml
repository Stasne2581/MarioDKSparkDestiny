function scr_tp_to_dk(){
/// scr_tp_to_mario()

dk_kong = instance_find(oDonkey_kong, 0);
if (dk_kong == noone) exit;

var dist = point_distance(x, y, dk_kong.x, dk_kong.y);
var max_follow_dist = 256;

// ─────────────────────────────────────────────
// Téléportation
// ─────────────────────────────────────────────
if (dist > max_follow_dist && !tp_falling) {

    // Téléport au-dessus de la HITBOX de Mario
    x = dk_kong.x;
    var dk_bbox_h = bbox_bottom - bbox_top;
    y = dk_kong.bbox_top - dk_bbox_h - 200;


    tp_target_y = dk_kong.bbox_top;
    tp_falling = true;

    // Désactive collisions
    mask_index = -1;

    // Reset états
    xspd = 0;
    yspd = 0;
    is_rolling = false;
    is_air_attacking = false;
    in_barrel = false;

    

    // Chute
    yspd = 0.5;
}


}