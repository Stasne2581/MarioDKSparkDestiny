function scr_collision_vertical(){
/// scr_collision_vertical()

var _subPixel = 0.5;
var _pixelCheck = _subPixel * sign(yspd);

// --- Collision avec murs et blocs ---
if (place_meeting(x, y + yspd, oWall)) {

    var dir = sign(yspd);

    while (!place_meeting(x, y + dir, oWall)) {
        y += dir;
    }

    yspd = 0;
}



// --- Collision avec Brick_block ---
else if (place_meeting(x, y + yspd, Brick_block)) {

    while (!place_meeting(x, y + _pixelCheck, Brick_block)) {
        y += _pixelCheck;
    }

    // Coup dessous
    if (yspd < 0) {
        var block = instance_place(x, y + _pixelCheck, Brick_block);
        if (block != noone && !block.is_hit) {
            block.is_hit = true;
            block.anim_timer = 15;
            block.sprite_index = spr_Brick_hit;
            block.image_speed = 1;
            block.image_index = 0;
        }
    }

    yspd = 0;
}

// --- Collision avec oQblock ---
else if (place_meeting(x, y + yspd, oQblock)) {

    while (!place_meeting(x, y + _pixelCheck, oQblock)) {
        y += _pixelCheck;
    }

    // Coup dessous
    if (yspd < 0) {
        var block = instance_place(x, y + _pixelCheck, oQblock);
        if (block != noone && !block.is_hit) {
            block.is_hit = true;
            block.anim_timer = 15;
            block.sprite_index = Q_block_dead;
            block.image_speed = 1;
            block.image_index = 0;
        }
    }

    yspd = 0;
}

// --- Collision avec plateformes semi-solides (only downwards) ---
if (yspd >= 0 && place_meeting(x, y + yspd, oSemiSolid)) {
    var plat = instance_place(x, y + yspd, oSemiSolid);
    var plat_blocked_by_floor = plat != noone && plat.object_index == oBalance_plat_collision && scr_balance_plat_has_floor_between(id, plat);

    if (plat != noone && !plat_blocked_by_floor && bbox_bottom <= plat.bbox_top + 4) {
        while (!place_meeting(x, y + _pixelCheck, oSemiSolid)) {
            y += _pixelCheck;
        }
        yspd = 0;
    }
}

var climb_card_floor_contact = scr_climb_card_minigame_floor_contact(id, max(4, abs(yspd) + 4));
if (yspd >= 0 && !is_undefined(climb_card_floor_contact)) {
    scr_climb_card_minigame_snap_to_floor(id, climb_card_floor_contact);
}

var slope_contact = scr_slope_get_player_contact(max(4, abs(yspd) + 4));
if (!is_undefined(slope_contact))
{
    scr_slope_apply_contact(slope_contact);
}

// --- Collision avec Brick_block_piece ---
if (place_meeting(x, y + yspd, Brick_block_piece)) {
    while (!place_meeting(x, y + _pixelCheck, Brick_block_piece)) {
        y += _pixelCheck;
    }

    if (yspd < 0) {
        var block = instance_place(x, y + _pixelCheck, Brick_block_piece);
        if (block != noone && !block.is_hit) {
            block.is_hit = true;
            block.anim_timer = 15;
            block.sprite_index = spr_Brick_hit;
            block.image_speed = 1;
            block.image_index = 0;
        }
    }

    yspd = 0;
}

// Appliquer déplacement vertical
y += yspd;

    
// --- Réinitialiser états si au sol ---
on_ground = place_meeting(x, y + 1, oWall) 
             || place_meeting(x, y + 1, Brick_block) 
             || place_meeting(x, y + 1, oGeyser) 
             || place_meeting(x, y + 1, Brick_block_piece) 
             || place_meeting(x, y + 1, oQblock) 
             || place_meeting(x, y + 1, oSemiSolid)
             || !is_undefined(scr_slope_get_player_contact(4))
             || !is_undefined(scr_climb_card_minigame_floor_contact(id, 2));
    
    

if (on_ground) {
    is_ground_pounding = false;
    is_dive_attacking = false;
    if (rolling_after_barrel) {
        scr_barrel_finish_landing();
    }
    xspd = 0;
}

}
