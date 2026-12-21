# Solo Sandbox

In Singleplayer, load **Games → Saved Games → SH Expansion - Solo Sandbox**. Take any normal seat and click **Solo Sandbox**. Oracle appears first. Click **Play**, swap the policies and click **Play** again to see the new order.

Pick another card on the left. You make the guest's choices too. **Reset** starts that example over. **Exit** clears the practice pieces and returns to the sandbox menu. For a normal game, load **Secret Hitler Expansion** from Saved Games.

The sandbox embeds the current card faces, Oracle logic and private preview. The other eight cards have staged examples with sample hands, votes and outcomes. Use Hotseat Practice to exercise the full game with multiple seats.

## Rebuild

Run `python tools/sandbox/build.py` from the project root. Copy `build/solo/TS_Save_1055700.json` into the TTS Saves folder using an unused slot. This separate file has no linked Project Folder, scoreboard or game setup scripts. Installing it is optional. Changes to the ordinary table never load this code.
