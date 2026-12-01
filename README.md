# مجاناً وخاص في متجر Brch Project لانسامح ولا نحلل من يغير الحقوق او ينسبه له او يبيعه


# brch-handsup

Warzone kill leaderboard with a podium (North and South zones)

No dependencies: no framework, no ox_lib, no database

## Install

1. Put the `brch-handsup` folder in your resources folder
2. Add `ensure brch-handsup` to your `server.cfg`

Stats are saved automatically in `data.json` inside the resource folder
To reset the leaderboard, stop the resource and delete `data.json`

## Config

Everything is in `config.lua`:

- `Identifier`: how players are saved (`license`, `steam`, `discord`, `fivem`)
- `Podium`: model, coordinates, distances, ped positions
- `Zones`: warzone areas and blip colors
- `Text`, `Notify`, `Animation`: texts and animation

Restart the resource after any change

## Change the podium model

1. Put the new model files (`.ydr`, `.ytd`, `.ytyp`, `.ybn`) in the `stream` folder
2. In `fxmanifest.lua`, change `stream/podium.ytyp` to your `.ytyp` file name
3. Set `Config.Podium.model` to the model name
4. Adjust `Config.Podium.peds` (one offset per rank) to fit the new model

## Optional

`illenium-apdpearance` or `fivem-appearance` shows the winners' real outfits on the podium

All rights reserved to Brch

# مجاناً وخاص في متجر Brch Project لانسامح ولا نحلل من يغير الحقوق او ينسبه له او يبيعه
