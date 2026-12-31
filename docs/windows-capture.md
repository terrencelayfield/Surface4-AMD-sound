# Capture the working audio settings from Windows

These steps record how the Windows driver sets up the Realtek ALC274 while sound is playing. Comparing that with Fedora may show what Linux is missing.

**These steps have not been tested on this laptop yet.** If one doesn't match what you see, stop and note what happened.

You need a Surface Laptop 4 (AMD) with Windows and Fedora installed, wired headphones, and a USB stick.

## Part 1: In Windows

1. **Turn off Fast Startup.** Go to Control Panel > Power Options > Choose what the power buttons do, and untick "Turn on fast startup". If the option isn't there, it is already off.

2. **Check that the speakers and headphones both play sound.** If they don't, fix that first, because the capture is only useful when audio works.

3. **Record the driver details.** Open PowerShell as administrator and run:

   ```powershell
   mkdir C:\audio
   Get-CimInstance Win32_PnPSignedDriver | ? HardwareID -match 'VEN_10EC' | fl DeviceName,HardwareID,DriverVersion,InfName | Tee-Object C:\audio\driver.txt
   ```

   The hardware ID should contain `DEV_0274` and `SUBSYS_10EC122C`. If it doesn't, you have a different model and these captures won't apply to it.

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

Put [`capture-codec.sh`](../scripts/capture-codec.sh) on the Fedora side before you start. Keep headphones unplugged for both runs. The test sound may be loud if it works.

1. **Warm restart.** Play a sound in Windows, choose **Restart** (not Shut down), and boot straight into Fedora. Then run:

   ```bash
   ./scripts/capture-codec.sh warm
   ```

2. **Cold boot.** Shut the laptop down fully, turn it on, and boot straight into Fedora. Then run:

   ```bash
   ./scripts/capture-codec.sh cold
   ```

Run the script even if you hear nothing. It asks whether you heard the sound and records your answer. If audio works after the warm restart but not after the cold boot, that strongly suggests Windows sets something that Linux doesn't.

## What you should have

- `driver.txt`, `speakers.txt`, `headphones.txt` and `idle.txt` from Windows
- `fedora-warm.txt` and `fedora-cold.txt` from Fedora

Read through the files before you share them publicly, and remove anything personal, such as a user name or serial number.

A dump shows only the settings at one moment. If Windows sends a timed sequence of commands, these files may not be enough on their own.
