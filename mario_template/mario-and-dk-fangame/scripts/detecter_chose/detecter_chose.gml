function detect(){
if (instance_exists(oPlayer_world)) {
    if (room == worldmap1) {
        if (os_type == os_switch) {
            load_game_switch(global.current_save_slot);
        } else {
            load_game(global.current_save_slot);
        }
    }
} 
}
