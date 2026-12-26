# The Forgotten Civilization | Book I · Alpha 0.4

Import this repository in landscape in Xogot, or open project.godot in Godot 4.7. The project launches directly into the courtyard. PLAY → Story Campaign → Continue Campaign. The original Fogwood entry is preserved at run.tscn and in revision d82dd2c. Its documentation describes that older game only.

Move with A/D or the joystick. Space jumps twice and climbs a grabbed ledge. Shift slides; X dodges; F guards. J / Attack: tap for quick, repeat in recovery to chain up to three contacts, tap airborne for aerial. H or hold Attack for heavy. Hold Dodge to defend. Swipe Attack up to rise or sideways to spin. Down drops a ledge. See [mobile controls](DOCUMENTATION/CONTROLS.md). K rises, L spins. E / Use reads, collects and opens. Q heals. Esc pauses. Find the numbered seal by the checkpoint before attempting the gate. Take the high route to recover a hidden fragment. The archive key is above the second half of the fortress. Replay a chapter from its map node to start from the beginning. Continue uses a saved checkpoint where available.

This is a short playable prototype, not the full production campaign. Six chapters share traversal and seal mechanics with different platform arrangements, optional records and encounters. The decision at the outpost is saved for future narrative use. The masked warrior is a provisional portrait. [3D courtyard and shared character](DOCUMENTATION/IMPERIAL.md) use procedural motion and combat timing derived from the original atlases. Equipment currently supports sword, dagger attacks, provisional spear and axe rigs, armor tint and emblem. Armory supports visible rigid gear attachments. No online services, paid transactions, localization, premium pass or complete armor sets. Audio is a synthesized draft. Real iPhone performance and usability require device testing. See DOCUMENTATION/AUDIT.md.

Isolated Linux checks (from the project root, after `godot --headless --import`):

```sh
for suite in campaign systems touch; do
  XDG_DATA_HOME=$(mktemp -d) TFC_ISOLATED_TEST=1 godot --headless -s TESTS/$suite.gd || exit 1
done
```
