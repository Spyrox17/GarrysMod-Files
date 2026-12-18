# Zerahypt vehicle standards (apply to every new vehicle)

1. Targeting: middle click picks on the client from the real camera (line trace, then a MarkAssist box), sends the entity index to the server. The server owns the lock, tracks the prop, and releases it when the same prop is marked again. V toggles the guns following, C cycles players. The marker is drawn client side from the entity every frame.
2. Lead: every weapon aims ahead of a locked moving prop using its own shot speed, per weapon hinge or launcher. Where the code does not already allow for shot drop, add it. Settings: MarkAssist, LeadTarget.
3. Update rate: SendRate (default 30) sets how often the server sends vehicle state and the pilot sends aim. Use `nextSend = math.max(nextSend + 1 / SendRate, t)`.
4. Weapon limits: every weapon has an arc (yaw either side of the front, pitch up and down) and only fires when the aim is inside it and the weapon has reached the aim. Missiles are limited too.
5. Reference implementation: Zerahypt/daziscruiser2 body. `targeting_port.py` here patches the older vehicles.

## Debug (every project, same as the Bothunter)

All debug goes to the owner's console only, never to chat. Use the Bothunter's system, not a one-off. The AgrianHelirotor (`Zerahypt/agrianhelirotor/code`, search `dbgWant`, `dbgDraw`, `hr_dbg`) is a clean copy to start from.

- Settings: `Debug = true`, `DebugType = "all"` (or a list like `"nav aim"`), `AIDebugDraw = "screen"` ("hologram" as the fallback), `AIDebugThroughWalls = true`. Debug starts on.
- Topics: `nav` (where it is flying to, blocked routes, stuck and giving up), `aim` (target, distance, what it aims at, turret error, **line of sight** clear or blocked, firing yes or no), `state` (mode changes, commands, why it finished), `range` (roam range), plus one topic for whatever the vehicle is about (`rotor` for the helirotor, `trail` for trail followers).
- Console lines look like `Vehicle debug [topic]: message`, rate limited with a key and a gap in seconds so they do not flood. Text goes server to owner by net and is printed with `printConsole` on the client.
- Drawing, from the owner's client: a blue sphere and line at the nav point, a red sphere and line at the aim point (dark red line when there is no line of sight). Drawn with `render.draw3DSphere` and `draw3DBox` in `postdrawopaquerenderables`, falling back to holograms if the screen draw fails.
- Chat command `!Debug [topic]`: a topic word turns that debug ON (it never toggles, so the first use does not switch it off), `<topic> off` turns one off, `all` turns everything on, `off` turns everything off. Nothing about debug is ever posted to chat.

## Navigation round walls (every AI vehicle)

Port the Bothunter's route planning, not a straight line. Check the straight run to the point (hull-width traces); if blocked, run an A* over a flat grid a few cells per tick (stay under about 45% of the CPU limit), follow the route points, skip ahead when a later point is in clear view, and fall back to the closest reachable point when there is no route. If it gets no closer for `AIGiveUpTime` seconds it replans, drops a roam waypoint, and after three tries gives up on the target. Flying vehicles do all of this at their flight height and never climb over what is in the way (see AgrianHelirotor `aiFly`, `pfStep`, `runFree`). Settings: `AIPathfind`, `AIHullHalf`, `AIGiveUpTime`.
