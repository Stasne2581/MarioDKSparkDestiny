// ─────────────────────────────
// ANIMATION HIT
// ─────────────────────────────
if (is_hit)
{
    if (hit_from_ground_pound)
    {
        image_speed = 0;
        var gp_burst_x = x - sprite_get_xoffset(spr_Brick_no_hit);
        var gp_burst_y = y - sprite_get_yoffset(spr_Brick_no_hit);
        var gp_ps_brick_break;
        if (layer != -1 && layer_exists(layer)) {
            gp_ps_brick_break = part_system_create_layer(layer, false);
        } else {
            gp_ps_brick_break = part_system_create();
            part_system_depth(gp_ps_brick_break, depth);
        }

        part_particles_burst(gp_ps_brick_break, gp_burst_x, gp_burst_y, brick_tombe);
        audio_play_sound(snd_break, 1, false);
        scr_online_send_block_state(id, true);
        if (variable_instance_exists(id, "from_temp_coin")
            && from_temp_coin
            && variable_instance_exists(id, "owner_coin")
            && instance_exists(owner_coin)) {
            owner_coin.temp_coin_brick_broken = true;
            owner_coin.temp_coin_brick = noone;
            owner_coin.visible = false;
        }
        instance_destroy();
        exit;
    }

    anim_timer--;

    if (sprite_index != spr_Brick_hit)
    {
        sprite_index = spr_Brick_hit;
        image_index = 0;
        image_speed = 0.8;
    }

    if (anim_timer > 5)
    {
        y = y_start - 4;
    }
    else
    {
        y = y_start;
    }

    if (image_index >= 3)
    {
        image_speed = 0;
        var burst_x = x - sprite_get_xoffset(spr_Brick_no_hit);
        var burst_y = y - sprite_get_yoffset(spr_Brick_no_hit);
        var ps_brick_break;
        if (layer != -1 && layer_exists(layer)) {
            ps_brick_break = part_system_create_layer(layer, false);
        } else {
            ps_brick_break = part_system_create();
            part_system_depth(ps_brick_break, depth);
        }

        part_particles_burst(ps_brick_break, burst_x, burst_y, brick_tombe);

        audio_play_sound(snd_break, 1, false);

        scr_online_send_block_state(id, true);
        if (variable_instance_exists(id, "from_temp_coin")
            && from_temp_coin
            && variable_instance_exists(id, "owner_coin")
            && instance_exists(owner_coin)) {
            owner_coin.temp_coin_brick_broken = true;
            owner_coin.temp_coin_brick = noone;
            owner_coin.visible = false;
        }
        instance_destroy();
    }

    exit;
}


// ─────────────────────────────
// IDLE
// ─────────────────────────────
y = y_start;


// ─────────────────────────────
// DÉTECTION COUP PAR DESSOUS
// ─────────────────────────────
var p = scr_block_find_hitter(id, 8, 10);

if (p != noone)
{
    var ground_pound_hit = scr_block_hitter_ground_pound(p);
    var hit_from_below = scr_block_hitter_from_below(p, id);
    var shell_from_below = scr_block_shell_hits_from_below(p, id, 8, 10);
    var shell_hit = scr_block_hitter_is_shell(p);

    if (hit_from_below || shell_from_below || shell_hit || ground_pound_hit)
    {
        is_hit = true;
        anim_timer = 10; // durée totale anim
        hit_from_ground_pound = ground_pound_hit;
        sprite_index = spr_Brick_hit;
        image_index = 0;
        image_speed = 0.8;

        // stop le joueur seulement pour le coup par dessous
        if (hit_from_below || shell_from_below) {
            scr_block_stop_hitter_y(p);
        }
    }
}

scr_online_track_block_state(id);
