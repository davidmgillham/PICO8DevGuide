# Anbernic RG CubeXX PICO-8 Developer Guide

By the end of your first session, you’ll have a game you designed running on your CubeXX. Start on Windows, where you can try a new idea in seconds. Once it feels good, take it to the handheld and see how it plays with your thumbs.

[Install PICO-8](#1-install-pico-8-on-windows) · [Set up Wi-Fi](#2-connect-the-cubexx-to-wi-fi) · [Play emulator games](#3-launch-and-exit-emulator-games) · [Set up Claude](#4-set-up-a-game-project-in-claude) · [Build your first game](#5-build-and-test-your-first-game) · [Transfer your game](#6-get-your-game-onto-the-cubexx) · [Starter games](#7-three-games-to-try) · [Resources](#8-find-games-and-learn-more)

## 1. Install PICO-8 on Windows

1. Open the email your family forwarded with the **itch.io purchase link** for PICO-8. Follow the link and download the **Windows installer** (`setup.exe`). If the email has gone missing, use [itch.io purchase recovery](https://itch.io/docs/buying/already-bought).
2. Run the installer and launch **PICO-8** from the Windows Start menu. You should see a blinking cursor. Press **Alt+Enter** to switch between a window and fullscreen.
3. Type `folder` and press **Enter**. Explorer opens the place where PICO-8 looks for games. Inside it, create a folder called **mygames**. Inside **mygames**, create **colorflip**. Leave Explorer open.

A PICO-8 game lives in a **cartridge**, or **cart** for short. A single `.p8` file can hold the code, artwork, sounds and music. That’s the file you’ll copy to the CubeXX.

## 2. Connect the CubeXX to Wi-Fi

Your **128 GB development card** already has KNULLI and PICO-8. With the CubeXX powered off, make sure that card is in **TF1/INT**, then switch it on.

1. From the KNULLI home screen, press **Start** and open **Network Settings**.
2. Turn on **Enable Wi-Fi**. Under **Wi-Fi SSID**, pick the same home network your PC uses.
3. Enter your Wi-Fi password under **Wi-Fi Key**, then back out of the menu to connect.
4. Reopen **Start → Network Settings**. When you see an **IP address** like `192.168.1.42`, you’re connected. Make a note of yours for [copying games over Wi-Fi](#copy-over-wi-fi).

## 3. Launch and exit emulator games

Try a quick round of an NES or Game Boy game while you have the CubeXX handy.

1. Use **←** and **→** on the D-pad to pick a system from the carousel. Press the button shown beside **Select** at the bottom of the screen to open its game list.
2. Use **↑** and **↓** to highlight a game, then press the button shown beside **Launch**.
3. To exit, **hold Menu and press Start**. Keep both buttons held together until you’re back at the KNULLI game list.

Native PICO-8 has its own exit menu. From a running cart, press **Start → Options → Shutdown**. If you’re browsing Splore, highlight a game first.

## 4. Set up a game project in Claude

You’re the designer. You decide what the player can do, what counts as a win and whether a change makes the game more fun. Claude can write the Lua and edit the cart on your PC.

Claude is for ages 18 and up. Have an adult operate the app and review changes with you. You can talk through the ideas together and take over the controls for every playtest. [Anthropic’s age guidance](https://www.anthropic.com/transparency/voluntary-commitments)

1. Have the adult install [Claude Desktop for Windows](https://code.claude.com/docs/en/desktop-quickstart) and sign in with a plan that includes **Claude Code**.
2. Open the **Code** tab, choose **Local** and select **Open folder**. Pick the empty **colorflip** folder you just made. Local access lets Claude edit files on this PC. Claude needs an internet connection to work.
3. Start a new conversation in that folder. Give each new game its own folder inside **mygames** so it’s easy to find the right cart later.

Keep the Claude window and PICO-8 side by side. You’ll spend a lot of time going back and forth between them.

## 5. Build and test your first game

### Make Color Flip

Imagine a stream of blue and orange stars falling toward a little catcher. Tap one button to change the catcher’s colour. If the next star matches, you score. If you get it wrong, the round ends.

Try this prompt with the adult at the keyboard. Feel free to swap the stars for falling pizzas or tiny aliens.

> Create a playable PICO-8 game called Color Flip in this folder. Save it as colorflip.p8. Draw a catcher at the bottom of the screen and drop one star at a time down the middle. Each star is blue or orange. Press Z to switch the catcher between those colours. Start with a blue catcher and a blue star. Give me a point for each match and end the round on a mismatch. Show the score and let me restart with Z. Use simple shapes and give me about two seconds to react. Tell me how to test it.

Check that Claude created **colorflip.p8** in the folder. If you see a long answer full of code, ask Claude to save it as a complete PICO-8 cart in the open project folder.

### Play it on Windows

Drag **colorflip.p8** from Explorer into the PICO-8 window and press **Ctrl+R**. You can also start from the blinking cursor. Type each line and press Enter after it.

```text
cd /mygames/colorflip
load colorflip
run
```

Try three quick tests.

- Let the first blue star fall. Did you score a point without pressing anything?
- Tap **Z** once. Does the catcher switch colour once? Try holding the button down.
- Miss a star on purpose. Can you restart with **Z** and get back to zero?

### Change one thing, then play again

A two-second drop might feel slow once you’ve got the hang of it. Try asking for a little more pressure.

> Edit colorflip.p8 so the stars fall a little faster after every five points. Give me a moment to see the next colour before the star starts falling. Keep the first five stars at the original speed.

After Claude saves the change, press **Esc** to stop the game. At the prompt, type `load colorflip` and then `run`. **Reload after each Claude edit** so you’re testing the latest file. If you’ve made changes in the PICO-8 editor, save them with **Ctrl+S** before asking Claude to edit.

If something goes wrong, tell Claude what you did and what you saw. For example:

> I held Z and the catcher kept switching colours. I wanted it to switch once per press. Please fix that in colorflip.p8 and give me a quick test.

If PICO-8 shows an error, include the exact message and line number. If you liked the old version better, ask Claude to undo the last change.

**One more experiment.** Ask for a different shape for each colour. Can someone play the game just by watching the shapes?

## 6. Get your game onto the CubeXX

Use the **128 GB development card** for both transfer methods. Keep the original 64 GB card in its case while you work on games.

### Copy by SD card

1. On the CubeXX, press **Start → Quit → Shutdown System**. Wait for it to power off, then move the 128 GB card from TF1 to the USB card reader on your PC.
2. Open **File Explorer → This PC → SHARE → roms → pico8**. If Windows asks to format a drive, click **Cancel**. The small **BATOCERA** drive holds the operating system.
3. Copy **colorflip.p8** from your project folder into **pico8**. You can copy the three starter carts from this guide’s **games** folder at the same time.
4. Eject the card in Explorer, put it back in TF1 and switch on the CubeXX.

### Copy over Wi-Fi

This is handy when you’re trying five different star speeds in an afternoon. Leave the card in the CubeXX and keep both devices on the same home network.

1. Check that the CubeXX is still connected to your PC’s network. If you’ve switched networks, repeat [step 2](#2-connect-the-cubexx-to-wi-fi) to get the new IP address.
2. Open **Start → System Settings → Services** and turn on **SAMBA**.
3. Paste this address into the Windows Explorer address bar and press Enter.

```text
\\KNULLI\share\roms\pico8
```

If that fails, replace `KNULLI` with the IP address on the handheld. If Windows asks for a login, try **root** and the password shown under **System Settings → Security**. You can also use the card reader. [KNULLI network transfer guide](https://knulli.org/play/add-games/network-transfer/)

Exit the game on the CubeXX before copying a new version over the old one. Pin the folder to **Quick access** so you can find it next time.

### Launch and play

1. For a new cart, choose **Start → Game Settings → Update Gamelists**.
2. Open **PICO-8** in the game list and select **colorflip**. Try the two action buttons to find the one that switches colour.
3. To return to KNULLI from native PICO-8, use **Start → Options → Shutdown**. After replacing a cart with the same filename, launch it again to try the update.

If a game is missing, check that the file is directly inside **roms/pico8** and ends in `.p8` or `.p8.png`. In Explorer, turn on **File name extensions** to spot an accidental `.txt` ending. If a game behaves differently on the handheld, check **Select → Advanced System Options → Emulator** in the PICO-8 game list and choose the official Lexaloffle PICO-8 engine.

## 7. Three games to try

Open a cart below and choose **Download raw file** on GitHub. If you already have the project on your PC, look in **games**. Drag a cart into PICO-8 and press **Ctrl+R**, or copy it to the CubeXX using either method above.

### [Pulse Shift](games/pulse_shift.p8)

Race through five courses that get faster at every checkpoint. Tap **Z** or **X** to jump onto platforms, even when gravity flips you onto the ceiling. Green pads launch you automatically. Jump and hold the button to catch a gold boost ring. When you turn into a ship, hold to climb and release to dive.

| Title screen | Neon Quay | Nova Run |
| --- | --- | --- |
| ![Pulse Shift title above the neon skyline](images/pulse_shift_title.png) | ![The box on a platform above spikes, approaching a higher ledge](images/pulse_shift_neon_quay.png) | ![A ship flying toward a gap in front of a ringed planet](images/pulse_shift_nova_run.png) |

Press **↓** to return to course select. Choose a course with **←** or **→**, then press **Z** to resume from your checkpoint or **X** to start over. Can you collect all 15 gold shards?

### [Comet Patrol](games/CometPatrol.p8)

Pick your ship with **←** and **→**. Kestrel fires twin blasts, Wasp sprays a fan of shots and Titan punches through enemies lined up in a row. Press **Z** or **X** to launch and hold either button to fire.

| Kestrel in the hangar | Wasp in the first wave | Titan vs. Eclipse |
| --- | --- | --- |
| ![Kestrel selected on the Comet Patrol title screen](images/comet_patrol_title.png) | ![Wasp firing towards a falling green power-up](images/comet_patrol.png) | ![Titan dodging a fan of red shots from the final boss](images/comet_patrol_eclipse.png) |

Steer left and right to dodge shots and catch falling power-ups. When the **Nova** meter fills, press **↓** to clear incoming fire. A boss guards every fourth wave. Beat one to unlock the next sector, then use **↑** in the hangar to choose where to start. Can you survive all 12 waves?

### [Glowwing](games/glowwing.p8)

Tap **Z** or **X** to flap and let go to drift down. Each gap you clear between the tree trunks earns a point. Tap again after a crash to retry.

![A yellow moth flying between tree trunks in Glowwing](images/glowwing.png)

Want to remix one? Make a copy in its own project folder and ask Claude to help. Try a bonus life after every three waves in Comet Patrol or a wider gap in Glowwing.

## 8. Find games and learn more

- **Play on the CubeXX.** Connect to Wi-Fi and open **PICO-8 → Splore**. Try a game with just one button. How does it teach you what to do?
- **Find more carts.** Browse the [PICO-8 community](https://www.lexaloffle.com/bbs/?cat=7) and [PICO-8 games on itch.io](https://itch.io/games/tag-pico-8). A downloadable `.p8.png` cart looks like a picture but contains the game. Keep the original file intact.
- **Learn a trick.** The [Nerdy Teachers illustrated guide](https://nerdyteachers.com/PICO-8/Guide/) is great for sprites, colours and sounds. The [PICO-8 manual](https://www.lexaloffle.com/dl/docs/pico-8_manual.html) covers the editors, commands and shortcuts.
- **Check the handheld setup.** See the [KNULLI PICO-8 guide](https://knulli.org/systems/pico-8/) for emulator settings and game folders.

### Optional cloud backup

A family member can use [GitHub Desktop](https://docs.github.com/en/desktop/overview/getting-started-with-github-desktop) to keep a private copy of your games online. Create a private repository, copy your tested carts into it, then choose **Commit to main** and **Push origin**. A commit saves a checkpoint on the PC. Pushing sends it to GitHub. Repeat those steps when you want to back up a new version.
