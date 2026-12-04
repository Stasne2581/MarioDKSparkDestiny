Hello, thanks for downloading my old project I made with my friends.

if you want to use this as your starting point to continue your own idea you can do it, as long as you credit those names as base game creator:
Stasne2 (Main Programmer, Artist), ZzeCrazy (Artist), and Ghostmine34 (Programmer)


you can either do your own idea or continue ours with the sprites listed in the plans file.
if you need more information about what we planned for OUR game, you can contact me on discord, I'll give you everything you need: Stasne2



HOW TO OPEN

You need to have GameMaker installed, just click on the "mario-and-dk-fangame file", and double click on "mariodk_v12.2.yyp" wich will open the project.

HOW TO EDIT LEVELS

Editing levels is really easy because of GameMaker's room editor.
If you want to place ground (texture) you just need to use the tileset system in gamemaker.
For the collisions, just use the solids block used in the first levels and fill the entire level where mario needs to touch the ground.
For editing the background, it's less simpler because you'll need to create an object (I recommend duplicating the existing object used for the background in level 1) and you will need to change manually the y coordinates and the textures for every new background.

HOW TO CONNECT LEVELS TO THE WORLD MAP

To connect your level to the world map, you will need to create a "level_bubble", or use an existing bubble (Level_bubble is just because of the texture looking like a bubble) in it, you will need to asign a loading room, and a level room. you can also choose if your level is alway unlocked, or need a certain level played to be unlocked. (you must code it, but there's an example in the level 2 bubble because you need the level 1 to be done before entering in it)

About the save system, it is also made for the switch hardware. I also put in the file, an app that you can use to convert your game into a playable switch game (there's a lot of lag in the worldmap on switch)

HOW TO USE WORLDMAP

Our way to do the map is inefficiant (I recommend changing it to a tile map with heights system)
You need to create a texture for each wall/ground you want to add, and you need to create an object that will be child of a parent (there are parents for each wall angle, and ground)
Once you have your object, you must add it into the room of the worldmap, and you need a lot of patience because you must place it somewhere, lauch the game and see how it looks, ajust the coordinates until your happy on how it looks.
If you want to add objects (like question_block) you must create an object that will place texture in a vertex (for more example, check the toad houses for a more complex form or the pipe for a more basic form) it can take a while but since 3D is not common in gamemaker, it's kinda hard to do it another way.

EXPORTING TO SWITCH

I joined a Nintendo Switch app that converts the game into a Nintendo Switch executable game. I also made a save system for the Nintendo Switch (it knows if it launches on switch and start the save system) to use the app, simply put you project, add an icon, put prodkeys (you can find them on your browser) put the name and it's done.

IF YOU NEED HELP

If you are stuck somewhere and you don't know how to do this or do that, contact me on discord I will help you: Stasne2
