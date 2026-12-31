# Audio findings

These results come from one laptop that was silent in Fedora and a second, matching laptop running Windows.

All captures came from 15-inch Surface Laptop 4 (AMD) laptops with the same audio ID (`10ec:0274`, subsystem `10ec122c`). Windows used Realtek driver 6.0.9023.2.

## Current status

Speakers and headphones work in Fedora after a full shutdown, with no settings from this repository applied. The laptop was silent before that.

| Kernel | Result | Settings below |
| --- | --- | --- |
| `7.3.11-300.fc45` (standard Fedora) | Speakers and headphones work | "Fedora, working" column |
| `7.3.10-1.surface.fc45` (linux-surface) | Speakers work, headphones not reported | The same |

So the linux-surface kernel doesn't cause the silence by itself. The full shutdown is the most likely reason the sound came back. Sound also kept working after a restart and after sleep. The silence hasn't been reproduced since, and it isn't recorded whether the linux-surface run also followed a full shutdown.

## Settings compared (node 0x20)

The first two columns are full captures from the same laptop.

| Setting | Fedora, silent | Fedora, working | Windows, speakers playing |
| --- | --- | --- | --- |
| **`0x03`** | **`f000`** | **`0002`** | **`f002`** |
| **`0x0e`** | **`6400`** | **`65c0`** | **`65c0`** |
| **`0x1b`** | **`424b`** | **`4e4b`** | **`4e4b`** |
| `0x22` | `0039` | `8f00` | `8f00` |
| `0x23` | `04f0` | `88f4` | `88f4` |
| `0x24` | `002c` | `0000` | `002c` |
| `0x25` | `0001` | `0000` | `1800` |
| `0x26` | `b011` | `0000` | `b400` |
| `0x27` | `0091` | `0000` | `0091` |
| `0x29` | `b03f` | `3000` | `b03f` |
| `0x31` | `c400` | `8400` | `c400` |
| `0x10` | `05a0` | `05a0` | `c5a0` |
| `0x33` | `8401` | `8401` | `8c01` |
| `0x3b` | `8000` | `8000` | `0000` |
| `0x4a` | `20db` | `20db` | `20fb` |
| `0x6b` | `40b8` | `40b8` | `50a0` |

The other 114 settings are the same in both Fedora captures. Outside this table, the two Fedora captures differ only in microphone levels.

## What this tells us

**The settings that differ only in Windows are not needed.** That covers `0x10`, `0x33`, `0x3b`, `0x4a` and `0x6b`. Sound works in Fedora while they keep their silent values.

**`0x03`, `0x0e` and `0x1b` track the silence.** Bit `0002` of `0x03`, bits `01c0` of `0x0e` and bits `0c00` of `0x1b` are on in both working cases and off in the silent one. The kernel's Realtek driver describes these settings, for related chips, as power-down control and power supply control. That suggests the chip was stuck in a low-power state.

**The silent chip still held Windows settings.** `0x24`, `0x27`, `0x29` and `0x31` match Windows exactly in the silent capture, and have different values after a full shutdown. We found nothing in the kernel's Realtek driver that writes those values. `0x22`, `0x23`, `0x25` and `0x26` match the end of the kernel's `alc298-samsung-amp` experiment instead.

## Likely explanation

1. Windows ran on the laptop before Fedora, which its owner has confirmed. It may have put the chip in a low-power state when it stopped.
2. The drive was wiped and Fedora was installed. Wiping a drive doesn't reset the audio chip. If the laptop was only restarted from then on, the chip may never have lost power and would have kept that state.
3. Linux doesn't write these three settings for this chip, so it never turned the power back on.
4. A full shutdown reset the chip.

This fits the captures but is not proven. The silence hasn't been reproduced, and we don't know whether the laptop was ever fully shut down between Windows and the silent capture. The [linux-surface wiki](https://github.com/linux-surface/linux-surface/wiki/Surface-Laptop-4) describes a similar problem: static instead of audio when Windows ran just before Linux, fixed by a full shutdown.

## Recovering without a shutdown

Turning those three settings back on might wake a stuck chip. `surface-audio test` tries this as step 1. It is untested, because the chip isn't stuck now. If it works, the lasting fix would be a small change to the Linux kernel so that it sets them at startup.
