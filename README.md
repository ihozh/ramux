# Ramux

Ramux is a small Linux with a graphical desktop that runs in the browser. An x86 PC is emulated with
[v86](https://github.com/copy/v86) (WebAssembly) and boots [Tiny Core Linux](http://www.tinycorelinux.net),
rebranded as Ramux. Files live in memory — a restart or reload gives a clean machine.

This repository is the OS core: the kernel, root file system, desktop extensions, v86 emulator, and the overlay
that brands the system as Ramux. The `index.html` here is a minimal launcher. Projects that embed Ramux supply
their own page around it.

## The machine

The student logs in as `ram` on host `ramux`; `sudo` needs no password. The shell is BusyBox `sh` (no bash).
Tiny Core starts X with the FLWM window manager, a dock, a terminal (aterm), an editor and a control panel.
Clicking the screen locks the pointer to the machine; Esc releases it.

## Network

`eth0` gets `192.168.86.100` by DHCP at boot. The `fetch` backend in `index.html` plays the router inside the
page — no relay server is needed. It answers DHCP, DNS and ping itself, and turns each HTTP request on port 80
into a `fetch()` call of the browser.

- `wget http://...` works for CORS-open sites (`api.github.com`, `raw.githubusercontent.com`, `icanhazip.com`, …).
  Other sites return `502 Fetch Error`.
- HTTPS from inside the machine does not work (BusyBox `wget` has no TLS; port 443 is not handled).
- `tce-load` does not work (the Tiny Core repository sends no CORS header).
- Every DNS name resolves to `192.168.87.1`; every ping is answered by the page.
- Requests leave from the student's browser with the student's IP. Nothing is relayed through a server.

For full TCP, set `relay_url` to a `wisp://`/`wisps://` server or a WebSocket Ethernet relay.

## Files

| File | What it is |
| --- | --- |
| `index.html` | Minimal launcher: boots the machine, locks the pointer, shows a hint |
| `overlay/` | Files overlaid on the stock Tiny Core system at boot |
| `tools/build.sh` | Builds the three boot files from the stock CD and `overlay/` |
| `tools/logo.html` | Source of the Ramux mark (`overlay/opt/ramux/logo.png`) |
| `vendor/vmlinuz` | Tiny Core 11.0 kernel, unchanged (GPL) |
| `vendor/initrd.gz` | Tiny Core root file system (`core.gz`) with `overlay/` appended as a second cpio archive |
| `vendor/cde.iso` | Data CD with Tiny Core's `cde/` folder: the X desktop extensions |
| `vendor/libv86.js`, `vendor/v86.wasm` | v86 0.5.473, from the `v86` npm package (BSD 2-Clause, see `vendor/LICENSE.v86`) |
| `vendor/seabios.bin`, `vendor/vgabios.bin` | BIOS images from the v86 repository (SeaBIOS, LGPL) |

## Overlay

The kernel unpacks every cpio archive in the initrd in order, so files in `overlay/` add to or replace the stock
system without rebuilding it:

- `overlay/etc/skel/.setbackground` — desktop background (gray with the Ramux mark)
- `overlay/etc/skel/.profile` — window title color
- `overlay/etc/motd` — login greeting
- Host name and user name come from `host=ramux user=ram` on the kernel command line

After editing `overlay/`, run `sh tools/build.sh` (needs macOS; downloads the stock CD from
`https://i.copy.sh/TinyCore-11.0.iso` into `.cache/` on first use) and commit the updated files in `vendor/`.

## Run locally

```
python3 -m http.server 8000
```

Then open <http://localhost:8000/>. The page must be served over HTTP, not opened as a file.

## Embed in another project

Copy `vendor/` into your project and point `index.html`'s v86 config at the files. The kernel command line
accepts `host=` and `user=` to set the hostname and login name.
