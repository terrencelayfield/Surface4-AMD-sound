# Surface4-AMD-sound

Getting sound working in Linux on the Surface Laptop 4 (AMD), when the speakers and headphone jack are both silent.

## Fix: shut down fully

1. Choose **Shut down**, not Restart, and wait for the laptop to turn off.
2. Turn it on and start Linux directly. If you also have Windows, don't start it first.
3. Play something.

If you've just replaced Windows with Linux, do this once even if you've already restarted.

This brought back the speakers and headphones on one laptop: a 15-inch Surface Laptop 4 (AMD) running Fedora. No other change was needed. Sound kept working after a restart and after sleep, and the speakers work on both the standard Fedora kernel and the linux-surface kernel. **It has only been seen on that one laptop**, so please [open an issue](../../issues) to say whether it works on yours.

## Check that you have the same audio chip

```bash
grep -E '^(Codec|Vendor Id|Subsystem Id)' /proc/asound/card*/codec#*
```

Look for `0x10ec0274` (Realtek ALC274) and `0x10ec122c`. The 13.5-inch model hasn't been checked.

## If it's still silent

`surface-audio` 1.0.0-beta.2 is a diagnostic tool, not a confirmed fix. It tries a few chip settings while a sound plays, asks what you hear, and puts everything back. It has never been run on a laptop that was silent at the time.

1. Install it on Fedora:

   ```bash
   sudo dnf install -y git
   git clone https://github.com/terrencelayfield/Surface4-AMD-sound.git
   cd Surface4-AMD-sound
   ./install.sh
   ```

2. Unplug any headphones, then run the test **while the laptop is silent**:

   ```bash
   surface-audio test
   ```

3. If you hear sound, it may offer to load those settings at every startup.
4. Open an issue with the `surface-audio-test-*.txt` file from your home folder, whether or not it helped.

| Command | What it does |
| --- | --- |
| `surface-audio status` | Shows what is saved and what the chip is using |
| `surface-audio disable` | Stops loading the saved settings at startup |
| `surface-audio uninstall` | Does the same, then removes the program |

After `disable` or `uninstall`, shut down fully to clear the settings from the chip.

## Why it happens

This isn't proven. While the laptop was silent, parts of the audio chip appeared to be in a low-power state, and the chip still held some settings that match Windows. That laptop ran Windows before its drive was wiped and Fedora was installed. Windows may have left the chip that way. Wiping the drive doesn't reset the audio chip, and restarting may not cut its power, so the settings could carry over into Linux. The [findings](docs/findings.md) have the full comparison.

Another owner reported the same silence on Linux Mint in [linux-surface issue #1806](https://github.com/linux-surface/linux-surface/issues/1806). We don't know whether it has the same cause.

If you have Windows and Linux, the [capture guide](docs/windows-capture.md) explains how to record the chip's settings in each. Please don't upload Realtek driver files or RtHDDump, because they aren't ours to redistribute.

## License

[MIT](LICENSE)
