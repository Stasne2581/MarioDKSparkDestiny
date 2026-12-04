function scr_water(){
    
    
    
    if (!variable_instance_exists(id, "was_in_water")) was_in_water = false;
    
        
    
    var feet_y = bbox_bottom;
    var chest_y = bbox_top + ((bbox_bottom - bbox_top) * 0.45);

    var touching_surface = place_meeting(x, feet_y + 1, oWater);
    var in_water_full = place_meeting(x, chest_y, oWater);
    var near_surface = false;
    var water_surface_margin = 14;
    if (object_index == oDonkey_kong) {
        water_surface_margin = 30;
    }
    var water_inst = instance_position(x, chest_y, oWater);

    if (water_inst != noone)
    {
        near_surface = chest_y <= water_inst.bbox_top + water_surface_margin;
    }

    // reset états
    water_surface = false;
    water_full = false;

    if (((touching_surface && !in_water_full) || near_surface) && !on_ground)
    {
        water_surface = true;
        in_water = false;
        grav = gravity_normal;
        canJump = 1;
        
        // Musique normale
    if (variable_global_exists("music_under")) scr_audio_gain_if_valid(global.music_under, 0, 10);
    if (variable_global_exists("music_above")) scr_audio_gain_if_valid(global.music_above, 1.5, 10);
    if (variable_global_exists("rain_under")) scr_audio_gain_if_valid(global.rain_under, 0, 10);
    if (variable_global_exists("rain_above")) scr_audio_gain_if_valid(global.rain_above, 1.5, 10);
    }
    else if (in_water_full)
{
    // 🔥 DETECTION ENTRÉE DANS L’EAU
    if (!was_in_water)
    {
        // 💥 IMPACT EAU → on casse la vitesse verticale
        if (yspd > 2)
        {
            yspd *= 0.05; // 🔥 ralentit brutalement la chute
        }

        if (air_attack_type == "dive")
        {
            air_attack_type = "";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            dive_available = true;
            global.in_groundpound = false;
            down_key_pressed = false;
            wanted_xspd = 0;
            wanted_yspd = 0;
            water_dive_timer = 0;
            water_dive_cooldown = max(1, round(room_speed * 0.18));
            image_angle = 0;
            xspd *= 0.35;
        }
    }

    if (!in_water) {
        in_water = true;
        if (variable_global_exists("music_under")) scr_audio_gain_if_valid(global.music_under, 1.5, 10);
    if (variable_global_exists("music_above")) scr_audio_gain_if_valid(global.music_above, 0, 10);
    if (variable_global_exists("rain_under")) scr_audio_gain_if_valid(global.rain_under, 1.5, 10);
    if (variable_global_exists("rain_above")) scr_audio_gain_if_valid(global.rain_above, 0, 10);
    }

    water_full = true;
    dive_available = true;
    grav = gravity_water;

    
}
    else
    {
        in_water = false;
        grav = gravity_normal;
    }

    was_in_water = in_water_full;
    

} 

    
 
