IVY WEAPON LOADOUTS
===================

Version 3.6


WHAT IT IS
----------

Saves sets of guns, with their parts and colors, and loads them again
whenever you want. It also is the IVY menu itself: the other IVY mods
(Clothes, Gunpoint Orders, Melee Moves, Interiors) show up in it by
themselves when they are installed.

Without the Clothes mod, the menu says "Not available" next to Clothes.
That is normal.

For OFFLINE story mode only.


WHAT YOU NEED FIRST
-------------------

  - GTA VI, build 1.0.2.1, running with LMB (LarpMoreBetter) 0.9.1
  - VISE 1.2.1, already installed

These are the versions it was made for. Other versions may work, but
nobody has tried them.


HOW TO INSTALL
--------------

  1. On GitHub, open this project, click "Releases" on the right and
     download the .zip file of the newest version.
  2. Close the game.
  3. Unzip the file.
  4. Open your game folder. It is the one with larp.exe in it. VISE has
     already made a folder called "scripts" there.
  5. Copy the "scripts" folder from the zip into the game folder.
     Do not delete the old "scripts" folder: VISE needs what is in it.
     If Windows asks, choose to replace the files.
  6. Start the game and load your save.

These files must be there in the end:

  scripts\weapon_loadouts.luau
  scripts\lib\weapon_loadouts_data.luau
  scripts\lib\weapon_loadouts_own.luau
  scripts\lib\weapon_loadouts_screen.luau
  scripts\lib\weapon_loadouts_view.luau

Nothing goes into the "plugins" folder.


HOW TO USE IT
-------------

                          Keyboard           Controller
  Open or close IVY       F6                 RB + D-pad right
  Move                    Arrows or W/S      D-pad
  Choose                  Enter              A
  Back                    Backspace or Esc   B
  Options                 Space              X
  Next tab or category    Q / E              LB / RB
  Turn the view           J / L              Right stick

  IVY > Weapon Loadouts > Save Current Gear keeps what you carry now.
  Pick a saved loadout to swap your weapons for it.
  Careful in missions: if you load a loadout there, a gun the mission
  gave you can get lost.


UPDATE
------

Close the game and copy the new "scripts" folder over the old one.
Your settings stay: they are in scripts\.data in the game folder.


REMOVE
------

Close the game and delete:

  scripts\weapon_loadouts.luau
  scripts\lib\weapon_loadouts_data.luau
  scripts\lib\weapon_loadouts_own.luau
  scripts\lib\weapon_loadouts_screen.luau
  scripts\lib\weapon_loadouts_view.luau

If you also use the Clothes mod, keep these files: Clothes needs them.


YOUR SETTINGS
-------------

Your loadouts are in scripts\.data\weapon_loadouts.json in the game
folder. The folder "my-save" in this project has a copy from the day of
the backup. To put it back: close the game and copy it over that file.


IF SOMETHING DOES NOT WORK
--------------------------

  Nothing happens in the game
    Look for scripts\scripts in your game folder. If it is there, the
    folder was copied one level too deep: move the files up.

  Something else
    Open vise.log in your game folder and search for "weapon_loadouts".
    The reason is usually there.


CREDITS
-------

Weapon, clothing and character lists: ACDevkit and the Kerosene
contributors, MIT licence (https://github.com/ACDevkit/Kerosene). The full
licence is at the top of the data files in scripts\lib.
Character data also from DurtyFree/gta-vi-data-dumps.
VISE, LMB and GTA VI belong to their own makers and are not included.
