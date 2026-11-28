# Rig style per fuel: Midjourney style guides (2026-11-07)

The rig gets one neutral style plus one style per fuel. The user ran the layout images (the rig as the game draws it: four-tank rack, hose to the pump, gun; `dev/rig_layout.tscn`, modes clean and gear) through Midjourney. They're posting one style guide per fuel. The originals are kept in the repo at `tools/art_v4/ref/style_fuel_<fuel>_mj.png`; git history keeps any guide that gets replaced.

Once every guide is in, it gets built into the game: the parts stay greyscale for the recolour shader, plus fuel-styled tank art and details.

## Rad Syrup (`style_fuel_rad_mj.png`, the second guide, which replaced the first)
- **Tank colours:** the four tanks keep their own colours (olive, teal-blue, brown, khaki), as in the game's layout. The fuel recolour still does its job.
- **Trefoil windows:** a round porthole on each tank's shoulder, ringed dark, glowing green, with a radiation trefoil in it.
- **Sight-glass:** a tall glowing green window down the lower body of each tank (where the game's tank sprite already has its window).
- **Slime:** green syrup oozes from the valves and over the shoulders, dripping past the rack's rail.
- **Valve tops:** a round pressure gauge on the neck of most tanks; some valve heads have yellow caps.
- **Hazard bands:** a yellow-and-black hazard band at each shoulder (read as the tank mod band). One is plain yellow with a warning mark.
- **Rack:** dark pipe rails with a rusty carry handle that arches over the top of the tanks. The filter canister sits at the foot.
- **Hose:** thick, dark, ribbed rubber from the last tank's valve down into the gun's grip.
- **Gun:**
  - a dark navy-gunmetal receiver with a T-handle pump on top;
  - the shroud wrapped in olive-drab canvas with a strap;
  - a finned barrel section;
  - a black bell nozzle;
  - a yellow pilot-light pipe on an under-rod that hooks up at the muzzle.
- **Feel:** grimy, rusty and industrial. Muted metal, yellow hazard accents, and glowing green as the bright colour.

## Fryer Oil (`style_fuel_fryer_mj.png`)
- **Rack as a fryer:** the rack is a rusty commercial deep-fryer stand on four legs, with a pipe handle arching over the top.
  - The lower half of the tanks sits in a wire-mesh fry basket.
  - A mesh basket wall hangs off the side.
- **Oil window:** one big round glass window on the front rail shows bubbling golden oil, like a fryer's oil-level glass. It's the brightest thing in the picture.
- **Tanks:** dull khaki and brown, rusty, with brass valve fittings. Golden oil dribbles from the valves.
- **Filter:** a rusty cylinder bolted to the stand's foot.
- **Hose:** a smooth, finely ribbed hose in dark purple-brown, slimmer than Rad Syrup's.
- **Gun:**
  - a black receiver with a small knob at the back;
  - the shroud a rounded, bulbous rusty-steel body like a fryer pot, with a T-handle pump on top;
  - a ribbed collar;
  - a wide flared trumpet nozzle in grey steel;
  - a long under-rod igniter with a lit pilot flame at its tip.
- **Feel:** greasy diner kitchen kit gone to rust. Rusty steel and brown, with golden oil as the bright colour. There's a soft drop shadow under the gun.

## Rocket Hooch (`style_fuel_hooch_mj.png`)
- **Tanks as moonshine vessels:** the tanks become bootleg containers, one each:
  - two clear glass jugs half full of pale yellow hooch;
  - one amber-brown glass bottle;
  - one wooden barrel with iron hoops and a white "XXX" daubed on it.
- **Stoppers:** each neck is plugged with a cork and lashed with frayed twine.
- **Still coil:** copper-brown ribbed tubing loops and tangles across the tops of the bottles, joining them like a still's worm, before it runs down to the gun.
- **Bands:** brass bands around each bottle's shoulder and foot (read as the tank mod band).
- **Rack:** the usual dark pipe rack. A little glass mason jar of greenish liquid sits at the foot beside the filter canister.
- **Hose:** copper-brown and ribbed, the same as the coil.
- **Gun:**
  - a dark receiver with a burlap sack draped over the shroud;
  - copper coil wound around the pump stem;
  - copper bands on the barrel;
  - a grey trumpet nozzle;
  - a drip-tap rod hanging under the receiver;
  - a pilot-light under-rod with a glowing ember at its hooked tip.
- **Feel:** a backwoods still. Glass, cork, twine, copper and old wood, with pale gold hooch as the bright colour.

## Ion Gel (`style_fuel_ion_mj.png`)
- **Insulator tops:** in place of a valve, each tank wears a stack of high-voltage insulators: white ceramic discs alternating with copper coils, with a terminal post on top. Wire hooks on a bar link the tank tops.
- **Tanks:** all four are dark teal. Silver duct tape is patched over the shoulders, with yellow-and-black hazard stickers half covered.
- **Windows:** a big square window on each tank's upper body, glowing cyan with lightning crackling inside. The lower sight-glass keeps its yellow trim.
- **Rack:** the usual dark pipe rack, with the filter canister at the foot.
- **Hose:** dark and ribbed, bandaged with silver duct tape at both ends.
- **Gun:**
  - a dark receiver with a yellow warning sticker;
  - a teal circuit-board battery pack on the grip;
  - the shroud covered by a black rubber sleeve;
  - a ribbed barrel with silver bands;
  - a grey trumpet nozzle;
  - an under-rod igniter that throws blue electric sparks at its tip.
- **Feel:** jury-rigged electrics held together with duct tape. Dark teal metal, with cyan lightning as the bright colour.

## Thermite Slurry (`style_fuel_thermite_mj.png`)
- **Only two tanks are shown.** The rack is compact and is plumbed straight into the gun's breech by a pipe. When it's built, the four-tank layout stays and this look is applied to it.
- **Tanks:** blackened steel, crusted with lumps of grey-brown slag on the shoulders. Molten orange glows through cracks down the sight-glass and drips off the bottom.
- **Rack:** a blackened pipe frame with a handle arching over the top, slag crusted on the bends. The filter canister stands apart at the foot.
- **Hose:** thick, black and ribbed, with drips of molten metal hanging off it.
- **Gun:**
  - a heavier, riveted rifle body in blackened steel, split by glowing orange seams and crusted with slag;
  - a long black pump bar on top;
  - a clear glass tube chamber over the shroud;
  - a barrel with glowing orange vent slots and a riveted collar;
  - a heavy black bell nozzle that drips molten metal and sheds sparks;
  - an under-rod igniter with an ember at the tip.
- **Feel:** a foundry. Charred black metal and slag, with molten orange as the bright colour, glowing through cracks and dripping.

## Swamp Napalm (`style_fuel_napalm_mj.png`, a smaller image: 768 x 384)
- **Only three tanks are shown.** The four-tank layout stays when it's built.
- **Tanks:** domed tops in dark green, plum and blue-grey. Each tank's middle is a glass section of murky green napalm, with scum and bubbles near the top and brown swamp mud settled at the bottom.
- **Bands:** riveted olive-drab straps around the tanks, one high and one in the middle (read as the tank mod band).
- **Rack:** an olive-drab military pipe rack with a clamped riser pipe at the hose end.
- **Filter:** an olive-drab military canister with a strap, at the foot.
- **Hose:** a smooth, tan rubber hose.
- **Gun:**
  - olive-drab military paint, with a T-handle pump;
  - the shroud wrapped in a dark rubber sleeve;
  - brass coil wrapped around the barrel;
  - an olive trumpet nozzle;
  - a brass under-rod igniter with a hooked tip.
- **Feel:** army surplus left in a swamp. Olive drab and brass, with murky green and mud as the fuel's colours (no glow).

## Rendered Lard (`style_fuel_lard_mj.png`)
- **Only three tanks are shown.** The four-tank layout stays when it's built.
- **Congealed fat:** each tank's dome is coated in pale yellow-cream lard that has run down the sides in thick drips, like candle wax. It's the bright colour.
- **Caps:** cheesecloth tied over each valve top like a jam-jar cover, with amber knobs.
- **Hooks and twine:** black butcher's S-hooks hang off the rack's rail, and twine is wound around the tanks.
- **Rack:** dark green-black, with a rusty copper riser pipe at the hose end. A dark canister filter sits at the foot.
- **Hose:** brown and ribbed.
- **Gun:**
  - black, with copper and brown fittings;
  - a pump with a wooden handle, like a tap;
  - a black tarp draped over the shroud, held on by little hooks;
  - a heavy black ribbed barrel and a black trumpet nozzle;
  - a copper under-pipe with a thin igniter rod.
  - There's a soft drop shadow under it all.
- **Feel:** a butcher's back room or a rendering plant. Black metal, copper, twine and cheesecloth, with dripping cream-yellow fat.
