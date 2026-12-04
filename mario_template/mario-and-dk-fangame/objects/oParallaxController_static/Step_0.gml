// Position du joueur
var px = oCamera.x;


// Défilement horizontal parallax

layer_x("bg_mid", (-px * factor_mid) mod bg_mid_width);
