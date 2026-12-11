# Zerahypt vehicle standards (apply to every new vehicle)

1. Targeting: middle click picks on the client from the real camera (line trace, then a MarkAssist box), sends the entity index to the server. The server owns the lock, tracks the prop, and releases it when the same prop is marked again. V toggles the guns following, C cycles players. The marker is drawn client side from the entity every frame.
2. Lead: every weapon aims ahead of a locked moving prop using its own shot speed, per weapon hinge or launcher. Where the code does not already allow for shot drop, add it. Settings: MarkAssist, LeadTarget.
3. Update rate: SendRate (default 30) sets how often the server sends vehicle state and the pilot sends aim. Use `nextSend = math.max(nextSend + 1 / SendRate, t)`.
4. Weapon limits: every weapon has an arc (yaw either side of the front, pitch up and down) and only fires when the aim is inside it and the weapon has reached the aim. Missiles are limited too.
5. Reference implementation: Zerahypt/daziscruiser2 body. `targeting_port.py` here patches the older vehicles.
