# Surface4-AMD-sound

Adding sound to surface-linux on the Surface Laptop 4 (AMD).

> **There is no working fix yet.** Nothing in this repository will make audio work today. It currently holds tools for collecting the information needed to build a fix.

## The problem

On Fedora with the linux-surface kernel, the laptop detects its audio chip and streams sound to it, but the speakers and headphone jack stay silent. Another owner reported the same silence on Linux Mint in [linux-surface issue #1806](https://github.com/linux-surface/linux-surface/issues/1806).

The likely cause is chip setup that the Windows driver does and Linux doesn't. That is not confirmed.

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

1. Collect the Windows and Fedora captures.
2. Compare them to find the missing settings.
3. Test those settings on the laptop.
4. Package a working fix as an installer.
