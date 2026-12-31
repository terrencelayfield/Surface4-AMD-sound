# Capture the working audio settings from Windows

These steps record how the Windows driver sets up the Realtek ALC274 while sound is playing. Comparing that with Fedora helps when audio is silent. Try a full shutdown first.

**The Windows steps have been used on one 15-inch laptop. The Fedora script has not been run on real hardware yet.** If one doesn't match what you see, stop and note what happened.

## Choose your setup

- **One laptop:** a Surface Laptop 4 (AMD) with both Windows and Fedora. Do every part.
- **Two laptops:** Windows on one Surface Laptop 4 (AMD) and Fedora on another, for example a 13.5-inch and a 15-inch. Do every part except the warm restart, which needs both systems on the same laptop. Check first that the two laptops match, as described below.

You also need wired headphones and a USB stick.

## Check the Windows laptop first

Do this before capturing anything. The 13.5-inch and 15-inch models may not use the same audio setup, and we haven't confirmed that they do.

1. In PowerShell, find the exact model:

   ```powershell
   (Get-CimInstance -Namespace root\wmi -ClassName MS_SystemInformation).SystemSKU
   ```

   | Result | Model |
   | --- | --- |
   | `Surface_Laptop_4_1958:1959` | 13.5-inch AMD: continue |
   | `Surface_Laptop_4_1952:1953` | 15-inch AMD: continue |
   | `Surface_Laptop_4_1950:1951` | 13.5-inch Intel: stop |
   | `Surface_Laptop_4_1978:1979` | 15-inch Intel: stop |

   These come from [Microsoft's SKU list](https://learn.microsoft.com/en-us/surface/surface-system-sku-reference).

2. Find the audio chip's ID:

   ```powershell
   Get-CimInstance Win32_PnPEntity | ? DeviceID -match 'VEN_10EC' | fl Name,DeviceID
   ```

   Look for `DEV_0274` and `SUBSYS_10EC122C`.

3. If you use two laptops, check the ID in Fedora as well:

   ```bash
   grep -E '^(Codec|Vendor Id|Subsystem Id)' /proc/asound/card*/codec#*
   ```

   Look for `0x10ec0274` and `0x10ec122c`.

If both IDs match, the capture is worth comparing. It still doesn't prove the two sizes are wired the same way, so treat any setting taken from the other size as something to test, not a known fix. If either ID differs, stop and share both results before going further.

## Part 1: In Windows

1. **Turn off Fast Startup.** Go to Control Panel > Power Options > Choose what the power buttons do, and untick "Turn on fast startup". If the option isn't there, it is already off.

2. **Check that the speakers and headphones both play sound.** On a fresh Windows install, run Windows Update first so it can install the Surface audio driver. If there is still no sound, fix that first, because the capture is only useful when audio works.

3. **Record the driver details.** Open PowerShell as administrator and run:

   ```powershell
   mkdir C:\audio
   Get-CimInstance Win32_PnPSignedDriver | ? HardwareID -match 'VEN_10EC' | fl DeviceName,HardwareID,DriverVersion,InfName | Tee-Object C:\audio\driver.txt
   ```

4. **Export the driver for your own reference.** Replace `oemXX.inf` with the `InfName` from step 3:

   ```powershell
   mkdir C:\audio-driver
   pnputil /export-driver oemXX.inf C:\audio-driver
   ```

   Don't upload this folder to this repository. The files belong to Realtek and Microsoft.

5. **Get RtHDDump**, Realtek's tool for dumping codec settings. ChimeraOS hosts [a copy](https://github.com/ChimeraOS/reverse-engineering-tools/raw/main/RtHDDump_V236.zip). It is a third-party copy that we haven't checked, so scan it before you run it. If Windows blocks it, stop there. Don't turn off security features to get it running.

6. **Run RtHDDump as administrator three times.** After each run, move its output text file into `C:\audio` under the name below, so the next run doesn't overwrite it.

   | File name | State during the run |
   | --- | --- |
   | `speakers.txt` | Music playing on the speakers, headphones unplugged |
   | `headphones.txt` | Music playing on wired headphones |
   | `idle.txt` | Headphones unplugged, nothing played for a minute |

7. **Copy `C:\audio` to the USB stick.**

## Part 2: In Fedora

Put [`capture-codec.sh`](../scripts/capture-codec.sh) on the Fedora side before you start. Keep headphones unplugged. The test sound may be loud if it works.

1. **Cold boot.** Shut the laptop down fully, turn it on, and boot straight into Fedora. Then run:

   ```bash
   ./scripts/capture-codec.sh cold
   ```

2. **Warm restart (one laptop only, optional).** Play a sound in Windows, choose **Restart** (not Shut down), and boot straight into Fedora. Then run:

   ```bash
   ./scripts/capture-codec.sh warm
   ```

Run the script even if you hear nothing. It asks what you heard and records your answer.

The warm restart may not make audio work. The [linux-surface wiki](https://github.com/linux-surface/linux-surface/wiki/Surface-Laptop-4) reports quiet static instead of audio when Windows was booted just before Linux, and recommends a full shutdown. Clear sound after a warm restart would be a useful clue. Static or silence doesn't rule anything out.

## What you should have

- `driver.txt`, `speakers.txt`, `headphones.txt` and `idle.txt` from Windows
- `fedora-cold.txt` from Fedora, plus `fedora-warm.txt` if you did the warm restart
- the model and audio IDs of each laptop

Read through the files before you share them publicly, and remove anything personal, such as a user name or serial number.

A dump shows only the settings at one moment. If Windows sends a timed sequence of commands, these files may not be enough on their own.
