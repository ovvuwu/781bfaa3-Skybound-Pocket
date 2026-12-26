# The Forgotten Civilization | Book I · playable alpha

Import this repository in landscape in Xogot, or open project.godot in Godot 4.7. The project launches directly into the courtyard. PLAY → Story Campaign → Continue Campaign. The original Fogwood entry is preserved at run.tscn and in revision d82dd2c. Its documentation describes that older game only.

Move with A/D or the left pads. Space jumps twice and climbs a grabbed ledge. Shift slides; F guards. J / Cut: tap for quick, repeat during recovery for a combo, hold for heavy, tap airborne for aerial. K rises, L spins. E / Use reads, collects and opens. Q heals. Esc pauses. Find the numbered seal by the checkpoint before attempting the gate. Take the high route to recover a hidden fragment. The archive key is above the second half of the fortress. Replay a chapter from its map node to start from the beginning. Continue uses a saved checkpoint where available.

This is a short playable prototype, not the full production campaign. Six chapters share traversal and seal mechanics with different platform arrangements, optional records and encounters. The decision at the outpost is saved for future narrative use. The masked warrior is a provisional portrait. Movement uses procedural animation, combat uses the supplied atlases. Equipment currently supports sword, dagger attacks, armor tint and emblem. Armor is not a separate layered model. No online services, paid transactions, localization, premium pass, spear/axe or complete armor sets. Audio is a synthesized draft. Real iPhone performance and usability require device testing. See DOCUMENTATION/AUDIT.md.

Isolated Linux checks (from the project root, after `godot --headless --import`):

```sh
for suite in campaign systems; do
  XDG_DATA_HOME=$(mktemp -d) TFC_ISOLATED_TEST=1 godot --headless -s TESTS/$suite.gd || exit 1
done
```
