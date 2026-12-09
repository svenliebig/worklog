	# Append to today's note from the CLI

Goal: add a task to the *Today* section of the current daily note straight
from the terminal — or from any tool that can run a shell command (macOS
Shortcuts, Alfred, git hooks, cron). Uses the same script as the Raycast
setup ([raycast-append-worklog.md](raycast-append-worklog.md)); the
`@raycast.*` lines in it are plain comments and don't affect CLI use.

## Requirements

- The vault opened once in Obsidian on this machine, with **Advanced URI**
  enabled (ships preconfigured).

## Direct call

```bash
<vault>/.obsidian/scripts/add-to-worklog.sh "Some task"
<vault>/.obsidian/scripts/add-to-worklog.sh "Review PR" "https://github.com/org/repo/pull/1"
```

- First argument: the task text (quote it if it contains spaces).
- Second argument (optional): a URL — the entry becomes
  `- [ ] [text](url)` instead of `- [ ] text`.

The note is created from the template first if it doesn't exist yet, and
Obsidian stays in the background.

## Putting it on the PATH

Pick one:

**Symlink with a short name** (recommended) — into a directory that's
already on your `PATH`, e.g. `~/.local/bin`:

```bash
ln -s "<vault>/.obsidian/scripts/add-to-worklog.sh" ~/.local/bin/wl
```

If `~/.local/bin` isn't on your `PATH` yet, add to `~/.zshrc`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Then from anywhere:

```bash
wl "Some task"
wl "Review PR" "https://github.com/org/repo/pull/1"
```

**Alias** — no symlink, name of your choice, in `~/.zshrc`:

```bash
alias wl='"<vault>/.obsidian/scripts/add-to-worklog.sh"'
```

**Add the scripts folder itself to the `PATH`** — then the command is the
full file name `add-to-worklog.sh`:

```bash
export PATH="<vault>/.obsidian/scripts:$PATH"
```

The symlink or alias is nicer to type; extending the `PATH` makes future
scripts in that folder available automatically.

## Troubleshooting

- **Nothing appears in the note** — same check as in
  [raycast-daily-note.md](raycast-daily-note.md): the vault must have been
  opened once in Obsidian on this machine. The vault name itself is derived
  from the script's location inside the vault (symlinks are resolved), so
  renames need no update.
