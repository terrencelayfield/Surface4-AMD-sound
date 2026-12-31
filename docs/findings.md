# Audio findings

All captures came from 15-inch Surface Laptop 4 (AMD) laptops with the same audio ID (`10ec:0274`, subsystem `10ec122c`). Windows used Realtek driver 6.0.9023.2.

## Current status

Speakers and headphones work in Fedora after a full shutdown, with no settings from this repository applied. The laptop was silent before that.

| Kernel | Result | Settings below |
| --- | --- | --- |
| `7.3.11-300.fc45` (standard Fedora) | Speakers and headphones work | "Fedora, working" column |
| `7.3.10-1.surface.fc45` (linux-surface) | Speakers work, headphones not reported | The same |

So the linux-surface kernel doesn't cause the silence by itself. The full shutdown is the most likely reason the sound came back. The silence hasn't been reproduced since, and it isn't recorded whether the linux-surface run also followed a full shutdown.

## Settings compared (node 0x20)

| Setting | Fedora, silent | Fedora, working | Windows, speakers playing |
| --- | --- | --- | --- |
| **`0x03`** | **`f000`** | **`0002`** | **`f002`** |
| **`0x0e`** | **`6400`** | **`65c0`** | **`65c0`** |
| `0x10` | `05a0` | `05a0` | `c5a0` |
| **`0x1b`** | **`424b`** | **`4e4b`** | **`4e4b`** |
| `0x33` | `8401` | `8401` | `8c01` |
| `0x3b` | `8000` | `8000` | `0000` |
| `0x4a` | `20db` | `20db` | `20fb` |
| `0x6b` | `40b8` | `40b8` | `50a0` |

## What this tells us

**`0x10` is not needed.** It was the first suspect, but sound works in Fedora while it still has its original value. The same is true of `0x33`, `0x3b`, `0x4a` and `0x6b`.

**`0x03`, `0x0e` and `0x1b` track the silence.** In both working cases, bit `0002` of `0x03`, bits `01c0` of `0x0e` and bits `0c00` of `0x1b` are on. In the silent capture they are all off. The kernel's Realtek driver describes these settings, for related chips, as power-down control, power supply for the audio converters, and power supply control. That suggests the chip was stuck in a low-power state. It is an inference from one silent capture, and hasn't been tested by changing those bits.

## What put the chip in that state

Not known. What we could rule out or not:

- The `alc298-samsung-amp` experiment writes only `0x22`, `0x23`, `0x25` and `0x26`, so it doesn't directly explain the three differences. Its leftovers were in the silent capture, which shows the chip had kept old values across at least one restart.
- The linux-surface kernel works on this laptop with the same settings as the standard kernel.
- Restart and sleep haven't been checked yet.
- We found no code in the kernel's Realtek driver that writes these three bits for the ALC274 by default. If the chip starts up in the low-power state, the driver would not correct it.
