function scr_crouch(){
/// scr_crouch()

var _crouch_held = variable_global_exists("key_crouch_held") && global.key_crouch_held;
var _grounded = variable_instance_exists(id, "on_ground") && on_ground;

if (!_crouch_held || !_grounded) {
    is_crouching = false;
    crouch_anim_playing = false;
    exit;
}

var _slope_contact = scr_slope_get_player_contact(8);
var _slide_now = !is_undefined(_slope_contact) && abs(xspd) > 0.35;

if (_slide_now) {
    is_crouching = true;
    crouch_anim_playing = false;
    exit;
}

// Début d’accroupissement
if (_crouch_held && !is_crouching) {
    sprite_index = going_left ? mario_crouch_animation_l : mario_crouch_animation;
    image_index = 0;
    image_speed = 0.9;
    is_crouching = true;
    crouch_anim_playing = true;
}

// Animation accroupissement
if (crouch_anim_playing) {
    if (image_index >= image_number - 1) {
        sprite_index = going_left ? mario_crouch_animation_l : mario_crouch_animation;
        image_speed = 0;
        crouch_anim_playing = false;
    }
    
}
    
    

}
