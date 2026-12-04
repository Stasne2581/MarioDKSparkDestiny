camWidth  = 341.5;
camHeight = 192;

xToo = x;
yToo = y;

follow = noone; // on attendra que le joueur apparaisse

camera = camera_create_view(x, y, camWidth, camHeight, 0, noone, -1, -1, -1, -1);

view_enabled = true;
view_set_camera(0, camera);
