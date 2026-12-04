function scr_move_particles(){
/// scr_move_particles(_x, _y, _hsp, _on_ground, _facing)
/// _facing = 1 (droite) / -1 (gauche)

var xx = argument0;
var yy = argument1;
var hsp = abs(argument2);
var ground = argument3;
var face = argument4;

// seulement si au sol et qu'on bouge
if (ground && hsp > 0.5) {

    var dir = (face == 1) ? 180 : 0;

    part_type_direction(global.pt_dust, dir - 30, dir + 30, 0, 0);
    part_system_position(global.ps_move, xx, yy + 8);
    part_particles_create(global.ps_move, xx, yy + 8, global.pt_dust, 1);
}

}