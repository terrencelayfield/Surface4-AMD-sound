# What the Windows and Fedora comparison found

Both captures came from 15-inch Surface Laptop 4 (AMD) laptops with the same audio ID (`10ec:0274`, subsystem `10ec122c`). Windows used Realtek driver 6.0.9023.2.

## Settings that differ (node 0x20)

| Setting | Fedora | Windows, speakers | Windows, headphones | Windows, idle |
| --- | --- | --- | --- | --- |
| `0x03` | `f000` | `f002` | `f002` | `f002` |
| `0x0e` | `6400` | `65c0` | `65c0` | `65c0` |
| **`0x10`** | **`05a0`** | **`c5a0`** | **`85a0`** | **`85a0`** |
| `0x1b` | `424b` | `4e4b` | `4e4b` | `4e4b` |
| `0x33` | `8401` | `8c01` | `8c01` | `8c01` |
| `0x3b` | `8000` | `0000` | `0000` | `0000` |
| `0x4a` | `20db` | `20fb` | `20fb` | `20fb` |
| `0x6b` | `40b8` | `50a0` | `50a0` | `50a0` |

`0x22`, `0x23`, `0x25` and `0x26` also differ. In Fedora they match the last command of the kernel's `alc298-samsung-amp` setting, which had been tried on that laptop, so they look like leftovers from that experiment.

## Main suspect: `0x10`

It is the only one of these settings that changes when the speakers are playing. One reading is that the top bit (`8000`) enables output in general and the next bit (`4000`) enables the speakers. Fedora has both off, which would fit silence from both the speakers and the headphones. This is an inference, not documented behavior.

The kernel's existing fix for an HP all-in-one with the same chip (`ALC274_FIXUP_HP_VERBS`) also sets both bits, writing `c580`.

## Other differences

- Windows sends speaker sound through output `0x02`. Linux uses `0x03`.
- Windows has the amplifier power flag (EAPD) off on the speaker pin while playing. Linux has it on.
- The Windows driver reports no Realtek smart amplifier.

The Fedora capture was not taken after a full shutdown.
