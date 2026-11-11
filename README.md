# Ramnux · Social Shields

Ramnux is a small Linux computer with a graphical desktop that runs in the browser, for students who are learning
Linux. A static page: an x86 PC is emulated with [v86](https://github.com/copy/v86) (WebAssembly) and boots
[Tiny Core Linux](http://www.tinycorelinux.net) from a CD image. Nothing is sent to a server, and a student cannot
break anything: Restart gives a clean machine.

## What it does

The whole page is the machine: a slim top bar (home link, name, status, Full screen, Restart) and the machine's
screen in everything below it. There is no other text on the page.

- **Desktop**: the screen is drawn on a canvas, scaled to fit the window. Tiny Core starts X with the FLWM window
  manager, a dock, a terminal (aterm), an editor and a control panel. Clicking the screen locks the pointer to the
  machine and sends it the keyboard; Esc releases both.
- **Restart**: reboots the machine. Files live in memory, so a restart or a reload wipes them.

The student is the user `tc`; `sudo` needs no password. There is no network inside the machine and no bash; the
shell is BusyBox `sh`. The CD's boot menu waits a minute, so the page presses Enter for the student.

## Files

| File | What it is |
| --- | --- |
| `index.html` | The page: layout, screen, emulator setup |
| `vendor/libv86.js`, `vendor/v86.wasm` | v86 0.5.473, from the `v86` npm package (BSD 2-Clause, see `vendor/LICENSE.v86`) |
| `vendor/seabios.bin`, `vendor/vgabios.bin` | BIOS images from the v86 repository (SeaBIOS, LGPL) |
| `vendor/tinycore.iso` | Tiny Core Linux 11.0 CD image (19 MB, GPL), copied from `https://i.copy.sh/TinyCore-11.0.iso` |

To use a different system, replace the image and the `cdrom` line in `index.html`; adjust the boot-menu text the
page waits for (`skipBootMenu`). Larger desktops work but start slowly, and Cloudflare limits a file to 25 MB.

The brand stylesheet loads from `https://socialshields.org/brand.css`, icons from `https://icons.socialshields.org`.

## Run locally

Any static server works. The page must be served over HTTP, not opened as a file.

```
python3 -m http.server 8000
```

Then open <http://localhost:8000/>.

## Deploy

Static hosting with no build step and output directory `/` (Cloudflare Pages, or `npx wrangler deploy`).
No special headers are needed. The largest file is 19 MB, under Cloudflare's 25 MB limit per file.

## Style

Follows the Social Shields style guide and the look of socialshields.org: shared `brand.css` and tokens, the
rounded top bar with the home link at the left, light theme only (the black area is the machine's screen), 820px
breakpoint. Because the page is all screen, it has no footer band. Icon: `server-rack`, stroke style.
