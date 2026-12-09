<%*
// Startup template: registers the "Meetings: …" commands (see the bottom
// of this file). It is run once when Obsidian starts,
// so restart Obsidian (or "Reload app without saving") after editing it.
//
// "Meetings: Open Picker" asks what kind of meeting it is and then opens
// the right note, creating it first if needed. See README, section "Meetings".

const PEOPLE_FOLDER = "people";
const ONE_ON_ONE_FOLDER = "meetings/1on1";
const OTHER_FOLDER = "meetings/other";
const ONE_ON_ONE_TEMPLATE = "_templates/1on1.md";
const PERSON_TEMPLATE = "_templates/person.md";
// weeks until the next 1:1 if the person note has no `interval` property
const DEFAULT_INTERVAL_WEEKS = 2;

const FMT = "YYYY-MM-DD";
const templater = app.plugins.plugins["templater-obsidian"];
const today = () => moment().format(FMT);
const frontmatter = f => app.metadataCache.getFileCache(f)?.frontmatter ?? {};
const open = f => app.workspace.getLeaf(false).openFile(f);

// person notes are the notes in people/ with a matching `role` property
const people = roles => app.vault.getMarkdownFiles()
  .filter(f => f.parent.path === PEOPLE_FOLDER && roles.includes(frontmatter(f).role))
  .sort((a, b) => a.basename.localeCompare(b.basename));

// all 1:1 notes with a person, oldest first; date and person come from
// the file name ("YYYY-MM-DD Person Name")
const sessions = person => app.vault.getMarkdownFiles()
  .filter(f => f.parent.path === ONE_ON_ONE_FOLDER)
  .map(f => ({ file: f, m: f.basename.match(/^(\d{4}-\d{2}-\d{2}) (.+)$/) }))
  .filter(s => s.m && s.m[2] === person.basename)
  .map(s => ({ file: s.file, date: s.m[1] }))
  .sort((a, b) => a.date.localeCompare(b.date));

const sessionPath = (person, date) => `${ONE_ON_ONE_FOLDER}/${date} ${person.basename}.md`;

async function pickPerson(roles) {
  const list = people(roles);
  if (!list.length) {
    new Notice(`Meeting: no note in ${PEOPLE_FOLDER}/ with role: ${roles.join(" or ")}`);
    return null;
  }
  if (list.length === 1) return list[0];
  return tp.system.suggester(list.map(f => f.basename), list, false, "Who?");
}

async function createSession(person, date) {
  const existing = app.vault.getAbstractFileByPath(sessionPath(person, date));
  if (existing) return open(existing);
  const template = app.vault.getAbstractFileByPath(ONE_ON_ONE_TEMPLATE);
  if (!template) {
    new Notice(`Meeting: template ${ONE_ON_ONE_TEMPLATE} not found`);
    return;
  }
  // creates the folder if needed, applies the template and opens the note
  await templater.templater.create_new_note_from_template(
    template, ONE_ON_ONE_FOLDER, `${date} ${person.basename}`, true);
}

// open the note for today or the next planned one, else create today's
async function openOrCreate(person) {
  if (!person) return;
  const next = sessions(person).find(s => s.date >= today());
  if (next) return open(next.file);
  await createSession(person, today());
}

// create the note for the next session, or move an already planned one
async function planOrMove(person) {
  if (!person) return;
  const all = sessions(person);
  let planned = all.find(s => s.date > today());
  const todays = all.find(s => s.date === today());
  if (!planned && todays) {
    const move = await tp.system.suggester(
      ["Plan the next 1:1", "Move today's 1:1 to another day"],
      [false, true], false, person.basename);
    if (move === null) return;
    if (move) planned = todays;
  }

  let suggestion;
  if (planned) {
    suggestion = planned.date;
  } else {
    const interval = Number(frontmatter(person).interval) || DEFAULT_INTERVAL_WEEKS;
    const last = all.length ? all[all.length - 1].date : today();
    suggestion = moment(last, FMT).add(interval, "weeks").format(FMT);
    if (suggestion <= today()) suggestion = moment().add(interval, "weeks").format(FMT);
  }

  const label = planned
    ? `Move the 1:1 with ${person.basename} from ${planned.date} to (${FMT})`
    : `Next 1:1 with ${person.basename} (${FMT})`;
  const date = (await tp.system.prompt(label, suggestion))?.trim();
  if (!date) return;
  if (!moment(date, FMT, true).isValid()) {
    new Notice(`Meeting: "${date}" is not a date in the form ${FMT}`);
    return;
  }

  if (!planned) return createSession(person, date);
  if (date === planned.date) return open(planned.file);
  if (app.vault.getAbstractFileByPath(sessionPath(person, date))) {
    new Notice(`Meeting: there already is a 1:1 with ${person.basename} on ${date}`);
    return;
  }
  // renameFile (not vault.rename) keeps links to the note intact
  await app.fileManager.renameFile(planned.file, sessionPath(person, date));
  await app.fileManager.processFrontMatter(planned.file, fm => { fm.date = date; });
  await open(planned.file);
}

// drop characters that are not allowed in file names or break links
const fileName = input => (input ?? "").replace(/[\\/:#^\[\]|*?"<>]/g, " ").replace(/\s+/g, " ").trim();

// create a note in people/ from the person template
async function newPerson() {
  const name = fileName(await tp.system.prompt("Name of the person"));
  if (!name) return;
  const existing = app.vault.getAbstractFileByPath(`${PEOPLE_FOLDER}/${name}.md`);
  if (existing) return open(existing);
  const role = await tp.system.suggester(
    ["Team member", "My lead"], ["team", "lead"], false, name);
  if (!role) return;
  const template = app.vault.getAbstractFileByPath(PERSON_TEMPLATE);
  if (!template) {
    new Notice(`Meeting: template ${PERSON_TEMPLATE} not found`);
    return;
  }
  const file = await templater.templater.create_new_note_from_template(
    template, PEOPLE_FOLDER, name, true);
  if (file) await app.fileManager.processFrontMatter(file, fm => { fm.role = role; });
}

async function otherMeeting() {
  const title = fileName(await tp.system.prompt("Meeting title"));
  if (!title) return;
  const path = `${OTHER_FOLDER}/${today()} ${title}.md`;
  let file = app.vault.getAbstractFileByPath(path);
  if (!file) {
    if (!app.vault.getAbstractFileByPath(OTHER_FOLDER)) await app.vault.createFolder(OTHER_FOLDER);
    file = await app.vault.create(path, `---\ntype: meeting\ndate: ${today()}\ntags: []\n---\n\n`);
  }
  await open(file);
}

async function picker() {
  const kind = await tp.system.suggester(
    ["1:1", "1:1 – plan or move next…", "1:1 with my lead", "Other meeting"],
    ["open", "plan", "lead", "other"], false, "Meeting");
  if (kind === "open") await teamOneOnOne();
  else if (kind === "plan") await planNext();
  else if (kind === "lead") await leadOneOnOne();
  else if (kind === "other") await otherMeeting();
}
const teamOneOnOne = async () => openOrCreate(await pickPerson(["team"]));
const leadOneOnOne = async () => openOrCreate(await pickPerson(["lead"]));
const planNext = async () => planOrMove(await pickPerson(["team", "lead"]));

// Commands are registered on the app instead of the Templater plugin, so
// the command palette shows them as "Meetings: …" without a "Templater:"
// prefix. The ids are used by .obsidian/scripts/meeting.sh and hotkeys.
const register = (id, name, run) => app.commands.addCommand({
  id: `meetings:${id}`,
  name: `Meetings: ${name}`,
  callback: async () => {
    try {
      await run();
    } catch (e) {
      console.error(`worklog: command "Meetings: ${name}" failed`, e);
      new Notice(`Worklog: "Meetings: ${name}" failed, see console`);
    }
  },
});

register("picker", "Open Picker", picker);
register("new-1on1", "New 1:1", teamOneOnOne);
register("new-1on1-lead", "New 1:1 with My Lead", leadOneOnOne);
register("plan-1on1", "Plan or Move Next 1:1", planNext);
register("new-meeting", "New Meeting", otherMeeting);
register("new-person", "New Person", newPerson);
-%>
