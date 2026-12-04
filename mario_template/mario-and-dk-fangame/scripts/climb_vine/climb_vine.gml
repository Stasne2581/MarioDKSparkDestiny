function climb_vine()
{
    if (!variable_instance_exists(id, "climb_moving")) climb_moving = false;
    if (!variable_instance_exists(id, "climb_speed_x")) climb_speed_x = 0.5;
    if (!variable_instance_exists(id, "climb_speed_y")) climb_speed_y = 1.5;

    var touching_card_minigame = scr_climb_card_minigame_find(id) != noone;
    var touching_vine = place_meeting(x, y, oVine) || touching_card_minigame;
    var touching_wall = place_meeting(x, y, oWall) 
                        || place_meeting(x, y, oQblock_vine);
    var jump_pressed = variable_global_exists("key_jump_pressed") && global.key_jump_pressed;
    var jump_held = variable_global_exists("key_jump_held") && global.key_jump_held;
    var up_held = variable_global_exists("key_up") && global.key_up;
    var down_held = variable_global_exists("key_down") && global.key_down;
    var crouch_held = variable_global_exists("key_crouch_held") && global.key_crouch_held;
    var left_held = variable_global_exists("key_left") && global.key_left;
    var right_held = variable_global_exists("key_right") && global.key_right;
    var climb_up_held = jump_held || up_held;
    var touching_ground = variable_instance_exists(id, "on_ground") && on_ground;
    if (!touching_ground) {
        touching_ground = place_meeting(x, y + 2, oWall)
                       || place_meeting(x, y + 2, Brick_block)
                       || place_meeting(x, y + 2, oGeyser)
                       || place_meeting(x, y + 2, Brick_block_piece)
                       || place_meeting(x, y + 2, oQblock)
                       || scr_player_is_on_semisolid(2)
                       || !is_undefined(scr_slope_get_player_contact(4));
    }

    if (!is_climbing)
    {
        climb_x = 0;
        climb_y = 0;
        climb_moving = false;
        climb_speed_x = 0.5;
        climb_speed_y = 1.5;

        if (touching_vine && (jump_pressed || climb_up_held))
        {
            is_climbing = true;
        }
    }

    if (is_climbing)
    {
        var ground_stops_climb = touching_ground && !(touching_card_minigame && climb_up_held);

        if (!touching_vine || touching_wall || ground_stops_climb)
        {
            is_climbing = false;
            climb_x = 0;
            climb_y = 0;
            climb_moving = false;
            climb_speed_x = 0.5;
            climb_speed_y = 1.5;
            if (variable_instance_exists(id, "gravity_normal")) grav = gravity_normal;
            if (!ground_stops_climb && variable_instance_exists(id, "yspd")) yspd = max(yspd, 0.35);
            if (variable_instance_exists(id, "wanted_yspd")) wanted_yspd = 0;
            return;
        }

        grav = 0;
        climb_x = right_held - left_held;
        climb_y = (down_held || crouch_held) - climb_up_held;
        climb_moving = (climb_x != 0 || climb_y != 0);

        var climb_sprint_held = variable_global_exists("key_sprint_held") && global.key_sprint_held;
        if (touching_card_minigame) {
            climb_speed_x = climb_sprint_held ? 1.35 : 0.85;
            climb_speed_y = climb_sprint_held ? 2.55 : 1.85;
        } else {
            climb_speed_x = 0.5;
            climb_speed_y = 1.5;
        }
    }
}
