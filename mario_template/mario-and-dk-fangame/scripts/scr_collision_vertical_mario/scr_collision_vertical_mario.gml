function scr_collision_vertical_mario()
{
    
    // ───────── ANTI-STUCK ─────────
var overlap_qblock = instance_place(x, y, oQblock);
if (overlap_qblock != noone)
{
    var start_y = y;
    var max_push = 20;
    var player_center_y = (bbox_top + bbox_bottom) * 0.5;
    var block_center_y = (overlap_qblock.bbox_top + overlap_qblock.bbox_bottom) * 0.5;
    var push_dir = (player_center_y >= block_center_y) ? 1 : -1;

    while (place_meeting(x, y, oQblock) && max_push > 0)
    {
        y += push_dir;
        max_push--;
    }

    if (place_meeting(x, y, oQblock))
    {
        y = start_y;
        max_push = 20;
        push_dir = -push_dir;

        while (place_meeting(x, y, oQblock) && max_push > 0)
        {
            y += push_dir;
            max_push--;
        }
    }

    yspd = 0;
}
    
    if (!variable_instance_exists(id, "was_on_ground")) was_on_ground = false;
        jump_dust = false;
        
    var _subPixel = 0.5;
    var _pixelCheck = _subPixel * sign(yspd);
    var gp_pause_on_brick_break = false;

    // ───────── COLLISIONS SOLIDES ─────────
    if (place_meeting(x, y + yspd, oWall) 
|| place_meeting(x, y + yspd, oGeyser))
{
    if (!was_on_ground && yspd > 2) jump_dust = true;

   while (
    !place_meeting(x, y + _pixelCheck, oWall) &&
    !place_meeting(x, y + _pixelCheck, oGeyser)
)
{
    y += _pixelCheck;
}
    
    if (yspd < 0) block_hit_anim_timer = 14;

    yspd = 0;
    on_ground = true;
}

if (place_meeting(x, y + yspd, oSpiningDoor_dive)) {
    var _dive_vert = variable_instance_exists(id, "air_attack_type")
        && (air_attack_type == "dive" || air_attack_type == "water_dive")
        && !was_on_ground;

    if (_dive_vert) {
        var _vd = instance_place(x, y + yspd, oSpiningDoor_dive);
        if (_vd != noone) with (_vd) { door_triggered = true; door_trigger_x = other.x; }
    } else {
        if (!was_on_ground && yspd > 2) jump_dust = true;
        while (!place_meeting(x, y + _pixelCheck, oSpiningDoor_dive)) y += _pixelCheck;
        if (yspd < 0) block_hit_anim_timer = 14;
        yspd = 0;
        on_ground = true;
    }
}

    if (place_meeting(x, y + yspd, Brick_block))
    {
        var gp_break_brick = false;

        if (yspd > 0 && air_attack_type == "ground_pound")
        {
            var gp_brick_list = ds_list_create();
            var gp_brick_count = collision_rectangle_list(
                bbox_left,
                bbox_top + yspd,
                bbox_right,
                bbox_bottom + yspd,
                Brick_block,
                false,
                true,
                gp_brick_list,
                false
            );

            for (var gp_i = 0; gp_i < gp_brick_count; gp_i++)
            {
                var gp_block = gp_brick_list[| gp_i];
                if (gp_block.object_index == Brick_block_vrai
                    || (gp_block.object_index == oLevelBlock && variable_instance_exists(gp_block, "block_type") && round(gp_block.block_type) == 0))
                {
                    gp_break_brick = true;
                    gp_pause_on_brick_break = true;
                }

                if (!gp_block.is_hit)
                {
                    gp_block.is_hit = true;
                    gp_block.anim_timer = max(gp_block.anim_timer, 10);
                    if (variable_instance_exists(gp_block, "hit_from_ground_pound"))
                    {
                        gp_block.hit_from_ground_pound = true;
                    }
                }
            }

            ds_list_destroy(gp_brick_list);
        }

        if (!gp_break_brick)
        {
            while (!place_meeting(x, y + _pixelCheck, Brick_block)) { y += _pixelCheck; }
            if (yspd < 0)
            {
                var block = instance_place(x, y + _pixelCheck, Brick_block);
                if (block != noone && !block.is_hit)
                {
                    block.is_hit = true;
                    block.anim_timer = 15;
                }
                block_hit_anim_timer = 14;
            }
            yspd = 0;
            on_ground = true;
        }
    }
    
    //qblock
    
    if (place_meeting(x, y + yspd, oQblock))
{
    while (!place_meeting(x, y + _pixelCheck, oQblock))
    {
        y += _pixelCheck;
    }

    if (yspd > 0 && air_attack_type == "ground_pound")
    {
        var gp_qblock_list = ds_list_create();
        var gp_qblock_count = collision_rectangle_list(
            bbox_left,
            bbox_top + yspd,
            bbox_right,
            bbox_bottom + yspd,
            oQblock,
            false,
            true,
            gp_qblock_list,
            false
        );

        for (var gp_qi = 0; gp_qi < gp_qblock_count; gp_qi++)
        {
            var gp_qblock = gp_qblock_list[| gp_qi];
            if (!gp_qblock.is_hit)
            {
                gp_qblock.is_hit = true;
                gp_qblock.anim_timer = max(gp_qblock.anim_timer, 10);
                if (variable_instance_exists(gp_qblock, "hit_from_ground_pound"))
                {
                    gp_qblock.hit_from_ground_pound = true;
                }
            }
        }

        ds_list_destroy(gp_qblock_list);
    }

    if (yspd < 0)
    {
        var block = instance_place(x, y + _pixelCheck, oQblock);
        if (block != noone && !block.is_hit)
        {
            block.is_hit = true;
            block.anim_timer = 15;
            block.sprite_index = Q_block_dead;
            block.image_speed = 0;
            block.image_index = 0;
        }
        block_hit_anim_timer = 14;
    }

    if (yspd >= 0)
    {
        on_ground = true;
    }

    yspd = 0;
}
    
    if (gp_pause_on_brick_break)
    {
        ground_pound_resume_yspd = max(yspd, wanted_yspd);
        ground_pound_slow_yspd = max(0, ground_pound_resume_yspd - 2);
        ground_pound_recover_timer = 0;
        ground_pound_resume_after_pause = true;
        yspd = 0;
        wanted_yspd = 0;
        ground_pound_timer = max(ground_pound_timer, 4);
    }

    

    // ───────── SEMI-SOLIDS ─────────
    if (scr_collision_semi_platform_mario())
    {
        if (rolling_after_barrel) {
            scr_barrel_finish_landing();
        }

        if (air_attack_type == "dive") {
            scr_dive_start_ground_slide();
        } else if (air_attack_type == "ground_pound") {
            ground_pound_landing = true;
            ground_pound_landing_timer = ground_pound_idle_duration;
            air_attack_type = "ground_pound_idle";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            down_key_pressed = false;
            xspd = 0;
            wanted_xspd = 0;
            image_angle = 0;
            global.in_groundpound = true;
            audio_play_sound(ground_pound_idle_snd, 1, false, 10);
        } else if (air_attack_type == "water_dive") {
            air_attack_type = "";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            water_dive_timer = 0;
            down_key_pressed = false;
            image_angle = 0;
        }

        exit;
    }

    var climb_card_floor_contact = scr_climb_card_minigame_floor_contact(id, max(4, abs(yspd) + 4));
    if (yspd >= 0 && !is_undefined(climb_card_floor_contact))
    {
        scr_climb_card_minigame_snap_to_floor(id, climb_card_floor_contact);
        jump_state = "idle";
        if (rolling_after_barrel) {
            scr_barrel_finish_landing();
        }
        exit;
    }

    // ───────── COLLISION PENTE ─────────
var slope_contact = scr_slope_get_player_contact(max(6, abs(yspd) + abs(xspd) * 3 + 4));

if (!is_undefined(slope_contact))
{
    var feet_offset = bbox_bottom - y;
    var slope_lift = scr_slope_get_actor_lift(slope_contact);
    var target_y = slope_contact.surface_y - feet_offset - slope_lift;
    var slope_snap_room = max(8, abs(yspd) + abs(xspd) * 3 + 3);
    var slope_started_jump = (yspd < -0.05);

    // snap sur la pente SEULEMENT si on descend ou qu'on est déjà collé au sol
    if (!slope_started_jump && (yspd >= 0 || on_ground || was_on_ground) && y <= target_y + slope_snap_room)
    {
        y = target_y;
        yspd = 0;
        on_ground = true;
        canJump = 10;
        jump_state = "idle";
        if (variable_instance_exists(id, "slope_support_timer")) slope_support_timer = 4;

        if (rolling_after_barrel) {
            scr_barrel_finish_landing();
        }

        if (air_attack_type == "ground_pound")
        {
            scr_slope_start_ground_pound_slide(slope_contact);
        }
        else if (air_attack_type == "dive")
        {
            scr_dive_start_ground_slide();
        }
        else if (air_attack_type == "water_dive")
        {
            air_attack_type = "";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            water_dive_timer = 0;
            down_key_pressed = false;
            image_angle = 0;
        }
        else if (air_attack_type == "ground_pound_idle" && !ground_pound_landing)
        {
            air_attack_type = "";
            is_air_attacking = false;
            image_angle = 0;
            global.in_groundpound = false;
        }

        exit;
    }
}

if ((on_ground || was_on_ground || (variable_instance_exists(id, "slope_support_timer") && slope_support_timer > 0))
&& scr_slope_try_flat_edge_snap(4))
{
    exit;
}

   // ───────── APPLIQUER DÉPLACEMENT ─────────

    y += yspd;


    // ───────── RESET ET FIN AIR ATTACK SI SOL ─────────
    if (on_ground)
    {
        yspd = 0;
        wanted_yspd = 0;
        is_ground_pounding = false;
        is_dive_attacking = false;

        if (rolling_after_barrel) {
            scr_barrel_finish_landing();
        }

        if (air_attack_type == "ground_pound")
        {
            // Vérifier si on est sur une pente → glisser au lieu de freeze
            var _gp_slope = scr_slope_get_player_contact(8);
            if (!is_undefined(_gp_slope)) {
                scr_slope_start_ground_pound_slide(_gp_slope);
            } else {
                ground_pound_landing = true;
                ground_pound_landing_timer = ground_pound_idle_duration;
                air_attack_type = "ground_pound_idle";
                is_air_attacking = false;
                is_diving = false;
                dive_initialized = false;
                down_key_pressed = false;
                xspd = 0;
                wanted_xspd = 0;
                image_angle = 0;
                global.in_groundpound = true;
                audio_play_sound(ground_pound_idle_snd, 1, false, 10);
            }
        }
        else if (air_attack_type == "dive")
        {
            scr_dive_start_ground_slide();
        }
        else if (air_attack_type == "water_dive")
        {
            air_attack_type = "";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            water_dive_timer = 0;
            down_key_pressed = false;
            image_angle = 0;
        }
        else if (air_attack_type == "ground_pound_idle" && !ground_pound_landing)
        {
            air_attack_type = "";
            is_air_attacking = false;
            image_angle = 0;
            global.in_groundpound = false;
        }
    }
    

    
}
