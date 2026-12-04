function legacy_slope_l_save_game(){
    if (os_type == os_switch) {
        var _file_switch = file_text_open_write_switch("save.txt");

        file_text_write_real(_file_switch, oPlayer.coins);
        file_text_write_real(_file_switch, oPlayer.life);
        file_text_close_switch(_file_switch);
        return;
    }

    var _file = file_text_open_write("save.txt");
    file_text_write_real(_file, oPlayer.coins);
    file_text_write_real(_file, oPlayer.life);
    file_text_close(_file);

}

function legacy_slope_l_load_game()
{
    if (os_type == os_switch) {
        if (__save_file_exists("save.txt"))
        {
            var _file_switch = file_text_open_read_switch("save.txt");

            oPlayer.coins = file_text_read_real(_file_switch);
            oPlayer.life = file_text_read_real(_file_switch);
            __file_text_close_switch_read(_file_switch);
        }

        return;
    }

    if (file_exists("save.txt"))
{
    var _file = file_text_open_read("save.txt");
    oPlayer.coins = file_text_read_real(_file);
    oPlayer.life = file_text_read_real(_file);
    file_text_close(_file);
}
}
