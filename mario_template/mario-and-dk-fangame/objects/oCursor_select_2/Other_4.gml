/// --- Room Start Event oCursor_select_2 ---

delay_timer = 0;

sliding_in  = false;
sliding_out = false;
slide_done  = false;

// reset cascade
for (var i = 0; i < item_count; i++) {
    item_offset[i] = -room_height;
    item_delay[i]  = i * 6;
}
