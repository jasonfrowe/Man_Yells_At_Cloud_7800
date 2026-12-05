# Man Yells at Cloud (Atari 7800)

A story game for the Atari 7800. Arthur, a retired mainframe programmer,
spends his days punching cards, his evenings breaking the AI-generated
Pong clones flooding the AtariAge forums, and his nights yelling at a very
patient cloud. Then a strange ROM shows him his own living room, and the
people he's been arguing with every night.

Everyone is welcome in retrogaming. Don't just leave slop and run: stay
and enjoy the meal.

**[▶ Play it in your browser](https://jasonfrowe.github.io/Man_Yells_At_Cloud_7800/)**
(keyboard or gamepad: the arrows, [Z] and [X]). It runs in
[js7800_astrocart](https://github.com/jasonfrowe/js7800_astrocart), an
Atari 7800 emulator with the AstroCart's second POKEY.

**Status:** the whole story plays from the title (STORY): a week of
cutscenes, day jobs, evenings and nights, the storm over NimbusWorks, the
mirror, the potluck, Sunday's forum and the credits. PROTOTYPES has each
scene on its own:

1. *The slop ROMs*: pixelkid_07's games, one a day (SUPER PADDLE BALL
   DELUXE, CYBER NEON BLASTER, 7800 SKYWOLFENDOOMRIM), from the overblown
   title screen to the crash. Each is the same broken Pong with something
   bolted on (robots marching through, a tank arena and an asteroid),
   showing off the MARIA mistakes a first 7800 program makes.
2. *The porch*: Arthur yells at the Cloud on the beat of the POKEY music
   until it breaks into rain and says one thing to him (nights 1 to 3).
3. *The day job*: punch cards at NimbusWorks, in 320A, 40 columns. Punch
   a 20-column program (LOAD, ADD, CNT, LOOP, OUT, and a 7-bit operand)
   that prints the target, to the office's POKEY muzak. A job a day (left
   and right on the menu pick it): HELLO, a count, and a whole card of
   PONG. GO HOME (below the card) goes back to the menu.
4. *The evening*: the 7800 homebrew forum, 40 columns with avatars. Read
   the regulars' threads (clues, and a rumor about card readers), download
   pixelkid_07's latest release, break it, and post a review built from
   canned phrases: a complaint for each bug Arthur saw, and on day 3 a kind
   option in every slot. A regular answers him. With its own POKEY loop.
5. *The mirror*: the finale's rooms, top-down in 160A. Walk through
   Arthur's living-room TV into the forum as a room, and through its TVs
   to Sue's workshop, Hal's arcade and Maria's library. pixelkid_07 hides
   in the hub; what they say depends on Arthur's reviews, then they follow
   (button 2: wait / follow). Joystick 2's fire, any time: a second player
   takes pixelkid. Two plates open the hub's door; Hal's rally is 20 hits
   together (player 2 takes Hal's paddle). Everyone hands over a card, already
   punched; with all four, and pixelkid on the feed lever, the big reader
   runs them and prints what the Cloud wrote: an invitation. Music by the composer from Cosmic Arc II (`tools/musicgen`).
   Select goes back to the menu.

The menu shows how many POKEYs it found: the music plays on two, or falls
back to lead, bass and drums on one. See [Concept.md](Concept.md)
for the design ([Concept_v1.md](Concept_v1.md) is the original pitch).

## Building

Needs [wasmtime](https://wasmtime.dev) (7800basic is vendored in
`tools/7800basic` as WebAssembly) and Python 3:

```sh
tools/build.sh        # -> build/myac.a78
tools/test_break.sh   # a bot breaks the slop ROM, headless (a7800 fork;
                      # DAY=2/3 the other ROMs, SLOPPY=1 MISS=3 a clumsier bot)
tools/test_porch.sh   # a bot plays the porch (ONEPOKEY=1: one POKEY)
tools/test_cards.sh   # GO HOME, a card punched by hand, days 2-3 Cloud Assisted
tools/test_forum.sh   # read, download, break, review and post (days 1-3)
tools/test_mirror.sh  # the mirror: pixelkid, player 2, the door, the rally, the cards
tools/test_story.sh   # the story, title to the mirror (ENDING=1: the potluck to the end)
.venv/bin/python tools/make_manual.py [--shots]   # the manual: docs/manual/*.pdf
```

The porch's controls: just the buttons. Arthur's aim swings across the
Cloud on every beat; yell (either button) while the dots are yellow, over
the Cloud. Hits build CALM (more for a streak, double for dead centre);
misses and mashing cost CALM and raise his blood pressure, and at the top
he's off to the rocking chair.

The graphics in `src/gfx/` are committed. After changing the art, remake
them with Pillow: `python3 -m venv .venv && .venv/bin/pip install pillow`,
then `.venv/bin/python tools/gfx.py`.

| Path | |
|---|---|
| `src/myac.bas` | The game (7800basic): settings, the menu, shared helpers, the sound driver (bank 1) |
| `src/slop.bas` | the slop ROMs, a title a day (bank 2) |
| `src/porch.bas` | The porch and the rain (bank 3) |
| `src/cards.bas`, `src/asm/cards.asm` | The day job: 320A, 40 columns, the card and its reader (bank 4) |
| `src/forum.bas`, `src/asm/forum.asm` | The evening: the forum and the review builder (bank 5) |
| `storyboard/forum.txt` | The forum's script: the regulars (swap in a forum name here), threads, posts, review phrases |
| `tools/forum.py` | The forum's script to `src/gen/forumtxt.asm` |
| `src/mirror.bas`, `src/asm/mirror.asm` | The mirror: rooms, pixelkid, player 2, the plates, Hal's rally (bank 6) |
| `storyboard/mirror.txt` | The mirror's rooms (maps drawn as text) and everything said in them |
| `tools/mirror.py` | The mirror's rooms and talk to `src/gen/mirrordat.asm` |
| `src/cut.bas`, `src/asm/cut.asm` | The cutscenes (bank 7) |
| `storyboard/script.txt`, `tools/script.py` | The cutscenes' words, to `src/gen/cuttxt.asm` |
| `src/storm.bas` | The storm over NimbusWorks, and the potluck (bank 8) |
| `docs/manual/` | The manual (HTML, and the PDF `tools/make_manual.py` prints) |
| `src/asm/text40.asm` | The 40-column (320A) text screens the day job and the forum share |
| `tools/gfx.py` | The art, drawn as text, and the fonts (the forum's avatars too) |
| `tools/test_break.sh`, `tools/emu/breaktest.lua` | Headless test: break the slop ROM |
| `src/asm/sound.asm` | The POKEY music player and TIA effects (from Cosmic Arc II), with the one-POKEY fallback |
| `tools/music.py` | The songs and effects, to `src/gen/` (hand-written, and generated: `GENERATED`) |
| `tools/musicgen/` | The composer (from Cosmic Arc II): seeded songs in many styles |
| `tools/test_porch.sh`, `tools/emu/porchtest.lua` | Headless test: the porch |
| `tools/test_cards.sh`, `tools/emu/cardtest.lua` | Headless test: the day job |
| `tools/test_forum.sh`, `tools/emu/forumtest.lua` | Headless test: the evening |
| `tools/test_mirror.sh`, `tools/emu/mirrortest.lua` | Headless test: the mirror |
| `tools/dmalog.py` | MARIA's DMA load per line (`A7800_DMA_LOG`, from the a7800 fork) |
| `tools/snap.sh` | Headless screenshots, with scripted inputs |
| `web/game.json`, `.github/workflows/web.yml` | The browser player on GitHub Pages (js7800_astrocart's shared workflow) |

## Hardware

- Atari 7800, two-button joystick (a second joystick for the co-op finale
  is optional)
- SuperGame-style cart with dual POKEY ($0450 + $0440)
- No AstroCart Math Unit needed: the game is meant to run for everyone
- Plays fully on a single POKEY (e.g. the 7800GD); the second POKEY adds layers
- Saves to the High Score Cart or SaveKey/AtariVox (optional)
- Tested on real hardware with the [AstroCart V4](https://github.com/jasonfrowe/Atari_AstroCart_v4) and the 7800GD

## Related projects

- [AtariGammaForce](https://github.com/jasonfrowe/AtariGammaForce): toolchain, cutscenes, jukebox
- [Cosmic_Arc_II_7800](https://github.com/jasonfrowe/Cosmic_Arc_II_7800): dual-POKEY music
- [a7800 fork](https://github.com/jasonfrowe/a7800): headless emulation and scripted testing

## License

GPL-3.0, as for the other projects in the series.
