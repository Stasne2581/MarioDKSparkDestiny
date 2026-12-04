var _spr = onoff_block_active ? onoff_block_solid_sprite : onoff_block_ghost_sprite;
var _alpha = onoff_block_active ? 1 : 0.55;
draw_sprite_ext(_spr, 0, x, y, image_xscale, image_yscale, 0, c_white, _alpha);
