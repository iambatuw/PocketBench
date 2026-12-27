# Pocket Bench · Mill Street

A phone repair game for Roblox by **iambatuw**. Post a listing from your home computer, take a broken phone from a neighbor and earn enough to open a storefront.

![Mina arrives with her cracked Aster 5](docs/street.jpg)

## Play in Studio

Download [MillStreet.rbxlx](MillStreet.rbxlx), open it in Roblox Studio and press **Play**. The workshop is built locally when the game starts. The standalone file opens on the spawn platform in Edit mode.

1. Choose **Open computer → Post listing**. When Mina arrives, take her phone.
2. Hold the mouse button or your finger on an orange edge. Move along the glass as each strip turns mint. The display stays attached until all 14 strips release.
3. Lift the screen, remove the screws, disconnect power and replace the failed part. Follow the work ticket to reassemble, seal and test the phone.
4. Open the inbox and send the pickup message. Collect **$95 and 50 XP** when Mina returns.

![Five strips released. Nine are still attached.](docs/heatgun.jpg)

The glass lifts off its hinge to expose the electronics. The ticket marks the next fastener or component.

![The Aster 5 with its display removed](docs/inside.jpg)

## On the bench

| Fault | Part | Base payout |
| --- | --- | ---: |
| Cracked glass | Display | $95 |
| Rapid discharge | Battery | $110 |
| Intermittent charging | USB port | $135 |
| Streaks in selfies | Front camera | $125 |
| Bent frame | Housing | $155 |
| Silent ringer | Speaker | $145 |
| Stuck button | Power flex | $160 |

The port and power flex require three solder joints each. A housing swap includes transferring the camera, board and battery. These are simplified game interactions, not device repair instructions.

## Grow the workshop

Four unassisted pickups earn $465 and unlock level 3. Save $350 for the storefront or spend early on a faster heat gun and a driver that turns screws in pairs. Display shelves sell cases at pickup. Task lights increase XP. An assistant handles screws and messages. The buddy egg always hatches Mochi, a cat who earns $10 per pickup.

## Art source

[MillStreet.blend](art/MillStreet.blend) contains the room, phone, tools and character collections. Select the **Mill Street | Service lab** scene. Turn on the hidden collections individually to inspect the figures and alternate props. The source includes a separate camera [render](art/render/room0001.png). Screenshots above were taken in Roblox Studio.

The 19 compressed geometry modules in [src/Assets](src/Assets) travel with the place. [Mill](src/Mill.luau) reads the Blender positions, triangle indices and colors and builds fixed-size meshes. Roblox uses its own lighting and materials. [Art pipeline](art/README.md) describes how to regenerate the meshes.

## Development

Build with Rojo 7.8.1 from the repository root.

```sh
rojo build default.project.json -o MillStreet.rbxlx
```

| File | Responsibility |
| --- | --- |
| [Orders](src/Orders.luau) | Repair sequence, prices, eligibility and payouts |
| [Service](src/Service.server.luau) | Per-player state, order validation and persistence |
| [Workshop](src/Workshop.luau) | Room, tools, customer motion and shop furnishings |
| [Pocket](src/Pocket.client.luau) | Camera, work tickets, mouse and touch controls |

Paste [the checks](tools/check.luau) into the Studio command bar in Edit mode to exercise all seven orders with three equipment setups. Expected result is `21 orders passed`.

### Before publishing

Mill Street is a separate local place. The project uses EditableMesh. Published experiences need **Allow Mesh / Image APIs** enabled in the experience security settings. Test the mesh budget on the intended devices before release.

### Prototype limits

- English interface, fixed camera, landscape touch and mouse controls. Each player runs a separate workshop.
- Studio uses session data. Published servers use DataStoreService for cash, XP, completed orders and upgrades. An unfinished ticket resets on rejoin. Live persistence still needs a published test.
- The server checks step order and awards. Heat duration is measured locally. The seven jobs repeat in order. Visitors share a character model with color variations.
- [PocketBench.rbxlx](PocketBench.rbxlx) is the previous blockout, preserved for comparison.
