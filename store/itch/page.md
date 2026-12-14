# itch.io page — Sea Battle 3D

URL: https://extender777.itch.io/sea-battle-3d
Kind: HTML (web build plays in the browser) + downloads: Windows exe, Android apk.
Embed: 1280×720, click to launch, fullscreen button, mobile friendly, landscape.
Pricing: free, no payments. Status: Released. Genre: Strategy.
Tags (10): battleship, naval, board-game, turn-based-strategy, 3d, multiplayer, pvp, singleplayer, godot, casual
AI disclosure: graphics (concept art, cover, title screen), text, code; sound is synthesised by script, music is CC0.
Cover: store/itch/cover_630x500.png (python scripts/tools/itch_cover.py).
Screenshots: store/itch/shots/*.png. Trailer: store/itch/trailer_en.mp4 (itch only embeds YouTube/Vimeo links).

Builds (butler, login in ~/.config/itch/butler_creds, butler in ~/.local/butler):
    butler push --userversion 2.0.2 build/web extender777/sea-battle-3d:html5
    butler push --userversion 2.0.2 build/windows/SeaBattle.exe extender777/sea-battle-3d:windows
    butler push --userversion 2.0.2 build/android/SeaBattle.apk extender777/sea-battle-3d:android

## Short description (tagline)
Classic Battleship in 3D: broadsides, fires, sinking ships, AI admirals and online duels.

## Description
**Battleship the way it should feel.** Two fleets anchor among tropical islands, and each side's waters are marked by a glowing holographic 10×10 grid.

Pick a cell and your battleship swings its turrets round and fires. The shell arcs across the sky with a smoke trail: a miss throws up a column of water and leaves a marker buoy, a hit sets the hidden ship ablaze, and a sunk enemy surfaces burning and goes under. When the enemy fires, the camera swings to your fleet so you can watch the shells fall around your ships.

**Features**
- Classic rules: 1 battleship, 2 cruisers, 3 destroyers, 4 torpedo boats; ships may not touch; a hit gives another shot; cells around a sunk ship are marked automatically
- Arcade mode: one Radar (3×3 contact count), one Torpedo that runs along a row, and one cross-shaped Airstrike per side
- Three AI admirals: Cadet, Captain and a Grand Admiral who plays the odds with a probability heat map
- Online duels: quick match, or a 4-letter private room code to play with a friend
- Day, sunset and night: searchlights, lit windows, a lighthouse beam and buoy lamps
- English and Russian, no ads, no accounts

**Controls:** click a cell to fire (tap on phones). Right-drag or two fingers to look around, wheel or pinch to zoom.

Play in the browser right here, or download the Windows or Android version below.

Made with Godot 4. Models, textures, sounds and music are built by scripts (Blender, Python); concept art was made with AI.

---
**Морской бой 3D.** Классический морской бой с залпами, пожарами и тонущими кораблями: три компьютерных адмирала, режим «Аркада» с радаром, торпедой и авиаударом, онлайн-дуэли по коду комнаты, день, закат и ночь. Игра на русском и английском.
