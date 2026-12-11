# Ramux

A small Linux that runs in the browser. An x86 PC is emulated with
[v86](https://github.com/copy/v86) (WebAssembly) and boots
[Tiny Core Linux](http://www.tinycorelinux.net), rebranded as Ramux. Files live
in memory, so a restart or reload gives a clean machine.

This is the core: the boot files, the overlay that brands the system, and a
minimal launcher. Projects that embed Ramux bring their own page around it.

## Files

| Path | What it is |
| --- | --- |
| `index.html` | Minimal launcher: boots the machine, locks the pointer on click |
| `vendor/` | Kernel, root file system, desktop CD, BIOS images, and the v86 emulator |
| `overlay/` | Files overlaid on the stock Tiny Core system (background, title color, motd) |
| `tools/build.sh` | Rebuilds the boot files from the stock CD and `overlay/` |

## Run

```
python3 -m http.server 8000
```

Open <http://localhost:8000/>. Serve over HTTP, not as a file.

## The machine

Login is `ram` on host `ramux`; `sudo` needs no password. The shell is BusyBox
`sh`. `eth0` gets an address by DHCP; HTTP works to CORS-open sites via v86's
`fetch` backend (no HTTPS, no relay server). Set `host=` and `user=` on the
kernel command line to change the hostname and login.

After editing `overlay/`, run `sh tools/build.sh` (needs macOS) and commit the
updated files in `vendor/`.
