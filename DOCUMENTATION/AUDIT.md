Baseline d82dd2c: run.tscn -> arena.gd extends run.gd; touch.gd depends on arena state. routes.gd decodes 10 Fogwood courses. make.gd builds a 40px tile atlas. Bolt, wake, kneel, slide, forest and mechanical obstacle art belong to the previous protagonist and are retained in place for legacy playback, not substituted for the soldier. Reuse landscape viewport, 120Hz traversal principles, touch capture, slam/warp effects. Separate entry point and saves avoid breaking legacy lab. No imperial environments, matching locomotion, masked master, combat system, six chapters or economy in baseline.

Plan: courtyard and controls -> local profile and menus -> mode selection -> actor/combat -> chapter data and world -> smoke and progression tests.

## Animation mapping
Original uploads 1024x576 RGBA. Row major, four rows of 144px. Atlas copies padded to 256x144 with bottom alignment. Source numbering below uses unique filename prefixes. Clip cadence set by timed strike length, not frame count. Labels inferred from pose, not filenames.

* 6ab3 → PR_HERO_ATK_01_QUICK_SLASH, 4 columns (256.00px nominal), 16 frames.

* 84ef → PR_HERO_ATK_02_HEAVY_DOWNWARD_SLASH, 6 columns (170.67px nominal), 24 frames.

* 9a1d → PR_HERO_ATK_03_RISING_SLASH, 5 columns (204.80px nominal), 20 frames.

* d67a → PR_HERO_ATK_04_SPINNING_ATTACK, 6 columns (170.67px nominal), 24 frames.

* 067f → PR_HERO_ATK_05_THREE_HIT_COMBO, 5 columns (204.80px nominal), 20 frames.

* b05f → PR_HERO_ATK_06_AERIAL_ATTACK, 6 columns (170.67px nominal), 24 frames.

* 787d → PR_HERO_ATK_07_DAGGER_CROSS, 5 columns (204.80px nominal), 20 frames.

* 1cf7 → PR_HERO_ATK_08_SWORD_THRUST, 4 columns (256.00px nominal), 16 frames.

2e66: source turnaround, cropped avatar and application icon. c064: composition reference only, not shipped. Additional artwork: court, environments 0–5 in narrative order and 6–7 for locked modes, six enemy cutouts, map, provisional masked master portrait. Originals remain separate from runtime copies. Ready stance derived from first frames. Spin, combo and aerial switch to dagger poses. No complete user-supplied locomotion, spear, axe, shield, separate armor layers or enemy animation cycles were found. Lobby motion and enemy poses are procedural.
