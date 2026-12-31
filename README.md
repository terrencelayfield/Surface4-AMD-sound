# Surface4-AMD-sound

Adding sound to surface-linux on the Surface Laptop 4 (AMD).

> **Try a full shutdown first.** On the laptop this was built for, speakers and headphones started working after a full shutdown (not Restart), with none of the settings in this repository applied. The speakers have since worked on both the standard Fedora kernel and the linux-surface kernel, so the shutdown is the likely reason. The silence may start when Windows ran on the laptop before Linux and the laptop was only ever restarted, not shut down.

`surface-audio` 1.0.0-beta.2 is a diagnostic tool, not a confirmed fix. Use it if audio is still silent after a full shutdown.

## Install and test

For the Surface Laptop 4 (AMD) on Fedora with the linux-surface kernel.

1. Get the files and install. While this repository is private, you need to sign in to GitHub first:

   ```bash
   sudo dnf install -y gh git
   gh auth login
   gh repo clone terrencelayfield/Surface4-AMD-sound
   cd Surface4-AMD-sound
   ./install.sh
   ```

   The installer stops if the laptop doesn't have the right audio chip.

2. Shut down fully (not Restart), start again, and unplug any headphones.

3. Run the test and answer what you hear:

   ```bash
   surface-audio test
   ```

   It changes one group of settings at a time at reduced volume, then puts everything back. If you hear sound, it offers to load those settings at every startup. Results are saved in your home folder as `surface-audio-test-*.txt`.

| Command | What it does |
| --- | --- |
| `surface-audio status` | Shows what is saved and what the chip is using |
| `surface-audio disable` | Stops loading the saved settings at startup |
| `surface-audio uninstall` | Does the same, then removes the program |

After `disable` or `uninstall`, shut down fully to clear the settings from the chip.

## The problem

On Fedora, the laptop detected its audio chip and streamed sound to it, but the speakers and headphone jack stayed silent. Another owner reported the same silence on Linux Mint in [linux-surface issue #1806](https://github.com/linux-surface/linux-surface/issues/1806).

When it was silent, parts of the audio chip appeared to be in a low-power state. The evidence points to settings left behind by Windows. See [the findings](docs/findings.md).

| | |
| --- | --- |
| Laptop | Surface Laptop 4 (AMD), 15-inch. The 13.5-inch is not confirmed to be the same. |
| Audio chip | Realtek ALC274 (`10ec:0274`) |
| Subsystem ID | `10ec122c` |

To check that yours matches, run:

```bash
grep -E '^(Codec|Vendor Id|Subsystem Id)' /proc/asound/card*/codec#*
```

## How to help

You need Windows and Fedora, either on one Surface Laptop 4 (AMD) or on two. Follow the [capture guide](docs/windows-capture.md), which starts by checking that your laptops match. It uses [`scripts/capture-codec.sh`](scripts/capture-codec.sh) on the Fedora side, which:

- finds the ALC274 and plays a test sound
- saves the chip's settings to a text file
- puts the kernel setting it changes back as it was

It needs `alsa-utils` (`sudo dnf install alsa-utils`).

Open an issue to share your text files. Please don't upload the Realtek driver files or RtHDDump, because they aren't ours to redistribute.

## Next steps

1. Check audio after a Restart and after sleep.
2. On a laptop with Windows, choose Restart in Windows, start Linux, and see whether the silence appears.
3. If it does, run `surface-audio test` before shutting down.
4. If a setting then brings the sound back, send it to the Linux kernel.
