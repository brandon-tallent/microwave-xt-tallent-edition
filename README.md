# Microwave XT Tallent Edition

An unofficial firmware extension for the Waldorf Microwave II, XT and XTk, operating system 2.33:

* A more responsive instrument: Sounds load without holding up the notes that play, and the XT's display and LEDs keep up with the dials.
* Independent wavetable selection for both oscillators.
* X-Mod: new Phase and Amplitude modulation modes for both oscillators (XT and XTk).
* Warp: fourteen ways to change each oscillator's wave as it plays, from bending it to syncing it or modulating it with the other oscillator, with two new modulation destinations, W1 Warp and W2 Warp (XT and XTk).
* New aliasing settings modeled after the Industrial Music Electronics Piston Honda Mk II Eurorack module.
* Interpolation: optional smooth wavetable scanning as on the Synthesis Technology E352 Cloud Terrarium and the Piston Honda, with Startwave in hundredths of a wave.
* Five more effects: Spiral, Crystal and Growl, delays that shift their echoes in hertz or semitones or bend themselves, and Hall and Room, a large reverb whose tail can climb in octaves and a small one with a moving tail (XT and XTk).
* Three more settings for every effect, Waldorf's too, such as Mix for Overdrive and Mod Delay, Shimmer for Hall, Damping and Low Cut for the delays, and Feedback for Chorus.
* FX Para 1-6: six new modulation destinations that move the effect's settings, such as its Speed, Feedback or dry/wet mix.
* FX Lock: a Global setting that keeps the effect while you go through other Sounds.
* Voice Spread: a new modulation source that gives each note a fixed value of its own, to spread a chord or a Unison note out in pitch, brightness, panning or any other destination.
* Regen envelopes: log-to-exponential Attack and Decay Curves for all four envelopes, with sample-accurate Amp Decay and Release on the XT and XTk.
* MPE input, with per-note pitch bend, pressure and Y.
* MIDI controllers for every new setting but the two curves, and for the effect's own settings, which had none.
* The Tallent Edition Sounds: 80 Sounds and nine wavetables that use the new features.

Everything else works as Waldorf's manual describes. Only the demo song, the front-panel test at power-up and the Microwave I Sound converter are gone, to make room. On an XT or XTk, the new pages sit behind Shift with the Wavetable, FM Amount and Env Amount knobs. On a Microwave II, the Page dial reaches the new pages. Waldorf's update can be loaded again at any time.

See the [New Features Guide](https://brandon-tallent.github.io/microwave-xt-tallent-edition/manual.html) for how everything works.

## Installing

**[Open the firmware patcher](https://brandon-tallent.github.io/microwave-xt-tallent-edition/)**

1. Download Waldorf's **operating system 2.33 update** (`mw2_xt_xtk_sys_v233.mid`) from [Waldorf's Microwave II/XT/XTk page](https://waldorfmusic.com/legacy-microwave-ii-xt-xtk-series/).
2. Open the patcher above and select that file. `microwave-xt-tallent-edition-<version>.mid` downloads automatically.
3. Load the new file into a sequencer or MIDI file player and send its track to the MIDI interface connected to the XT's MIDI In. Switch off MIDI Clock and MIDI Time Code while you do this.
4. Play the file. The display reads `Receiving System Update...` for about two and a half minutes, then `Updating System...`. Don't switch the XT off while it does.
5. The XT restarts. As it starts up, the second line of the display names the Tallent Edition.

Your files stay in your browser; nothing is uploaded. To use the patcher
offline, click **Save this tool for offline use** on the page, then open the
downloaded HTML file in a current browser.

To update from an earlier release, patch Waldorf's update again and play the new file the
same way. The Tallent Edition Sounds are a separate file: send it again to get their new
versions, which replace B049 to B128.

To go back, play Waldorf's own `mw2_xt_xtk_sys_v233.mid` the same way. An
update replaces the operating system only: Sounds, Multis, wavetables and
Global settings stay as they are.

### In the Xenia emulator

The patcher also patches a ROM image for Xenia, the Microwave XT emulator in
[Gearmulator](https://github.com/dsp56300/gearmulator).

1. Open the patcher and select your Xenia ROM image: the 256 KiB `.bin` file
   with OS 2.33. A new ROM image, named after yours and ending `_tallent.bin`,
   downloads automatically. Dual ROM images can be uploaded together.
2. Put what downloaded in the folder Xenia loads its ROM from, and move every
   other Microwave ROM image out of that folder. Xenia loads the ROM with the
   highest OS version, and both files report OS 2.33.
3. Start Xenia. As it starts up, the second line of the display names the
   Tallent Edition.

Only the operating system changes. The factory waves, Sounds and Multis in
your ROM image stay as they are. A Waldorf update file (`.mid`) doesn't
install the Tallent Edition in Xenia: use the ROM image.

To go back, put your original ROM image back in place of the new one.

## Versions

The patcher shows the version at the top of the page. On the XT, the second
line of the display reads `Tallent Edition` and the version as it starts up. A version
ending in `-dev` is a build between releases.

[CHANGELOG.md](CHANGELOG.md) lists the changes in each release.
[Releases](https://github.com/brandon-tallent/microwave-xt-tallent-edition/releases)
has the patcher and the Tallent Edition Sounds for each release.

Sounds that use the new features still load in Waldorf's operating system,
which ignores those settings.

## Building from source

- Install [The Macroassembler AS](http://john.ccac.rwth-aachen.de:8000/as/) (`asl` and `p2bin`). The published patcher is built with 1.42 Beta.
- Install [Node.js](https://nodejs.org/) to apply the patch outside a browser.

```sh
make
make check
```

Apply the patch to Waldorf's update, to an OS 2.33 ROM image, or to both,
with the browser patcher under Node. Both give the same patched OS:

```sh
XT_STOCK_UPDATE=/path/to/mw2_xt_xtk_sys_v233.mid make check
XT_STOCK_ROM=/path/to/rom.bin make check
```

Build the patcher page:

```sh
XT_STOCK_UPDATE=/path/to/mw2_xt_xtk_sys_v233.mid make release
```

This writes `dist/microwave-xt-tallent-edition-patcher.html`, the patcher page with your build
inside it. Open it in a browser and use it as above.

## File layout

- `src/hooks.asm` the bytes the patch replaces in the stock image, each at its stock address
- `src/features/` the new features, assembled after the stock image
- `src/stock_abi.inc` the stock addresses the code assembles against; `src/patch_layout.json` the byte ranges the patch replaces
- `tools/make_patch.py` builds the patch; `web/` applies it

## License

Our original work is MIT licensed. No rights to Waldorf's software are granted by
this repository.
