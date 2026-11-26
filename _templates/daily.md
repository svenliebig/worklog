<%*
// find the most recent daily note before this one
const prev = app.vault.getMarkdownFiles()
  .filter(f => f.path.startsWith("logs/") && f.basename < tp.file.title)
  .sort((a, b) => b.basename.localeCompare(a.basename))[0];

let carry = "";
if (prev) {
  const text = await app.vault.read(prev);
  const lines = text.split("\n");
  const start = lines.findIndex(l => /^#\s+Today\s*$/.test(l));
  if (start !== -1) {
    let section = lines.slice(start + 1);
    const end = section.findIndex(l => /^#\s/.test(l));
    if (end !== -1) section = section.slice(0, end);
    carry = section.filter(l => /^\s*- \[ \]/.test(l)).join("\n");
  }
}

// move daily notes older than one month (by the date in the file name)
// from logs/ to logs/archive/; set ARCHIVE to false to turn this off
const ARCHIVE = true;
const ARCHIVE_FOLDER = "logs/archive";
if (ARCHIVE) {
  try {
    const cutoff = moment().subtract(1, "month").format("YYYY-MM-DD");
    const old = app.vault.getMarkdownFiles().filter(f =>
      f.parent.path === "logs" &&
      /^\d{4}-\d{2}-\d{2}$/.test(f.basename) &&
      f.basename < cutoff);
    if (old.length && !app.vault.getAbstractFileByPath(ARCHIVE_FOLDER)) {
      await app.vault.createFolder(ARCHIVE_FOLDER);
    }
    for (const f of old) {
      const target = `${ARCHIVE_FOLDER}/${f.name}`;
      // never overwrite a note that is already in the archive
      if (app.vault.getAbstractFileByPath(target)) continue;
      // renameFile (not vault.rename) keeps links to the note intact
      await app.fileManager.renameFile(f, target);
    }
  } catch (e) {
    console.error("worklog: archiving old daily notes failed", e);
    new Notice("Worklog: archiving old daily notes failed, see console");
  }
}
-%>
# Everyday

- [ ] Check Mails
- [ ] Review open Pull Requests
- [ ] Merge open Pull Requests

# Today

<% carry %>
