// Animation visuelle identique au champignon normal.
if (!variable_instance_exists(id, "mushroom_anim_cycle")) mushroom_anim_cycle = 48;
if (!variable_instance_exists(id, "mushroom_anim_timer")) mushroom_anim_timer = irandom(mushroom_anim_cycle - 1);

mushroom_anim_timer = (mushroom_anim_timer + 1) mod max(1, mushroom_anim_cycle);
var _anim_phase = mushroom_anim_timer / max(1, mushroom_anim_cycle);
var _step_wave = sin(_anim_phase * pi * 4);
var _side_wave = sin(_anim_phase * pi * 2);

mushroom_anim_squash = power(max(0, _step_wave), 1.7);
mushroom_anim_stretch = power(max(0, -_step_wave), 1.35);
mushroom_anim_lean = _side_wave;
mushroom_anim_bob = -mushroom_anim_stretch * 0.75 + mushroom_anim_squash * 0.12;

function _life_mushroom_hits_solid(_tx, _ty, _downward) {
    return place_meeting(_tx, _ty, oWall)
        || place_meeting(_tx, _ty, Brick_block)
        || place_meeting(_tx, _ty, Brick_block_piece)
        || place_meeting(_tx, _ty, Brick_block_piece_1)
        || place_meeting(_tx, _ty, oQblock)
        || place_meeting(_tx, _ty, oQblock_piece)
        || place_meeting(_tx, _ty, oQblock_mushroom)
        || place_meeting(_tx, _ty, oQblock_vine)
        || place_meeting(_tx, _ty, oLevelBlock)
        || place_meeting(_tx, _ty, oTempCoinBrick)
        || place_meeting(_tx, _ty, oGeyser)
        || place_meeting(_tx, _ty, oOnOffBlock)
        || place_meeting(_tx, _ty, oLevelPipe)
        || (_downward && place_meeting(_tx, _ty, oSemiSolid));
}

// Mouvement
var base_speed = 0.5;
xspd = facing * base_speed;

// Gravité
yspd += grav;
if (yspd > termVel) yspd = termVel;

// Collision horizontale
if (_life_mushroom_hits_solid(x + xspd, y, false)) {
    facing *= -1; // inverse la direction
} else {
    x += xspd;
}

// Collision verticale
on_ground = false;
if (_life_mushroom_hits_solid(x, y + yspd, yspd >= 0)) {
    if (yspd != 0) {
        var _v_step = 0.5 * sign(yspd);
        var _v_left = abs(yspd);

        while (_v_left > 0 && !_life_mushroom_hits_solid(x, y + _v_step, yspd >= 0)) {
            y += _v_step;
            _v_left -= 0.5;
        }
    }

    if (yspd >= 0) on_ground = true;
    yspd = 0;
} else {
    y += yspd;
}

if (on_ground || yspd >= 0) {
    var _slope_contact = scr_slope_get_enemy_contact(max(4, abs(yspd) + 4), max(4, abs(xspd) + 4));
    scr_slope_apply_contact(_slope_contact);
}

if (!variable_instance_exists(id, "collected")) collected = false;

if (!collected && (place_meeting(x, y, oPlayer) || place_meeting(x, y, oDonkey_kong))) {
    var p = instance_place(x, y, oPlayer);
    if (p == noone) p = instance_place(x, y, oDonkey_kong);

    if (p != noone) {
        collected = true;

        if (scr_multiplayer_active()) {
            var _slot = (p.object_index == oDonkey_kong) ? 2 : 1;
            scr_coop_life_set(_slot, scr_coop_life_get(_slot) + 1);
            if (variable_instance_exists(p, "life")) {
                p.life = scr_coop_life_get(_slot);
            }
        } else {
            if (!variable_global_exists("life")) {
                global.life = variable_instance_exists(p, "life") ? p.life : 5;
            }

            global.life += 1;

            with (oPlayer) {
                if (variable_instance_exists(id, "life")) life = global.life;
            }

            with (oDonkey_kong) {
                if (variable_instance_exists(id, "life")) life = global.life;
            }
        }

        if (asset_get_index("one_up_sound") != -1) audio_play_sound(one_up_sound, 2, false);
        instance_destroy();
    }
}
