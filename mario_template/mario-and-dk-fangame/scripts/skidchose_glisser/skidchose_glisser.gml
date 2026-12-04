function scr_skidchose_glisser(){
var moveDir = argument0;

// Conditions de base
var on_ground = place_meeting(x, y + 1, oWall) || place_meeting(x, y + 1, Brick_block);

// Détection du demi-tour
if (
    on_ground &&
    moveDir != 0 &&
    sign(xspd) != 0 &&
    moveDir != sign(xspd) &&
    abs(xspd) > 1
) {
    is_skidding = true;
    skid_speed = xspd;
}

// Appliquer le skid
if (is_skidding) {

    // Freinage progressif
    skid_speed -= skid_friction * sign(skid_speed);
    xspd = skid_speed;


    // Fin du skid
    if (abs(skid_speed) <= skid_min_speed) {
        is_skidding = false;
        xspd = 0;
    }
}
}