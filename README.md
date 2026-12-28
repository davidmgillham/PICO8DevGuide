# Make a game for your Anbernic RG CubeXX

Your robot has a tiny problem. Its wheels are stuck on full speed and somebody dropped a bunch of live wires on the track. You get one button. How far can you get?

You'll build **Bolt Hop** from an empty screen on Windows, then play it on your CubeXX. If you've used Scratch, you already know the tricks that make this work. You can even ask Claude to help you try out a ridiculous jump and see if it makes the game more fun.

[Build Bolt Hop](#build-bolt-hop) · [Work with Claude](#work-with-claude) · [Play on the CubeXX](#play-on-the-cubexx) · [Draw and make sounds](#draw-and-make-sounds) · [Try Gap Garden](#try-gap-garden) · [Back up your games](#back-up-your-games) · [Fix a snag](#fix-a-snag)

## Build Bolt Hop

### Get a blank cartridge

1. Ask your family for the PICO-8 purchase link from itch.io. Download the Windows installer, run it and open PICO-8 from Start. If the link has gone missing, try [itch.io purchase recovery](https://itch.io/docs/buying/already-bought).
2. At the blinking cursor, type `folder` and press Enter. Explorer opens the place where PICO-8 keeps your games. Make a folder there called **mygames**.
3. Back in a fresh PICO-8 session, type these commands, pressing Enter after each one.

```text
cd mygames
save bolt_hop
```

You've just made `bolt_hop.p8`. That's a **cart**, short for cartridge. One file holds the code, pictures and sounds for a whole game. You can open a text cart in a text editor and read it.

Press **Esc** to switch to the editors. Pick the code tab. Type the code below into the empty editor. You can also copy the whole block and paste it with **Ctrl+V**. The lines starting with `--` are notes for humans.

```lua
-- bolt hop
function _init()
 y=96
 vy=0
 spark=128
 score=0
 crashed=false
end

function _update()
 if crashed then
  if btnp(4) then _init() end
  return
 end

 -- jump from the floor
 if btnp(4) and y==96 then
  vy=-4.5
 end
 vy=vy+0.5
 y=min(96,y+vy)
 if y==96 then vy=0 end

 -- slide the spark past the robot
 spark=spark-2
 if spark+7<20 then
  score=score+1
  spark=128
 end

 -- did the two boxes touch?
 if spark<=27 and spark+7>=20 and y>88 then
  crashed=true
 end
end

function _draw()
 cls(1)
 rectfill(0,104,127,127,5)
 line(0,104,127,104,6)

 -- robot
 rectfill(20,y,27,y+7,12)
 rectfill(24,y+2,26,y+3,7)
 pset(25,y+2,0)

 -- electric spark
 rectfill(spark,96,spark+7,103,8)
 line(spark+5,96,spark+2,100,10)
 line(spark+2,100,spark+5,100,10)
 line(spark+5,100,spark+2,103,10)

 print("cleared "..score,4,4,7)
 if crashed then
  print("zzap! z to retry",32,50,10)
 end
end
```

Press **Ctrl+S** to save, then **Ctrl+R** to run. Let the first spark hit you. Now tap **Z** to restart. Tap Z again when the spark is about a robot's width away. Can you get to five?

### Take the robot apart

| In Scratch | In Bolt Hop |
| --- | --- |
| When green flag clicked | `_init()` sets up a fresh run. We also call it when you retry. |
| Forever | PICO-8 calls `_update()` 30 times a second. Each time, the spark moves two pixels left. |
| If key pressed | `btnp(4)` checks for a press of the first action button, Z on Windows. |
| Change a variable by 1 | `score=score+1` counts a spark once its right edge passes the robot. |
| Show a sprite | `_draw()` paints a fresh picture. `cls(1)` wipes the screen dark blue first. |

The screen is 128 pixels wide and 128 pixels tall. The top left is **(0, 0)**. Here's a sneaky difference from Scratch. Bigger `y` means **lower** on the screen. That's why the robot jumps with a negative speed.

Try tracing the first two moments of a jump. The button sets `vy` to −4.5. Gravity adds 0.5, so the robot moves up 4 pixels, from 96 to 92. Next time it moves up 3.5 pixels. Eventually gravity turns it around. The `min` line stops it sinking through the floor.

**Your first hack.** Press Esc to stop, then Esc again to edit. Change `vy=-4.5` to `vy=-6`. Save and run. Try jumping at the same spot. Can you jump earlier now? Try `-3` too. Pick your favourite and save it.

## Work with Claude

You get to be the game designer. Try describing a change out loud before anybody types. “I want the sparks to come in pairs, with just enough room for a tiny landing between them.” That's already a pretty good brief.

Claude is for people aged 18 and up. Ask an adult to operate it with you. You can dictate the requests below, choose the changes and do the playtesting. [Anthropic’s age rules](https://www.anthropic.com/transparency/voluntary-commitments)

### Give Claude a workbench

1. Save your game. At the PICO-8 prompt, type `folder` to find **mygames** again. Copy `bolt_hop.p8` somewhere safe before your first experiment.
2. In the [Claude desktop app](https://code.claude.com/docs/en/desktop-quickstart), the adult signs in with a plan that includes Claude Code, opens **Code**, chooses **Local** and selects the **mygames** folder. Local means Claude can work with files on this PC. The conversation needs internet access.
3. Start with a question. Ask the adult to show you the answer alongside the actual code.

> Read bolt_hop.p8. I'm learning Lua after Scratch. Show me the three checks that decide if I hit a spark. Walk me through a jump where the robot just clears it. Leave the file alone for now.

### Try a change together

Pick a number. How many sparks should you clear before the track speeds up?

> Edit only bolt_hop.p8. After three sparks, make the track move three pixels per update instead of two. Keep the jump the same. Show me the changed lines and explain how to check that a retry brings the speed back down.

Look at the change together. Once the adult accepts it and Claude saves the file, return to the PICO-8 prompt in **mygames** and type:

```text
load bolt_hop
run
```

**Always reload after Claude edits a cart.** PICO-8 still has the old version in memory. Saving that version first can wipe out the new work.

Play until the score reaches three. Does the very next spark feel faster? Crash on purpose and try again. If you can barely tell the difference, ask for four pixels and test again.

### When the robot does something weird

Tell Claude what you did, what you expected and what actually happened. If PICO-8 shows an error, include the exact message and line number. Here's a request you can adapt.

> I cleared three sparks, crashed and pressed Z. I expected the first spark to slow down, but it stayed fast. Trace what happens on retry. Show me the smallest fix and wait for my go-ahead before editing.

If you're using Claude in a browser, the adult can paste the relevant functions into the chat and ask for a replacement function. In the PICO-8 editor, select the old function from `function` through its closing `end` and paste over it. Save and run.

## Play on the CubeXX

Your **128 GB development card** already has KNULLI and PICO-8. Use it in **TF1/INT**. Keep the original 64 GB card in its case.

### First trip by card reader

1. On the CubeXX, choose **Start → Quit → Shutdown System**. Wait for it to switch off. Move the 128 GB card from TF1 to the USB reader on your PC.
2. Open **File Explorer → This PC → SHARE → roms → pico8**. If Windows offers to format anything, click **Cancel**. The small BATOCERA drive holds the system.
3. Copy `bolt_hop.p8` from **mygames** into **pico8**. Eject the card in Explorer, put it back in TF1 and switch on.
4. Choose **Start → Game Settings → Update Gamelists**, then open **PICO-8 → bolt_hop**. Try the action buttons to find jump. The same button restarts after a crash.

Hand it to someone without explaining the controls. Watch their first jump. Did they tap too early or too late? That gives you a clue about what to tweak.

### Next trip by Wi-Fi

Leave the card in the handheld. Keep both devices awake on the same home network.

1. On the CubeXX, open **Start → Network Settings**, join your Wi-Fi and note the IP address.
2. Enable **SAMBA** under **Start → System Settings → Services**.
3. Paste this into the Windows Explorer address bar and press Enter.

```text
\\KNULLI\share\roms\pico8
```

If the name fails, replace `KNULLI` with the IP address from the handheld. If Windows asks for a login, try **root** with the password shown under **System Settings → Security**. You can always use the card reader. [KNULLI network guide](https://knulli.org/play/add-games/network-transfer/)

Pin the folder to **Quick access**. Exit the game on the CubeXX first, then copy your new cart over the old one and launch it again. For a new filename, update the game lists first. Keep editing the copy in **mygames**.

## Draw and make sounds

**Give the robot a face.** In the sprite editor, choose sprite **1**. Draw an 8 × 8 robot. Try a big eye on the right and two little wheels. In `_draw()`, replace the three lines under `-- robot` with:

```lua
spr(1,20,y)
```

Save and run. Can you still see its feet against the track? Try a brighter colour if they disappear.

**Make a jump sound.** In the SFX editor, pick slot **0**. Draw two short notes, one low and one high. Press Space to hear them. In the jump block, add `sfx(0)` just below the line that sets the jump speed. Try pressing Z in midair. You should only hear the sound when you actually jump.

**Make the track feel alive.** Try this with Claude after saving your artwork.

> Keep my sprites and sounds. Draw a row of little dashed lines on the floor that slide left at the same speed as the sparks. Freeze them when I crash. Explain how you make the dashes wrap around the screen.

## Fly through the forest in Glowwing

![Glowwing gameplay showing a yellow moth flying toward a gap between two tree trunks with one point scored](images/glowwing.png)

How many gaps can a little moth squeeze through? On Windows, double-click **Play Glowwing.cmd** in the project folder to open [Glowwing](games/glowwing.p8) in PICO-8. You can also drag the cart into an open PICO-8 window and press **Ctrl+R**.

Tap **Z** or **X** to flap. Let go to drift down. Each gap you clear earns a point. Tap again after a crash to retry. Your best score lasts until you quit the cart.

Try two short taps in a row. How much higher do you get? Find `vy=-2.65` in `flap()` and try `-2.3` for a gentler bounce. Save a copy with `save moth_lab` before experimenting.

## Try Gap Garden

Here's a different kind of jump. In [Gap Garden](games/gap_garden.p8), you're carrying a seed across a hole in the ground. Copy the cart into **mygames**, then type `load gap_garden` and `run` at the prompt. On GitHub, use **Download raw file** to get the cart.

Move with the arrow keys. **Z** jumps. **X** grows a bridge near the edge. Get to the green shoots on the right.

![Gap Garden showing the starting ledge, the gap and the goal](images/gap-garden-level.png)

Try a leap without the bridge. Now look at `floor_at(px)`. What happens when `bridge` becomes true? Ask Claude to help you make the bridge disappear two seconds after you plant it. How could you warn the player before it vanishes?

## Back up your games

For a quick checkpoint, load your game and type `save bolt_lab` at the prompt. Now you can experiment in **bolt_lab** and come back to **bolt_hop** later.

For an optional cloud copy, a family member can use [GitHub Desktop](https://docs.github.com/en/desktop/overview/getting-started-with-github-desktop) with a private family repository.

1. Create a repository in GitHub Desktop and choose **Publish repository** with **Keep this code private** selected.
2. Copy your tested `.p8` files from **mygames** into that repository folder. Leave purchase links and installers out.
3. Review the files in **Changes**, write a note like “Robot has wheels” and click **Commit to main**. That saves a checkpoint on the PC.
4. Click **Push origin** to send it to GitHub. Check that the cart appears on the repository page. Repeat the copy, commit and push whenever you want another cloud backup.

## Fix a snag

| What happened? | Try this |
| --- | --- |
| PICO-8 can't find my game | Type `folder` and check where you are. From the carts folder, type `cd mygames` before loading. |
| The handheld can't find it | Check **SHARE → roms → pico8**. Turn on file name extensions in Explorer and look for an extra `.txt`. Update game lists. |
| I'm still playing the old version | Exit the cart, copy the saved file again and relaunch. Try adding a little version number to the score label. |
| My edits disappeared | Check the folder and reload after external edits. Try `folder backups` at the PICO-8 prompt to look for an earlier copy. |
| It plays differently on the CubeXX | In the PICO-8 game list, check **Select → Advanced System Options → Emulator** for the official Lexaloffle engine. [KNULLI PICO-8 guide](https://knulli.org/systems/pico-8/) |

For more tricks, try the [illustrated Nerdy Teachers guide](https://nerdyteachers.com/PICO-8/Guide/) or the [PICO-8 manual](https://www.lexaloffle.com/dl/docs/pico-8_manual.html). On the CubeXX, try **PICO-8 → Splore** with Wi-Fi on. Find a game with a jump you love. How does it tell you when to press the button?
