# TRAFFIC GOD

[Download the Android APK](https://github.com/Puneetkewlani/traffic-god/releases/latest/download/TrafficGod.apk) · [All releases](https://github.com/Puneetkewlani/traffic-god/releases)

<img src="docs/home.png" alt="Main menu" width="30%"> <img src="docs/level1.png" alt="First intersection" width="30%"> <img src="docs/level50.png" alt="Level 50 network" width="30%">

The APK is signed for personal installation on ARM64 Android devices. Download it from Releases on your phone and open it in Files. Repository access is required while the project is private.

An offline, portrait traffic game for Godot 4.4.1, written in GDScript using the Compatibility renderer. All meshes, UI decoration, music and sound effects are generated locally. The project uses the engine's bundled font.

## Run

On the original Windows workspace, double-click **Play Traffic God.cmd**. It runs the portable Godot executable in the ignored .tools directory. The source archive omits the engine. To run on another computer, import **project.godot** in Godot 4.4.1 Standard and press F5. Alternatively put Godot on PATH as godot and run `godot --path .` from the project root.

## Play

Choose **Play** for a guided first shift. Later, Play opens the five modes. Replay the tutorial under Settings. Click or tap either of the two matching signal heads to switch that entire street at that junction. Green arrows show the street direction. Tap green to start a 1.35 second yellow phase. Wait for red before opening the other street. Let cars already inside clear. Two greens allow conflicting traffic.

Watch for flashing priority signs, frustrated drivers (!), blocked lanes (×), faults (!) and pedestrian stops (P). A breakdown is marked × above a vehicle. Avoid letting a queue fill the short link between crossings. Clear the downstream junction first. The roundabout routes opposing flows around the island and yields to cars already on the conflicting path.

- Career requires the displayed crossing target. A clearance at each connected junction counts. A win gives one star, keeping three lives adds one, and keeping three lives with peak congestion below 45% adds another.
- Endless increases traffic over time. Rush Hour lasts 120 seconds unless you lose early. Disaster draws frequent events. Zen lets you play indefinitely. Use Pause → End shift to bank a run. Restart and Main menu abandon the current run.
- A collision costs one life. Zero lives or 100% congestion ends a competitive shift. A clean cycle means both streets clear traffic at a junction without a collision or excessive waiting.
- Score 10 per normal vehicle, 20 for buses or trucks, 100 for priority traffic, 15 extra for a near miss and 50 extra for a clean cycle. Four successive crossings advance the multiplier one step up to ×5. Six seconds without a crossing or a crash breaks the streak.
- Each power has two uses per shift and a 25 second cooldown after its effect. Freeze stops traffic for 5 seconds, Slow halves simulation speed for 10, Smart manages lights for 15, Tow removes one breakdown, Priority clears obstructions and routes emergency traffic for 12, and Calm resets driver stress and removes up to 35 congestion points. The Rush Hour clock continues while powers run.
- Pause with the upper-right button or Escape. Losing focus pauses the shift. Resume manually. Settings controls audio, vibration and 30 FPS battery saver. Sustained slow frames also trigger a reduced rendering load.
- Finish shifts to earn XP, coins, badges and local top-five scores per mode. Daily login awards 25 coins. Complete the rotating daily clearance target to claim 60. Paint, road and signal cosmetics cost 75 coins each. No network account or purchases are used.
- Progress, settings and cosmetics save to `user://traffic.json` with a previous-version backup. On Windows see %APPDATA%/Godot/app_userdata/TRAFFIC GOD. An unfinished simulation is held in memory during pause and does not survive process termination.

## Project layout

**Main.tscn** boots **GameManager.gd**. The manager owns state transitions, the fixed simulation step, rewards, application lifecycle and audio/UI updates. Scripts in **systems/** group responsibilities as follows.

| System | Responsibility |
|---|---|
| LevelManager | Expands levels.json and configures mode overrides |
| LaneManager, IntersectionManager | Baked 3D waypoint paths, crossing boundaries, reservations and automatic phases |
| TrafficManager, SpawnManager | Simulation order, queue space checks, demand and a reusable pool capped at 110 vehicles |
| VehicleController, TrafficSignalController | Twelve sets of driving parameters, braking, following gaps and light transitions |
| CollisionManager, CongestionManager, ScoreManager | Per-intersection conflict checks, waiting pressure, lives, combo and bonuses |
| EventManager, PowerUpManager | Unlock thresholds, events, durations, charges and cooldowns |
| City, Geometry, VehicleArt | Orthographic camera, batched city geometry, shared materials, cached car meshes and walkers |
| UIManager, AudioManager | Screens, touch hit testing, 18 pooled feedback effects, synthesized audio and haptics |
| SaveManager, AchievementManager | Local JSON, backup recovery, badges and ranks |

The six city themes use procedural palettes and architecture. The first 10 levels use suburban blocks. Levels 11–20 use commercial streets, 21–30 increase Indian metropolitan vehicle types and rooftop detail, 31–40 connect two crossings, and 41–50 introduce roundabouts and three-junction layouts. Vehicles travel straight through each chosen route. They follow curved waypoints at roundabouts. There is no free route planning. Emergency priority operates by controlling lights and clearing obstructions.

## Add levels

Append a row to the array in **levels.json**, keeping existing level order stable for saved progress. For example, this row adds three levels.

```json
{"count":3,"city":5,"nodes":3,"ring":true,"goal":134,"spacing":5.4}
```

City IDs 0 through 5 select Chandigarh, Mumbai, Tokyo, New York, Dubai and London. Use 1–3 nodes. A true ring converts the middle indexed node. Each successive level in a row adds two required clearances and subtracts 0.06 seconds from the base spawn interval per lane. The environment changes every three stages. A single-level row gives precise control. Adjust EventManager.START to change introductions. For entirely new road arrangements, update the path builder in LaneManager together with road rendering and camera framing in City. The selector paginates automatically. The level 50 achievement remains a fixed milestone.

## Android APK

1. Install Godot 4.4.1 Standard and matching export templates via Editor → Manage Export Templates. Install OpenJDK 17 and the Android SDK. Follow the [Godot 4.4 Android setup guide](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html) for SDK platform 34, Build Tools 34.0.0, platform tools, command-line tools and the specified CMake and NDK packages.
2. In Editor Settings → Export → Android, set Java SDK Path and Android SDK Path. Create a build folder if missing. Open Project → Export and select the included **Android** preset.
3. The preset targets ARM64, portrait and immersive display, includes levels.json, requests vibration and leaves Internet permission off. Enable ARMv7 separately for older 32-bit hardware. Choose Export Project with debug enabled to build **build/TrafficGod.apk**. After editor setup the equivalent command is `godot --headless --path . --export-debug Android build/TrafficGod.apk`.
4. On a USB debugging device, use `adb install -r build/TrafficGod.apk`. Test touch, notches, audio, suspend/resume, cold-start saves, battery use and long sessions in airplane mode. Measure frame times and download size with the target devices and ABI. The 50 MB goal and sustained 60/30 FPS are unverified on Android.
5. Before distribution choose a unique package ID, configure a private release signing key outside source control, review current Play target SDK and signing requirements, and export a signed release AAB using compatible templates and Gradle settings. Verify store assets, licenses and device compatibility before submission.

The optional **build/TrafficGod.pck** contains game resources and requires a compatible engine, for example `godot --main-pack build/TrafficGod.pck`. Its size excludes the Android runtime. The APK needs the Android toolchain.

## Tests

Run these from the project root. The tests use separate save names. The graphics test writes PNGs to .tools when a display is available, so create that directory first.

```sh
godot --headless -s tests/rules.gd
godot --headless -s tests/session.gd
godot --headless -s tests/core.gd
godot --headless -s tests/career.gd
godot -s tests/screens.gd
```

- **rules** checks red stops, yellow lock, restarting flow, collision penalties, Zen immunity, scoring, events, powers and save backup recovery.
- **session** injects screen touches, checks pause/resume, power use, timed and failure transitions, settings, purchases, claiming a daily, progression, persistence and repeated restart node counts.
- **core** exercises 240 simulated seconds per layout at 30 simulation steps per second with automatic lights, checks spacing along lanes and reports queue waits, timings and pool sizes. The game normally uses a 60 Hz simulation. The check covers lane distance, not pixel-perfect mesh contacts.
- **career** runs a seeded simulation with automatic lights throughout, using Tow and Calm when applicable. This is a traffic feasibility test. Players have limited Smart charges. Results vary with seed and engine version.
- **screens** cycles menus, clicks the tutorial with mouse events, renders representative stages and checks teardown. Headless runs skip audio playback.

The automated tests do not establish a leak-free process, guarantee that all event combinations are survivable, or measure phone GPU performance. Use the Godot profiler and device tests before release.
