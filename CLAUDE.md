# CLAUDE.md

## This repo is a template

This is an Obsidian vault **template** for a daily worklog, not a personal
vault. Other people copy it, run `./eject.sh <name>`, and live with whatever
is committed here. Every change to the vault config, the templates, the
scripts or the bundled plugins becomes a default for all of them.

## Document every opinionated feature in the README

Whenever we add or change something specific and opinionated, update
`README.md` in the same change, so users know what the template does to
their vault before they find out by surprise.

Opinionated means anything a user would not get from an empty Obsidian
vault, for example:

- a preinstalled or preconfigured community plugin
- a setting in `.obsidian/` (appearance, font size, core plugins, hotkeys)
- a CSS snippet
- behaviour in `_templates/` (such as the task carry-over)
- a script in `.obsidian/scripts/` or a change to `eject.sh`
- a folder or naming convention

The README entry says what the feature does, why it is there, and how to
turn it off or change it if that is not obvious. Put it where it fits:

- *Setup* for things that work out of the box
- *Optional setup / improvements* for things the user has to opt into
- the *Structure* table for new files and folders

Longer walkthroughs go into `docs/` and are linked from the README. `docs/`
is removed on eject, so the README must still make sense without it.

If a change is purely internal and users cannot notice it, the README does
not need an entry.
