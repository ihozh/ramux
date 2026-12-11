# Ramux · Social Shields

**https://github.com/ihozh/26_webLinux**


Ramux is a small Linux computer with a graphical desktop that runs in the browser, for students who are learning
Linux. A static page: an x86 PC is emulated with [v86](https://github.com/copy/v86) (WebAssembly) and boots
[Tiny Core Linux](http://www.tinycorelinux.net), rebranded as Ramux. The page has no server of its own, and a student cannot
break anything: Restart gives a clean machine.

## What it does

The whole page is the machine: a slim top bar (home link, name, status, Full screen, Restart) and the machine's
screen in everything below it. There is no other text on the page.

- **Desktop**: the screen is drawn on a canvas, scaled to fit the window. Tiny Core starts X with the FLWM window
  manager, a dock, a terminal (aterm), an editor and a control panel. Clicking the screen locks the pointer to the
  machine and sends it the keyboard; Esc releases both.
- **Restart**: reboots the machine. Files live in memory, so a restart or a reload wipes them.

- **Network**: HTTP only, see below.

The student is the user `ram` on the host `ramux`; `sudo` needs no password. There is no bash; the shell is
BusyBox `sh`.

## Network

The machine has a network card (`eth0`, an NE2000) and gets `192.168.86.100` by DHCP at boot. There is no relay
server behind it: v86's `fetch` backend (`net_device` in `index.html`) plays the router inside the page. It answers
DHCP, DNS and ping itself, and turns each HTTP request the machine makes on port 80 into a `fetch()` call of the
browser. What follows from that:

- `wget http://...` works for sites that let other origins read them (CORS), such as `api.github.com`,
  `raw.githubusercontent.com` and `icanhazip.com`. Other sites answer `502 Fetch Error`.
- When the page is served over HTTPS, the browser request is made over HTTPS, though the student types `http://`.
- Nothing else works: no `https://` from inside the machine (BusyBox `wget` has no TLS), no SSH, no `tce-load`
  (the Tiny Core repository sends no CORS header). Every name resolves to `192.168.87.1` and every ping is
  answered, by the page, so neither says anything about the real host.
- Requests go out from the student's browser, with the student's address. The site relays nothing.

For real TCP, set `relay_url` to a `wisp://`/`wisps://` server or a WebSocket Ethernet relay. That needs a server
to run and to keep from being abused, which is why it is not the default.

## Files

| File | What it is |
| --- | --- |
| `index.html` | The page: layout, screen, emulator setup |
| `overlay/` | Files laid over the stock Tiny Core system: the desktop background script, the Ramux mark, the window title color, the login greeting |
| `tools/build.sh` | Builds the three boot files below from the stock CD and `overlay/` |
| `tools/logo.html` | Source of the Ramux mark (`overlay/opt/ramux/logo.png`) |
| `vendor/vmlinuz` | Tiny Core 11.0 kernel, unchanged (GPL) |
| `vendor/initrd.gz` | Tiny Core root file system (`core.gz`) with `overlay/` appended as a second cpio archive |
| `vendor/cde.iso` | Data CD with Tiny Core's `cde/` folder: the X desktop extensions |
| `vendor/libv86.js`, `vendor/v86.wasm` | v86 0.5.473, from the `v86` npm package (BSD 2-Clause, see `vendor/LICENSE.v86`) |
| `vendor/seabios.bin`, `vendor/vgabios.bin` | BIOS images from the v86 repository (SeaBIOS, LGPL) |

## Changing what is inside Linux

The page boots the kernel directly (`bzimage`, `initrd` and `cmdline` in `index.html`), so there is no boot menu.
The kernel unpacks every cpio archive in the initrd in order, which lets `overlay/` add to or replace files of the
stock system without rebuilding it:

- `overlay/etc/skel/.setbackground` sets the desktop: the site's gray with the Ramux mark in the middle. Tiny Core
  copies `/etc/skel` into the user's home at boot and keeps a `.setbackground` that is already there.
- `overlay/etc/skel/.profile` is the stock file with the window title color changed to the brand green.
- `overlay/etc/motd` is the greeting printed at login.
- The host name and the user name come from `host=ramux user=ram` on the kernel command line.

After editing `overlay/`, run `sh tools/build.sh` (macOS tools only; it downloads the stock CD from
`https://i.copy.sh/TinyCore-11.0.iso` into `.cache/` on first use) and commit the files it writes to `vendor/`.
A new file needs a line in the script's file list. The dock icons live in the `Xprogs` and `wbar` extensions on the
CD and are not changed.

The brand stylesheet loads from `https://socialshields.org/brand.css`, icons from `https://icons.socialshields.org`.

## Run locally

Any static server works. The page must be served over HTTP, not opened as a file.

```
python3 -m http.server 8000
```

Then open <http://localhost:8000/>.

## Deploy

Static hosting with no build step and output directory `/` (Cloudflare Pages, or `npx wrangler deploy`).
No special headers are needed. The largest file is 10 MB, under Cloudflare's 25 MB limit per file.

## Style

Follows the Social Shields style guide and the look of socialshields.org: shared `brand.css` and tokens, the
rounded top bar with the home link at the left, light theme only (the black area is the machine's screen), 820px
breakpoint. Because the page is all screen, it has no footer band. Icon: `server-rack`, stroke style.
