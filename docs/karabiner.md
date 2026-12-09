# Worklog hotkeys with Karabiner-Elements

Goal: open today's daily note, or add a task to it, with one key
combination from any app, using only
[Karabiner-Elements](https://karabiner-elements.pqrs.org/). No Raycast
needed.

Karabiner-Elements can run a shell command on a key press. Both hotkeys
below use that to send a URL to Obsidian.

## Prerequisite: Advanced URI

The **Advanced URI** community plugin ships with the vault; enable
community plugins when Obsidian asks. It provides the URLs used below:

```
obsidian://adv-uri?vault=worklog&daily=true
```

- `vault` is the vault's **folder name** (there is no separate vault
  name). URL-encode spaces as `%20`.
- `daily=true` targets today's note and creates it from the daily
  template first if needed.

The vault must have been opened in Obsidian at least once on this machine.

## How a rule is installed

Each hotkey is one JSON file in
`~/.config/karabiner/assets/complex_modifications/`. After saving a file:

1. Open *Karabiner-Elements → Settings → Complex Modifications*.
2. Click *Add predefined rule*.
3. Find the rule by its title and click *Enable*.

## Your "super" key

The examples use a super key that holds all four modifiers
(`left_command`, `left_control`, `left_option`, `left_shift`). Replace
the `mandatory` list with the modifiers of your own combination.

If your super key is a Karabiner layer (a variable that is set while a
key is held) and not a modifier combination, drop the `modifiers` block
from `from` and add the `conditions` block your other layer rules use,
next to `from` and `to`. For example:

```json
"conditions": [{ "type": "variable_if", "name": "super", "value": 1 }]
```

## Open today's note

Save as `obsidian-daily-note.json`:

```json
{
  "title": "Obsidian daily note",
  "rules": [
    {
      "description": "SUPER+D: open today's worklog note",
      "manipulators": [
        {
          "type": "basic",
          "from": {
            "key_code": "d",
            "modifiers": {
              "mandatory": ["left_command", "left_control", "left_option", "left_shift"]
            }
          },
          "to": [
            {
              "shell_command": "open 'obsidian://adv-uri?vault=worklog&daily=true'"
            }
          ]
        }
      ]
    }
  ]
}
```

Adapt `vault=worklog` to the vault's folder name. Pressing the
combination brings Obsidian to the front with today's note, created from
the template (including the task carry-over) if it did not exist yet.

## Add a task to today's note

Karabiner-Elements cannot ask for text itself. This rule therefore shows
a small macOS dialog and passes the answer to the vault's script,
`.obsidian/scripts/add-to-worklog.sh`, which appends `- [ ] <text>` to
the *Today* section of today's note without bringing Obsidian to the
front.

Save as `obsidian-add-to-worklog.json`:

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

Replace `/path/to/vault` with the full path to the vault folder. The
script finds the vault name by itself.

- Pressing *Cancel* or leaving the field empty adds nothing.
- The dialog takes the text only. The script's optional second argument,
  a URL that turns the task into a link, is not available here.

## Troubleshooting

- **Nothing happens** — run the `shell_command` line in a terminal. If
  it works there, the `from` block does not match your key combination;
  Karabiner-EventViewer shows what the keys actually send.
- **A vault chooser appears** — the vault name in the URL does not match
  the folder name. If you renamed the vault (e.g. via `eject.sh`), update
  the rule.
- **The dialog opens behind other windows** — it is started by a
  background process without focus. Click it once to type.
- **The task ends up at the bottom of the note** — the script appends to
  the section `# Today`; the heading in `_templates/daily.md` must match
  exactly.
- **The note opens but is empty** — check that the core Daily Notes
  plugin's template points to `_templates/daily.md` and that Templater is
  enabled.
