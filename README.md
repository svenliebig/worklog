# Worklog Template

An Obsidian vault template for a daily worklog: each day gets one note in
`logs/` (named `YYYY-MM-DD.md`), created from `templates/daily.md`. Unchecked
tasks (`- [ ]`) from the previous day are carried over automatically into the
new day's *Übertrag* section.

## Setup

1. **Get a copy and eject it.** Use this repo as a template (or clone it),
   then run:

   ```bash
   ./eject.sh my-worklog
   ```

   This removes the template's git history, the `docs/` folder and the
   script itself, and renames the folder. The folder name **is** the vault name in Obsidian —
   there is no separate setting for it.

2. **Open the vault.** In Obsidian choose *Open folder as vault* and pick the
   folder. When prompted, trust the vault and **enable community plugins** —
   [Templater](https://github.com/SilentVoid13/Templater) ships preinstalled
   and preconfigured in `.obsidian/` and executes the carry-over logic in the
   daily template. The same prompt enables the other bundled plugins,
   *Advanced URI* and *Excalidraw* (see below).

3. **Open today's note.** Command palette (`Cmd/Ctrl+P`) →
   *Daily notes: Open today's daily note*. This opens the note if it exists,
   or creates it from the template (including the carry-over) if it doesn't.
   Assign a hotkey under *Settings → Hotkeys* for one-key access.

Daily-notes folder, template wiring and the Templater trigger are all part of
the committed vault config — there is nothing else to configure.

### Old notes move to `logs/archive/`

Whenever a new daily note is created, the daily template also moves every
daily note older than one month from `logs/` to `logs/archive/`, so `logs/`
only shows the recent weeks. Age is taken from the date in the file name,
not from when the file was last edited. Links to archived notes keep
working, and the task carry-over still finds the previous note if it has
already been archived.

Nothing is deleted. To bring a note back, move it to `logs/` in Obsidian's
file explorer — but it is archived again with the next new daily note as
long as it is older than one month.

To turn this off, set `ARCHIVE` to `false` in `_templates/daily.md`. The
one-month cutoff and the target folder are set in the same block.

### Attachments go to `attachments/`

Images and other files you paste or drop into a note are saved to an
`attachments/` folder in the vault root, instead of landing next to your
notes in the root (Obsidian's default). Obsidian creates the folder on the
first paste. This keeps the vault root and `logs/` free of
`Pasted image ….png` files.

Change it under *Settings → Files and links → Default location for new
attachments* — for example to a subfolder next to the current note. To
relocate attachments you already have, move them inside Obsidian's file
explorer so the links in your notes are updated.

### Drawings with Excalidraw

The [Excalidraw](https://github.com/zsviczian/obsidian-excalidraw-plugin)
community plugin ships preinstalled and enabled, so a quick sketch or
diagram can live next to the day's notes instead of in a separate tool.
Create one via the command palette → *Excalidraw: Create new drawing*, and
embed it in a note with `![[drawing-name]]`.

The plugin runs with its default settings — the template does not commit a
configuration for it. Drawings therefore go to an `Excalidraw/` folder in
the vault root, which the plugin creates on first use; change that under
*Settings → Excalidraw*.

Don't need it? Turn it off under *Settings → Community plugins*, or
uninstall it there to also remove the roughly 5 MB plugin from
`.obsidian/plugins/`.

## Optional setup / improvements
### Open today's note from anywhere
With the *Advanced URI* community plugin, today's note is reachable via
deeplink — from a Raycast quicklink with a global hotkey, a macOS Shortcut,
or a shell alias:

```bash
open "obsidian://adv-uri?vault=my-worklog&daily=true"
```

Full walkthrough: [docs/raycast-daily-note.md](docs/raycast-daily-note.md).

### Append to today's note from anywhere

Advanced URI can also write: one Raycast command adds a task — optionally as
a markdown link — to the *Today* section of the current daily note, creating
the note from the template first if needed. The vault ships the script
command at `.obsidian/scripts/add-to-worklog.sh`; point Raycast's *Script
Commands* extension at that folder. The same script works from the plain
CLI too.

Full walkthrough: [docs/raycast-append-worklog.md](docs/raycast-append-worklog.md),
CLI usage and `PATH` setup: [docs/cli-append-worklog.md](docs/cli-append-worklog.md).

### Nicer fonts

Fonts that work well for this vault:

- [iA Writer Quattro](https://fontsource.org/fonts/ia-writer-quattro) —
  semi-proportional, designed for writing; makes plain markdown look
  structured.
- [IBM Plex Sans](https://fontsource.org/fonts/ibm-plex-sans) — a clean,
  slightly wider alternative for body text and the interface.
- [Cascadia Code](https://fontsource.org/fonts/cascadia-code) — monospace
  with ligatures, for the code/monospace font slot.

To install: download from the links above, unpack, and install only the
**latin `.ttf`** files for the weights you need (400/700 regular and italic
is plenty; 500/600 are used by some themes for headings). The `.woff`/
`.woff2` files and the other script subsets (cyrillic, greek, vietnamese)
are web-only — macOS Font Book won't take them. Then restart Obsidian and
pick the font under *Settings → Appearance → Font*.

## Structure

| Path                  | Purpose                                            |
| --------------------- | -------------------------------------------------- |
| `logs/`               | one note per day (`YYYY-MM-DD.md`)                 |
| `logs/archive/`       | daily notes older than one month, moved automatically |
| `attachments/`        | pasted images and files, created on first paste    |
| `Excalidraw/`         | drawings, created by the plugin on first use       |
| `_templates/daily.md` | daily template, including the carry-over and archive script |
| `docs/`               | optional setup guides (removed on eject)           |
| `.obsidian/`          | vault + plugin config (workspace state is ignored) |
| `eject.sh`            | one-time script to turn the template into a vault  |
