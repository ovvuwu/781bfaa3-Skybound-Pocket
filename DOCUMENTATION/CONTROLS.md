# Mobile controls · alpha 0.2

Settings → Customize controls. Drag controls, tap a pad and use Size + or Size -, tap any parameter to cycle through values. Moving or resizing creates the Custom layout. Default and Combat replace the current arrangement; Reset also restores options. Fixed and floating use a logical 1280×720 viewport. A floating drag starts in the lower movement zone. The handle is visually clamped inside the safe area. Sensitivity, dead zone, running threshold, hit tolerance (logical pixels), opacity, slide button, vibration and combo buffer (seconds) persist per profile. Device support governs vibration.

Each finger retains its original action through drag until release or cancellation. The manager clears input on screen change, pause and lost focus. Combat time and the cursor through the atlas share the 120 Hz clock. Animation completion is handled by elapsed time, with a second world-time deadline. No animation event is required to exit. A single early follow-up can be buffered near recovery, capped at 68% of clip length. Tapping again up to 220 ms after stage 1 or 2 also chains. Holding does not repeat.

| State | Move | Jump | Attack | Heavy | Dodge / slide | Guard |
|---|---|---|---|---|---|---|
| Free | Walk/run | Yes | Start | Yes | Yes | Hold |
| Guard | Slow strafe | Yes | Drop stance | Release first | Yes | Held |
| Air | Steer | One remaining jump | Air contact | No | No | No |
| Ledge | Down drops | Climb | No | No | No | No |
| Light attack | Reduced | After contact at 72% | Buffer | No | Late cancel | Late cancel |
| Heavy | Limited | No | No | No | No | No |
| Dodge or slide | Committed | No | After motion | After motion | Cooldown | After motion |
| Hit / death | Forced | No | No | No | No | No |

Priority: forced reactions, contextual Use, new guard, dodge/slide, jump, heavy then light. Jump plus light can launch together. Dodge is about 160 logical pixels on open ground, 260 ms motion, 135 ms protection and 180 ms additional evasion cooldown. Run then hold down for 90 ms to slide. Hold shield to block frontal light strikes. Attacks of 25 damage or more break guard. Use appears near objects only. Aerial contact resolves at landing if the ground arrives before the authored contact frame.

Sword chain: quick → thrust → rising. Daggers use the supplied continuous 20-frame sheet once, split at zero-based frames 0–7, 8–12, 13–19. The supplied aerial/spin body poses have daggers; sword overlays on those poses are provisional, not newly authored sword sheets. Spear and axe are available on page two of Shop and Armory. Temporary procedural thrust/cleave rigs use the provided side turnaround, not sword attacks. They still need authored body animation. No physical phone test is implied by desktop simulation.
