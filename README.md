<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Fart Hotel</h1>

*Fart Hotel* (2014) by Scott Cawthon is a guessing game for Android. This plays it on a Linux PC,
with the mouse, the keyboard or a gamepad.

It runs a small Android machine (QEMU) that shows nothing but the game and is gone when you leave
the game. The game is not changed. The machine has no internet connection, so nothing is sent
anywhere.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows and macOS](#windows-and-macos) ·
  [On a phone](#on-a-phone)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself. It is not in the git repository; the zip version of this project has it in the
folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Fart Hotel.apk`, version 1.5 | `da1595fd86e2da28a42d8950183bf003ad048cc82f0371361399bef13a9777f3` |

Also a PC with virtualization turned on in its BIOS or UEFI (called SVM on AMD, VT-x on Intel),
about 2 GB of disk space, most of it for Android, and 2 GB of free memory. The processor draws the
pictures; the graphics card doesn't matter.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/fart-hotel -- install ~/Downloads/"Fart Hotel.apk"
nix run github:KaleniG/fart-hotel
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.fart-hotel = {
  url = "github:KaleniG/fart-hotel";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.fart-hotel.nixosModules.default ];
programs.fart-hotel.enable = true;
```

or, with Home Manager:

```nix
imports = [ inputs.fart-hotel.homeManagerModules.default ];
programs.fart-hotel.enable = true;
```

Rebuild, then install the game itself once:

```sh
fart-hotel install ~/Downloads/"Fart Hotel.apk"
```

After that, *Fart Hotel* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.fart-hotel = {
  gameFolder = null;  # where the game and your progress go; e.g. "$HOME/Games/FartHotel"
                      # null: ~/.local/share/fart-hotel
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.fart-hotel`.

## Debian, Ubuntu, Mint

```sh
sudo apt install qemu-system-x86 qemu-system-gui zenity e2fsprogs curl libarchive-tools cpio gcc libc6-dev
sudo adduser "$USER" kvm    # then log out and back in
```

Then, in the folder with this README:

```sh
./fart-hotel install    # with the .apk file behind it, if it is not in Game or Downloads
./fart-hotel menu       # adds it to your app menu
./fart-hotel            # starts it
```

The first command also downloads Android-x86, a free Android for PCs (740 MB).

## Fedora

```sh
sudo dnf install qemu-kvm qemu-ui-gtk qemu-audio-pa zenity e2fsprogs curl bsdtar cpio gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S qemu-desktop zenity e2fsprogs curl libarchive cpio gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install QEMU for x86 with its GTK window, and `mkfs.ext4`, `curl`, `bsdtar`, `cpio` and `gcc`. With
`zenity`, the app menu entry can ask how to start. You need to be allowed to use `/dev/kvm`. Then
use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows and macOS

This isn't for these. Use an Android emulator such as [BlueStacks](https://www.bluestacks.com/) and
drop the `.apk` file into its window. Not tested here.

## On a phone

Copy the `.apk` file to an Android phone and open it there. The game is made for very old versions
of Android and only has 32-bit code: Android 14 and newer refuse it, and phones that only run 64-bit
apps can't play it at all. Not tested here.

## Playing

The game is made for touching: click where you would put your finger.

| | Mouse | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Touch the screen | Left button | Space or Enter, where the cursor is | A (the lowest button) |
| Move the cursor | Move | Arrow keys or W, A, S, D | Cross or left stick |
| Back, which leaves the game | | Escape | Start or B |
| Quit | | Ctrl + Q, or close the window | Hold Start and Select for a second |

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `fart-hotel play` or `fart-hotel window`. The picture always has
the shape of a phone's screen. The window has the same shape and keeps it when you change its size;
in full screen, black bars fill the rest.

The game opens in a second or two. Android itself needs about half a minute to start, so this is
done after each game for the next one, in the background and without a window; that takes 1 GB of
disk space. Only the first time, or after an update of the system, you have to wait for it. To do
without it, set `FARTHOTEL_QUICKSTART=0`; then you see Android start each time.

All commands:

```
fart-hotel                  start the game; asks whether to use full screen or a window
fart-hotel play             start it in full screen
fart-hotel window [SIZE]    start it in a window, 540x900 if you don't say how large
fart-hotel install [FILE]   set everything up from Fart Hotel.apk
fart-hotel menu             add the game to the app menu (not needed on NixOS)
fart-hotel prepare          get the next start ready, for the quick start
fart-hotel status           show what is installed where
```

Your progress is in the file `android.img` in `~/.local/share/fart-hotel`; to keep it somewhere
else, set `FARTHOTEL_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything,
delete that folder and, if you used `menu`, also `~/.local/share/applications/fart-hotel.desktop`
and `~/.local/share/icons/hicolor/256x256/apps/fart-hotel.png`.

## How it works

The machine is [Android-x86](https://www.android-x86.org/) 7.1. It starts from the original image,
which is never written to. `android/build.sh` adds a few small files to its initrd, the first thing
Linux loads: `hook.sh` and `init.btw.rc` hook the others into Android's own start, `run.sh` installs
the game the first time, and later starts it and turns the machine off when it is closed, and
`controls` (from `controls.c`) turns mouse, keyboard and gamepad into touches. The gamepad is read
outside of the machine by `gamepad.c`. `fix.c` is loaded into the game to work around a fault of
Android-x86's graphics library, which draws plain areas such as a sky in black. `window.c` is loaded
into QEMU to change a few things about its window.

All of this comes from [block-tank-wars](https://github.com/KaleniG/block-tank-wars), where it is
explained in more detail.

Tested in December 2026 on NixOS. The other systems and a real gamepad are not tested.

## If something doesn't work

- **"this needs /dev/kvm":** turn on virtualization in the BIOS or UEFI. If it is on, add yourself to
  the group `kvm` and log out and back in.
- **It isn't smooth:** start it with `FARTHOTEL_SIZE=540x900` in front, for a coarser picture, and close
  other programs that keep the processor busy.

## Licenses

- The script, the small programs, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including `icon.png`: © Scott Cawthon. This project has nothing to do with
  them. Please don't upload the game here or ask for it in the issues.
- Android-x86 is free software with parts by Google that aren't. It is not included; it is downloaded
  from the project's own page on SourceForge.

`./make-zip "Fart Hotel.apk"` packs this project together with the game into a zip in `dist/`, or in the folder
you name behind it, for your own computers (needs `zip`).
