# Meeting picker from anywhere

Goal: one keypress from any app opens the meeting picker in Obsidian —
1:1, 1:1 with my lead, or any other meeting — and lands you in the right
note.

## Prerequisites

- **Advanced URI** — same plugin as in
  [raycast-daily-note.md](raycast-daily-note.md).
- **The meeting commands exist.** Turn on *Settings → Templater → Enable
  startup templates* and restart Obsidian. Check with the command palette
  (`Cmd+P`): *Meetings: Open Picker* must be listed.

The URI that runs the command:

```
obsidian://adv-uri?vault=worklog&commandid=meetings%3Apicker
```

## Raycast script command

The vault ships a script command at `.obsidian/scripts/meeting.sh`. It
fires the URI above and brings Obsidian to the front, because the picker
is shown there.

1. If you have not done so for *Add to Worklog*: open *Raycast Settings →
   Extensions → Script Commands* and **Add Script Directory** →
   `<vault>/.obsidian/scripts` (press `⌘⇧.` in the picker to show
   dotfolders).
2. The command **Meeting** appears. Assign a **global hotkey** or an alias.

The script derives the vault name from its own location, so renaming the
vault needs no update.

## A dedicated key with Karabiner-Elements

To use a key combination Raycast cannot record (for example a "super" key
built from Caps Lock), let Karabiner-Elements run the script directly. Add
a rule under *Complex Modifications* with this `to` action:

```json
{ "shell_command": "'/path/to/vault/.obsidian/scripts/meeting.sh'" }
```

Alternatively, map the combination to the hotkey you assigned in Raycast.

For a setup without Raycast, including the full rule file, see
[karabiner-meetings.md](karabiner-meetings.md).

## Troubleshooting

- **Obsidian comes to the front but no picker appears** — the command is
  missing. Startup templates are off on this device, or Obsidian has not
  been restarted since they were turned on.
- **"no note in people/ with role: team"** — add a note per person to
  `people/` with the property `role: team` (or `role: lead`).
- **Nothing happens** — same checks as in
  [raycast-daily-note.md](raycast-daily-note.md): the vault must have been
  opened once on this machine and the vault name must match the folder
  name.
