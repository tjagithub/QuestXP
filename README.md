# Quest XP

A World of Warcraft: Forever addon that shows what your quests are worth in XP.

- **Quest log titles:** each quest shows its XP as a share of your current level, for example `Kill Ten Boars 12%`.
- **Quest log level:** the quest count box shows the level you would reach by turning in every quest, for example `Lv 24.3`. Hover it for the XP from quests ready to turn in and from all quests.
- **XP bar:** gold overlays past your current XP. Bright gold is quests ready to turn in; faint gold is all quests. The bar tooltip lists the same numbers.
- **`/qxp`** prints the summary in chat.

## Install

Clone this repository into `World of Warcraft/_forever_/Interface/AddOns/QuestXP`, or download it as a ZIP and rename the extracted `QuestXP-main` folder to `QuestXP`. Then restart the game.

## Notes

- The game only reports the XP needed for your current level. Quest XP records it for each character you log in with, account-wide. When a later level is unknown it assumes the current requirement and marks the result with `~`.
- Quest XP is read at your current level, so quests that go grey after you level give less than projected.
- Hidden quests and bonus objectives are not counted.

## Source

This addon is written in TypeScript and compiled to Lua. The source is in [tjagithub/forever-addons](https://github.com/tjagithub/forever-addons/tree/main/addons/quest-xp).
