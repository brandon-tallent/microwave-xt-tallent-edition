# Changelog

Versions are MAJOR.MINOR.PATCH. Major: breaks Sounds or the MIDI controller
numbers. Minor: features. Patch: fixes. The version is shown in the patcher
and on the second line of the XT's display as it starts up.

## Unreleased

## 1.2.1 — 2026-12-30

- The web patcher accepts 2.33 ROM images split into two 128 KiB files

## 1.2.0 — 2026-12-27

A more responsive instrument: the knobs, scanning through Sounds and loading them are all
quicker. Also new are 30 voices with the voice expansion, five effects, five warp modes,
Regen envelopes and Voice Spread. Sounds and Multis from 1.1.0 still load and play, and
every MIDI controller keeps its number. The
[New Features Guide](https://brandon-tallent.github.io/microwave-xt-tallent-edition/manual.html)
describes the new features in full.

### Before you update

- The Tallent Edition Sounds have new versions in the same places. The file replaces
  B049 to B128, so dump any of them that you changed before you send it.
- A Sound made with Randomize on Waldorf's operating system or an earlier release can
  hold values that only this release plays. If one sounds different, set Atk Curve and
  Dec Curve on the new [Envelopes] page to 0, and turn back the settings on the new
  [Effect 2] page.
- With Parameter Receive on, CC 66, 67 and 69 now move the settings of the effect. Some
  keyboards send them from a sostenuto, soft or second hold pedal.
- The pages after the Effect page and after [Amplifier Env] are one later, because each is
  followed by a new page.

### More responsive

- Knobs: the XT's display follows them about five times as fast. A value shows 15 ms after
  you turn its dial, on average, instead of 73 ms.
- Scanning Sounds: the next Sound's name and number show after 37 ms on an XT, on average,
  instead of 101 ms, and after about 80 ms on a Microwave II instead of 160 ms. The XT's
  display no longer goes blank for a moment between Sounds, Multis or pages.
- Page dial: turned slowly, it moves exactly one Sound a step. Before, it could skip several.
- Loading Sounds: a Sound loads its wavetables while the music goes on. Before, the XT took no
  MIDI for about a tenth of a second, and as long again for a wavetable of Oscillator 2.
  Now a note sent with the Program Change comes up to 20 ms late, and the ones after it
  are on time. Turning the Wavetable dial is as quick.
- Changing effects: a held note goes on while its effect changes. Before, it stopped for up to
  a tenth of a second.
- Full chords: with the voice expansion, envelopes and LFOs keep their speed with all voices
  held. In 1.1.0 they ran up to about 12 % slower.

### New

- All voices: an XT or XTk with the voice expansion plays 30 voices and a Microwave II
  plays 10, as with Waldorf's operating system. Release 1.1.0 played 25 and 8.
- Five effects after Mod Delay, on the XT and XTk:
  - Spiral, a delay that shifts each echo up or down in hertz.
  - Crystal, a delay that shifts each echo in semitones.
  - Growl, a delay whose Time bends with its own sound, from wavering echoes to distortion.
  - Hall, a large reverb whose tail can climb in octaves.
  - Room, a small, dense reverb whose reflections can move. Hall and Room can both
    last without end.
- [Effect 2], a second page with three more settings for every effect, Waldorf's too.
  Among them are Mix for Overdrive, the AutoWahs and Mod Delay, Damping and Low Cut for
  the Delays, Feedback for Chorus and Tone for the reverbs. All start where the effect
  sounds as before.
- FX Para 4, FX Para 5 and FX Para 6: modulation destinations for the three settings of
  [Effect 2].
- FX Lock, on a new Global page after [MPE], keeps the effect and its settings while you
  choose other Sounds. Store then leaves the Sound its own effect. It starts off.
- Five warp modes after Quantize, on the XT and XTk: Sync, FM, FM Noise, AM and RM. Sync
  plays the wave up to 16 times a cycle. FM, AM and RM use the other oscillator, and FM
  Noise uses white noise.
- Regen envelopes: Atk Curve and Dec Curve, on the new [Envelopes] page, bend all four
  envelopes from log (-64) to exponential (+63). Dec Curve also bends the Release. At 0
  the envelopes are Waldorf's. At any other Dec Curve, the Amp Decay and Release of an
  XT or XTk run at the full sample rate, so short Decays are sharp plucks.
- Voice Spread: the modulation source V. Spread, after Maximum, gives each note one of
  six fixed values on either side of zero. One slot of the matrix spreads a chord, or the
  voices of a Dual or Unisono note, in pitch, cutoff, panning or any other destination.
- MIDI controllers for the settings of the effect, which had none: CC 66, 67 and 68 for the
  Effect page, and CC 69, 96 and 97 for [Effect 2]. With Parameter Send on, the dials of
  both pages send them, and the type of effect goes out as SysEx.
- With Parameter Send on, choosing a Sound with the Page dial sends Bank Select (CC 32) and
  Program Change, so an editor can follow the XT.
- New versions of the Tallent Edition Sounds, which use the new warps, effects, Regen
  envelopes and Voice Spread. Eight of the 16 FX Sounds are new. Mod 1, Mod 2, the wheel
  and pressure change more of each Sound. The wavetables are the same.
- The patcher also patches an OS 2.33 ROM image for the Xenia emulator. Select the ROM image
  instead of Waldorf's update, and a patched ROM image downloads.

### Changed

- The patched update is named `microwave-xt-tallent-edition-<version>.mid`.

### Fixed

- PWM, Asym - and Mirror sound cleaner at high amounts. Release 1.1.0 held the last sample
  of the warped wave for up to 1/32 of a cycle.
- E352 and Honda Interpolation no longer distort where neighbouring waves differ strongly,
  as many do in wavetables 033 to 052.
- With E352 or Honda Interpolation, a note starts at its own wave position. Before, it glided
  there from where the last note of its voice had ended.
- An XT without the voice expansion keeps up with ten held notes of any Sound. In 1.1.0, two
  warps with PM 1>2, WaveShapr and an effect were too much for it.
- Depth of Chorus, both Flangers and Mod Delay no longer clicks when it is turned or
  modulated.
- Playing the factory Sound B103 (Dr Phibes) no longer disturbs the modulation Destination
  dial. In 1.1.0 the dial then jumped at AE Sustain and AE Release until the XT was
  restarted.

### Removed

- The Microwave I Sound converter. A Microwave I Sound dump sent to the XT is ignored.

### Playing these Sounds elsewhere

Sounds that use the new features load on release 1.1.0 and on Waldorf's operating system,
which play them without the new effects, the settings of [Effect 2], FX Para 4 to 6,
the new warp modes, Voice Spread and the two curves. A Microwave II with this release plays
them without the five effects and without warps.

## 1.1.0 — 2026-10-28

### New

- FX Para 1, FX Para 2 and FX Para 3: modulation destinations that move
  the three settings of a Sound's effect, such as a Chorus's Speed, a
  Delay's Feedback or an effect's Mix. Overdrive's Amp Type ignores FX
  Para 3. The note played last sets them. On release 1.0.0, a Sound that
  uses them moves the warp amounts of other voices instead, which is heard
  only when those voices' Sounds have a warp on.
- The FX Sounds: 16 bass Sounds that play their effect from velocity, key,
  clock LFOs, pressure and the wheel, four of them arpeggios. The
  Tallent Edition Sounds now fill B049 to B128.

### Changed

- MPE: Y is CC 74 alone, as the MPE specification sets it. The [MPE] page
  no longer chooses a second controller for Y.

### Fixed

- Microwave II: the effects no longer freeze the sound or distort the
  warps. A Microwave II (Board #1 on the Version page) plays 8 voices and
  has no X-Mod or Warp; their pages are hidden, and their MIDI controllers
  do nothing. Thanks to @nickb808-dev for reporting it (#1) and testing
  the fixes on a Microwave II.
- Microwave II: the modulation destination menu leaves out W1 Warp and W2
  Warp.
- The modulation Destination dial reaches every destination after a Multi
  has been loaded.
- Multi mode: the Multi keeps its name and part settings while notes play.
- MPE: when Manager pressure, Y or bend pushes a note to its limit and then
  returns, the note goes back to its own Member value instead of below it.

## 1.0.0 — 2026-10-26

### New

- Oscillator 2's wavetable: Osc2 can play a wavetable of its own.
- X-Mod: phase and amplitude modulation alongside FM, in either direction.
- Warp: nine ways to reshape each oscillator's wave, with W1 Warp and
  W2 Warp as modulation destinations.
- Honda Aliasing: two Aliasing settings that follow the Piston Honda Mk II.
- Interpolation: the wave position glides between waves, as on the E352
  and the Piston Honda, with Startwave Fine in hundredths of a wave.
- MPE input with per-note pitch bend, pressure and Y.
- MIDI controllers for every new setting.
- The Tallent Edition Sounds: 60 Sounds and nine wavetables.

### Changed

- An XT with the 30-voice expansion plays 25 voices.
- The demo song and the power-up front-panel test are removed.
