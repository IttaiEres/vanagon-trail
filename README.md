# The Vanagon Trail — Christmas 2026 Final

A Morley family adventure made in Godot, inspired by *The Morley-gon Trail* (Ittai Eres, 2024). Hannah and the horse with no name get a 1985 Westfalia onto a 60-foot trailer, Matt strips the camper in Oregon, Rich's custom carpentry makes the Christmas miracle possible, and Kim helps bring Lonely Hearts Vintage to life.

## Play in your browser

[The Vanagon Trail on itch.io](https://ittaieres.itch.io/the-vanagon-trail) is the Christmas edition (free and publicly playable). This public repository contains the playable Godot source with the optional finale recording left out.

## Play from source
Open `project.godot` in Godot 4 (tested with 4.8, GL Compatibility), wait for assets to import, and press F5. No add-ons or dependencies.

- Enter/Space: start; Space reveals and advances dialogue.
- Chapter 1: H turns the key; tap J repeatedly to recharge; H starts the engine; hold G/right arrow or click to load the trailer. This is a fictional game mechanic, not automotive repair instructions.
- Chapters 2–3: WASD or arrows to walk Matt/Rich to the yellow target, or click the target to approach it. Once nearby, press its indicated tool key, click the yellow target again, or click the contextual button. Remove each part separately; fit custom carpentry at multiple stations.
- 1/2: choose wood finish and decor. Walk Kim to the bouquet, press B to trim and carry it, then N to place it. For stocking, walk Hannah to the highlighted pile, pick up the clothes/accessory with the shown key, then carry it to the van and use the same key. H opens the shop.
- Clickable buttons also work with touch; M toggles sound.
- Four chapter rewards: user-supplied photos in assets/reward_ch1.jpg through reward_ch4.jpg.
- Play again at the end to try the alternate finishes.

## Edit
- `story.gd`: dialogue, choices, activity descriptions.
- `vanagon_trail.gd`: state machine, sprites, UI, custom vehicle and workshop art.
- `assets/`: original character sprites, backgrounds, recorded sound excerpts, and effects.
- `ASSET-CREDITS.md`: provenance and license for new audio.
- `VanagonTrail.tscn`: Godot entry point.
- `export_presets.cfg`: Windows and Web (no threads); install matching Godot export templates via Editor > Manage Export Templates to re-export.

### Test
After first import, `godot --headless --path . -- --self-test` checks all four chapter rewards, charger and tow loading, workshop proximity gating and timed sound/animation, Kim’s bouquet and four collect-and-place stocking tasks, both visual choices, ending, and restart. This is the public source edition of a Christmas gift; some dialogue and incidents are fictional. Original project: https://github.com/IttaiEres/morleygontrail (CC0 license included; individual third-party asset terms should be checked before any public redistribution, as the original README credits Open Game Art and LPC Sprite Generator).

Draft 5: the original Santa-hat sprite sheets return at the grand opening; a short victory sound plays at each chapter photo. Sound toggle stops effects and pauses the finale music. Replay stops finale music and restores the regular sprites.

## Public source edition

The optional finale Christmas recording is intentionally omitted because redistribution rights have not been independently established. The game builds and plays normally without it. To restore an authorized copy for personal use, place that recording at `assets/finale_christmas.mp3` and reimport in Godot. The family edition includes the original recording supplied by Ittai.

Created by Ittai Eres (executive editor and producer) in collaboration with Moss (AI assistant, game development).
