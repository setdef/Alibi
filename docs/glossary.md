# Glossary

The words Alibi's code, documentation, and issues use, with the meaning each has here. The last column lists words not to use for that meaning.

## Alibis and what they excuse

| Word | Meaning | Avoid |
| --- | --- | --- |
| **suppression** | Code that switches a tool check off at one place, such as `# rubocop:disable Metrics/AbcSize`, `#[allow(...)]`, or `@ts-ignore`, or a construct with the same effect, such as RBS's `untyped`. It is the most common thing a pattern bans. | exception (in most languages it means a thrown error), ignore, directive |
| **tool check** | One thing a linter, type checker, or compiler verifies, such as a RuboCop cop or a Clippy lint. "A check" alone is Alibi's. | lint, cop, rule (each is one tool's word) |
| **pattern** | The Ruby regular expression that finds what an alibi file bans. | rule, ban, regex |
| **match** | One thing the pattern finds in a file the glob matches. | hit |
| **alibi** | The record that excuses one match: the path of its file, a snippet, an occurrence when it needs one, and the four answers. | entry, approval, exception, allow |
| **snippet** | The lines, copied from a file, by which an alibi finds its match. | excerpt |
| **occurrence** | Which of the matches in its snippet an alibi excuses, counting from 1. An alibi has one only when its snippet holds several. | index, nth |
| **ID** | The hexadecimal digits that name an alibi in messages, worked out from its path, snippet, and occurrence. | name, label, key, number, hash |
| **claim** | The match one alibi excuses, or why it excuses none. | vote, result |
| **whoever answers for the code** | The person or agent responsible for the code an alibi file covers: a maintainer, a reviewer, an orchestrating agent, or an auditor. | owner, team |

## The four answers

| Word | Meaning | Avoid |
| --- | --- | --- |
| **tried** | What someone tried, to fix the code instead of writing the alibi. | attempts, workaround |
| **evidence** | What shows that the match is necessary at its place, which a reader can look up. | proof, justification |
| **unfixable** | Why no change to the code can remove the match. | blocker, why not |
| **reason** | Why the match is necessary at its place, for a reader who wasn't there. | justification, comment |

## The alibi file

| Word | Meaning | Avoid |
| --- | --- | --- |
| **alibi file** | A KDL file, written and sealed by Alibi, that holds an about, a glob, a pattern, and the alibis for that pattern's matches. | ledger, exceptions file, allow-list, baseline (a list of existing violations to tolerate) |
| **about** | What an alibi file bans and why, for a reader who wasn't there. | description, summary, header (the comment at the top of the file) |
| **glob** | The pattern of paths that says which files an alibi file applies to. | file pattern (a pattern is the regexp) |
| **alternative** | One of the globs that a glob's braces stand for. | expansion, choice |
| **node** | KDL's word for one item of a document: a name, its arguments, and the nodes inside it. | element, field, entry (KDL's word for an argument or a property) |
| **format** | Which nodes an alibi file holds, and how Alibi writes each. | schema, layout, grammar |
| **format version** | The number, in the `format` node, that says which format a file is in. | schema version, file version, version (a version of Alibi is a release) |
| **schema** | The description of the format, in the KDL Schema language, for other tools to read. | model |
| **frame** | What surrounds a format's nodes in the file: the opening comment, the `format` node, and the seal. | header (the comment alone), envelope, wrapper |
| **seal** | The last node of an alibi file: a digest of everything above it, which no longer matches once something other than Alibi changes the file. | checksum, signature, hash, lock |
| **canonical form** | The one way Alibi writes given nodes as KDL, so that a diff shows only what changed. | style, pretty print, normalized form |
| **written by hand** | Said of an alibi file with no `format` node, which Alibi didn't write and refuses. | legacy, old format, unsealed |
| **example** | A file in `examples/alibi/`, written by hand, that `alibi init --example` starts a new alibi file from. It isn't an alibi file itself. | template, sample |

## The project

| Word | Meaning | Avoid |
| --- | --- | --- |
| **project root** | The folder where Alibi runs, and where every path in an alibi file starts. | repository root, base folder |
| **project file** | A file Alibi may read: any regular file under the project root, outside the skipped folders. | source file (a project file may hold any text) |
| **skipped folder** | A folder that a glob reaches into only when it names it: `.git` or `node_modules` anywhere, or `vendor`, `tmp`, or `target` at the project root. | excluded folder, ignored folder |

## Checking

| Word | Meaning | Avoid |
| --- | --- | --- |
| **check** | Comparing the matches of an alibi file's pattern with its alibis. | run, scan, lint |
| **verdict** | What a check concludes about one alibi file: it passes or it fails. After an error there is no verdict. | result, status, outcome |
| **report** | What a check prints for one alibi file. | output, log, summary |
| **advice** | The part of a report that says what to do about a failure. | remedy, suggestion, hint (it follows a refused command line) |
| **unexcused match** | A match with no alibi. | violation, offense |
| **stale alibi** | An alibi that matches nothing: its snippet is nowhere in its file, or the glob doesn't match its file. | orphan, dead entry |
| **ambiguous alibi** | An alibi whose snippet occurs more than once in its file, so it excuses nothing. | duplicate |

## Commands

| Word | Meaning | Avoid |
| --- | --- | --- |
| **init** | Writes a new alibi file with no alibis. | create, new, scaffold |
| **add** | Writes an alibi for a match, after four questions. | excuse, allow, approve, suppress |
| **walk** | What add does when no match is named: it takes each unexcused match in turn. | adopt (what a project does with the walk), bulk, batch, import, baseline, wizard |
| **amend** | Changes the answers of one alibi. | edit, update, change, replace |
| **remove** | Takes alibis out of an alibi file. | delete, drop, forget, strip |
| **list** | Prints alibis for a person to read. The word also means what it prints. | report (what a check prints), dump, inventory |

## The command line

| Word | Meaning | Avoid |
| --- | --- | --- |
| **command line** | All the words of one run of `alibi`. | invocation, call, command (only its first argument) |
| **command** | The first argument, when it is one of the words Alibi has for what to do, such as `list`. | subcommand, verb |
| **bare command** | A command with nothing after it. | empty command, no-arg command |
| **bare word** | A word before any `--` that has no `.` and no `/`, so it could be the name of a command. Alibi never takes one for an alibi file. | unknown command, stray argument |
| **file word** | An alibi file's name, written so that a shell and Alibi both read it as that file. | quoted name, escaped path |
| **match address** | Where a match starts, as a command line gives it: `PATH:LINE`, or `PATH:LINE:COLUMN` when several matches start on the line. | location, position, place (where a snippet occurs) |
| **ID start** | The first digits of an ID, at least seven, that someone writes to name an alibi. | partial ID, short ID, prefix |
| **ID selection** | The alibis of one alibi file that the ID starts on a command line pick. | filter, query |
| **usage spec** | `alibi.usage.kdl`, which describes Alibi's command line in the format of [usage](https://usage.jdx.dev/spec/). | command-line schema, CLI definition |
| **hint** | The last line after a command line Alibi can't use, which says which help to read. | suggestion, tip, next step |
| **interruption** | Someone ending Alibi with Ctrl-C. | interrupt (Ruby's exception for it), cancel, abort |

## Questions

| Word | Meaning | Avoid |
| --- | --- | --- |
| **question** | What a command asks before it writes. | prompt (it waits for typing at a terminal), field, input |
| **answer** | The text given to a question, from a file, standard input, or an editor. | input, response, reply |
| **next question** | The one unanswered question a command shows, and stops at, when no one can answer in an editor. | prompt, form, all the questions |
| **editor** | The program, named by `$VISUAL` or else `$EDITOR`, in which a person writes an answer. | text editor, prompt |
| **template** | What the editor's file holds when it opens: the old answer, if any, then comment lines with the subject, the question, and how to stop. | form, skeleton |
| **subject** | The match or alibi that a question is about, as the template shows it. | topic, context, header |
| **comment character** | The character that starts each comment line of a template. | marker, delimiter, prefix |

## Writing files

| Word | Meaning | Avoid |
| --- | --- | --- |
| **linking** | Giving a new file its name with a hard link, which never replaces a file. | publish, move into place, atomic rename (a rename replaces a file) |
