depth = -100000;

fog_tick = 0;
fog_world_x = x;
fog_world_y = y;
fog_draw_z = fog_z;
fog_cached_vb = -1;
fog_cache_key = "";
fog_uv = sprite_get_uvs(spr_water_blue, 0);
fog_texture = sprite_get_texture(spr_water_blue, 0);

map_fog_tile_layers = [tile_layer_1, tile_layer_2, tile_layer_3];
map_fog_tile_layer_ids = [-1, -1, -1];
map_fog_tile_layer_visible = [true, true, true];
map_fog_tile_layer_saved = [false, false, false];

map_fog_skip_objects = [
    oMapFog,
    obj_camera,
    oCamera,
    oCamera_world,
    oPlayer,
    oPlayer_world,
    oDonkey_kong,
    oDonkey_kong_world,
    obj_GUI,
    Object15,
    oPostProcess,
    oControls,
    oController,
    oGameController,
    oGame,
    oButtons,
    oPlay,
    oOptions,
    oCircleTransition,
    oRound_mask,
    oFadeIn,
    oFadeOut,
    oFadeIn_pause,
    oCursor_select,
    oCursor_select_2,
    oCursor_select_pause,
    oMusicController_beach,
    oMusicController_beach2,
    oMusicController_kirby
];
map_fog_skip_map = -1;
