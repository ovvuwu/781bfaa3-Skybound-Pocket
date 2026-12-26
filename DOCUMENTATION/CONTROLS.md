# Book I · Alpha 0.4 | Minimal controls

Default: stick, attack, jump, dodge. Stick intensity selects walk/run. Pull down during a run to slide or while hanging to drop. Jump climbs or double jumps. Tap Attack, tap during recovery to extend the combo; press airborne for immediate aerial. On the ground hold Attack for 280 ms for heavy, swipe up for rising or sideways for spin. Dodge on tap release; hold 180 ms for guard. Turn Guard pad on in Controls for immediate dodge on press and a separate shield. A hand appears near an interaction, healing only with a potion and missing HP. Compact health and pause are permanent; pause recalls the objective. No stamina system.

Migration keeps tuning and stores old coordinates under controls.legacy, moving to the new default grid once. Editor includes optional controls for positioning. Previous release 0c5ce3a.

Environment: modular arches, towers, supports, gate and timed spikes are meshes. MultiMesh batches static blocks. Two local light pools at most, one in Low. Original enemy art is mapped over closed relief geometry derived from its alpha mask, posed as a single rigid body per foe. This is not a full skeletal enemy rig. Atmospheric depth uses standard environment fog. Device frame times, notches and physical thumb reach still require a phone test.
