function scr_player_inputs(){

var _can_input = true;
if (variable_instance_exists(id, "canpasmove")) {
    _can_input = !canpasmove;
} else if (instance_exists(oPlayer)) {
    _can_input = !oPlayer.canpasmove;
}

if (_can_input) {

/// INPUTS

rightKey = global.key_right;
leftKey  = global.key_left;

jumpKeyPressed   = global.key_jump_pressed;
sprintKeyPressed = global.key_sprint_held;

rollKey    = global.key_ability_dk;
press_down = global.key_crouch_held;
downKey    = global.key_dive;
diveKey    = global.key_dive;

/// Dive déclenché par bas ou touche C
doDive = downKey || diveKey;

/// Direction
moveDir = rightKey - leftKey;

/// Empêcher sprint pendant dive
if (is_diving) {
    sprintKeyPressed = false;
}

/// Barrel lock
if (in_barrel) {
    xspd = 0;
    yspd = 0;
    grav = 0;
    canJump = 0;
    exit;
}

}
}
