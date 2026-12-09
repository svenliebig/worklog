# Append to today's note from anywhere

Goal: add a task — optionally with a link — to the *Today* section of the
current daily note from Raycast, without switching to Obsidian. The note is
created from the template (including carry-over) if it doesn't exist yet.

## Prerequisite: Advanced URI

Same plugin as in [raycast-daily-note.md](raycast-daily-note.md). The write
endpoint used here:

```
obsidian://adv-uri?vault=worklog&daily=true&heading=Today&mode=append&data=<url-encoded text>&openmode=silent
```

- `daily=true` — targets today's note; creates it from the daily template
  first if needed (Templater's carry-over runs before the append).
- `heading=Today&mode=append` — appends at the end of the `# Today` section
  instead of the end of the file.
- `data` — the URL-encoded markdown to append.
- `openmode=silent` — writes without opening the note or focusing Obsidian.

## Raycast script command

The vault ships a script command at `.obsidian/scripts/add-to-worklog.sh`.
It takes a text argument and an optional URL, builds `- [ ] text` or
`- [ ] [text](url)`, URL-encodes it (via `osascript`, which ships with
macOS), and fires the URI above.

1. Open *Raycast Settings → Extensions → Script Commands* (install the
   extension if it's missing) and **Add Script Directory** →
   `<vault>/.obsidian/scripts`.
2. The command **Add to Worklog** appears. Assign an **alias** (e.g. `wl`)
   or a **global hotkey**.
3. Invoke it, type the text (and optionally paste a URL into the second
   field), hit Enter. The line lands under `# Today`.

The script derives the vault name from its own location inside the vault,
so renaming the vault (e.g. via `eject.sh`) needs no update.

## Quicklink alternative (text only, no script)

For plain text without a link, a Raycast **Quicklink** does the job with no
script at all — Raycast prompts for the argument inline and URL-encodes it:

```
obsidian://adv-uri?vault=worklog&daily=true&heading=Today&mode=append&data=-%20%5B%20%5D%20{argument name="task"}&openmode=silent
```

(`-%20%5B%20%5D%20` is the pre-encoded `- [ ] ` bullet prefix.)

## Terminal

```bash
open -g "obsidian://adv-uri?vault=worklog&daily=true&heading=Today&mode=append&data=-%20%5B%20%5D%20Some%20task&openmode=silent"
```

The script also works as a plain CLI command — see
[cli-append-worklog.md](cli-append-worklog.md) for usage and how to put it
on the `PATH`.

## Karabiner-Elements (without Raycast)

Karabiner-Elements can run a shell command on a key press, but it cannot
ask for text the way Raycast does. The rule below therefore shows a small
macOS dialog for the text and passes the answer to the vault's script.
Save it as
`~/.config/karabiner/assets/complex_modifications/obsidian-add-to-worklog.json`:

```json
{
  "title": "Obsidian add to worklog",
  "rules": [
    {
      "description": "SUPER+T: add a task to today's worklog note",
      "manipulators": [
        {
          "type": "basic",
          "from": {
            "key_code": "t",
            "modifiers": {
              "mandatory": ["left_command", "left_control", "left_option", "left_shift"]
            }
          },
          "to": [
            {
              "shell_command": "t=$(osascript -e 'text returned of (display dialog \"Add to worklog:\" default answer \"\")') && [ -n \"$t\" ] && '/path/to/vault/.obsidian/scripts/add-to-worklog.sh' \"$t\""
            }
          ]
        }
      ]
    }
  ]
}
```

Adapt the path to the script and `mandatory` to the modifiers of your own
"super" key. Then enable the rule under *Karabiner-Elements → Settings →
Complex Modifications → Add predefined rule*.

Pressing *Cancel* or leaving the field empty adds nothing. The dialog
takes the text only; for a task with a link, use the script from the
terminal. How to adapt the rule to a super key that is a Karabiner layer
is described in [karabiner-meetings.md](karabiner-meetings.md).

If the dialog opens behind other windows, it was started by a background
process without focus; click it once, or keep the Raycast command for
this one.

## Troubleshooting

- **Nothing happens** — same checks as in
  [raycast-daily-note.md](raycast-daily-note.md): the vault must have been
  opened once on this machine and the vault name must match the folder name.
- **Command doesn't appear in Raycast** — the script directory registered
  under *Script Commands* must point at the script's current location
  (`<vault>/.obsidian/scripts`). If the script moved, remove the old
  directory and add the new one. The folder is hidden in the picker —
  press `⌘⇧.` to show dotfolders.
- **Line ends up at the bottom of the file** — the `heading` parameter is
  case-sensitive and must match the section heading in the template
  (`# Today`).
