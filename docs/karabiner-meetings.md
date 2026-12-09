# Meeting picker with Karabiner-Elements only

Goal: one key combination from any app opens the meeting picker in
Obsidian, without Raycast. Karabiner-Elements can run a shell command on
a key press, and opening the picker is a single URL.

## Prerequisites

- **Advanced URI** — same plugin as in
  [raycast-daily-note.md](raycast-daily-note.md).
- **The meeting commands exist.** Turn on *Settings → Templater → Enable
  startup templates* and restart Obsidian. Check with the command palette
  (`Cmd+P`): *Meetings: Open Picker* must be listed.

## 1. Create the rule file

Save this as
`~/.config/karabiner/assets/complex_modifications/obsidian-meetings.json`:

```json
{
  "title": "Obsidian meetings",
  "rules": [
    {
      "description": "SUPER+M: open the Obsidian meeting picker",
      "manipulators": [
        {
          "type": "basic",
          "from": {
            "key_code": "m",
            "modifiers": {
              "mandatory": ["left_command", "left_control", "left_option", "left_shift"]
            }
          },
          "to": [
            {
              "shell_command": "open 'obsidian://adv-uri?vault=worklog&commandid=meetings%3Apicker'"
            }
          ]
        }
      ]
    }
  ]
}
```

Two things to adapt:

- `vault=worklog` is the vault's **folder name**. URL-encode spaces as
  `%20`.
- `mandatory` is an example for a "super" key that holds all four
  modifiers. If you already have rules for your super key, copy the
  modifiers from their `from` block.

If your super key is a Karabiner layer (a variable that is set while a
key is held) and not a modifier combination, drop the `modifiers` block
and add the same `conditions` block your other layer rules use, for
example:

```json
"conditions": [{ "type": "variable_if", "name": "super", "value": 1 }]
```

## 2. Enable the rule

1. Open *Karabiner-Elements → Settings → Complex Modifications*.
2. Click *Add predefined rule*.
3. Find *Obsidian meetings* and click *Enable*.

Press the combination: Obsidian comes to the front and shows the picker.

## Optional: one key per command

Add more manipulators to the same rule, each with a different `key_code`
and one of these ids in place of `meetings%3Apicker`:

| Command                         | `commandid`                |
| ------------------------------- | -------------------------- |
| Meetings: New 1:1               | `meetings%3Anew-1on1`      |
| Meetings: New 1:1 with My Lead  | `meetings%3Anew-1on1-lead` |
| Meetings: Plan or Move Next 1:1 | `meetings%3Aplan-1on1`     |
| Meetings: New Meeting           | `meetings%3Anew-meeting`   |
| Meetings: New Person            | `meetings%3Anew-person`    |

## Alternative: call the shipped script

The `shell_command` can also run the vault's script by its full path:

```json
{ "shell_command": "'/path/to/vault/.obsidian/scripts/meeting.sh'" }
```

The script finds the vault name by itself, so the rule survives a vault
rename. It breaks if the vault folder moves.

## Troubleshooting

- **Obsidian comes to the front but no picker appears** — the commands
  are missing. Startup templates are off on this device, or Obsidian has
  not been restarted since they were turned on.
- **Nothing happens** — run the `open '…'` line in a terminal. If it
  works there, the `from` block does not match your key combination;
  Karabiner-EventViewer shows what the keys actually send.
- **A vault chooser appears** — the vault name in the URL does not match
  the folder name.
