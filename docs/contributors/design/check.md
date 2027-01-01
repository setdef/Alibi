# Alibi's design

The ideas Alibi is built on, for the people who change it. Its words are the [glossary](../../glossary.md)'s. Each class's contract is in its doc comment in `sig/`.

## Two directions

A check compares matches and alibis both ways: every match needs exactly one alibi, and every alibi has to excuse exactly one match. The second direction is what brings a reason back to a reader. When the code around a match changes, its alibi goes stale, the check fails, and someone has to argue for the match again.

One principle settles most questions about errors: **a check never passes on less than its reader thinks it covered.** So a glob that matches no file is an error, as is a folder Alibi can't read, or a file that isn't UTF-8.

## Core and edges

The classes that decide do no I/O. The engine takes any object that lists paths and gives a file by its path (`_Project`), so it can't tell the files on disk from the ones a test holds in memory.

Whatever depends on the system comes in as a value: the streams, the editor, whether standard input is a terminal, whether this is Windows. Tests can then take every branch on every system, and none has to be skipped.

Objects answer questions and don't expose their fields. Steep checks a method only when a `def` implements it, so `attr_reader`, `Data.define`, and `Struct` would each need an annotation that switches that check off.

## Tying an alibi to its match

**A snippet is whole lines, compared without their indent.** Reindenting code leaves its alibi alone. Any other change to those lines, trailing whitespace included, is a change to the code that the reason was written about.

**Alibi never picks between places.** A snippet that occurs twice excuses neither place, and one that holds several matches excuses none unless the alibi has an occurrence. Otherwise a reason would stretch over a place it wasn't written for.

**An ID is derived, never assigned.** It comes from the path, the snippet, and the occurrence, which together say what the alibi excuses. A counter would clash when two people add alibis at once, and a position in the file would shift with every edit. The reason is left out, since rewording it excuses the same match. The `id` in an alibi file is a copy for `grep`, and Alibi refuses the file when the copy is wrong.

**The cost of a check grows with the files, not with the files times the alibis.** Searching a file once for each alibi would multiply the two, which looks like a hang on a large project. `SnippetIndex` numbers a file's distinct lines and hashes every run of a given length once, so it finds all the snippets of that length in one pass. It holds one file's index at a time. `test/linear_steps.rb` counts steps instead of seconds, so a quadratic loop fails a test on any machine.

**`alibi add` chooses the fewest lines that occur once.** A reviewer reads little, and the alibi goes stale only when those lines change. A fixed margin of context would make alibis stale for edits that have nothing to do with them, and teach people to renew an alibi without reading its reason. The snippet grows after the match before it grows above it, because suppressions such as `@ts-ignore` and Rust's attributes apply to what follows them.

## Choosing the files

The project root is the folder where Alibi runs, and a glob chooses among the files on disk there. Alibi asks git nothing, since two clones of one commit can have different untracked and ignored files, and would get different verdicts. Where an alibi file is kept doesn't decide what it covers either. Checked from a folder below the project, it would cover less than its reader thinks, so Alibi refuses an alibi file outside the folder where it runs.

**Skipped folders hold a tool's output or other people's code.** A name that projects also give to folders of their code, such as `tmp`, is skipped only at the project root. Skipping it everywhere would leave code out of the check without telling anyone.

**The walk enters only the folders a glob can reach,** so a large `node_modules` costs nothing. Where that can't be told, it has to enter, because a wrong guess would leave files out of the check.

**Alibi expands braces itself,** since skipping depends on what each alternative names, and Ruby has no public method for it. The result has to match `File.fnmatch?`. Braces multiply, so without a limit a short glob could hang Alibi.

**Ruby reads most uses of `**` as `*`.** It matches any number of folders only as a whole segment with a `/` after it. Anywhere else, a reader would think the check covers deeper folders than it does, so Alibi refuses it.

**Commands that don't read the project accept faulty braces and `**`.** Nobody can change the glob of an alibi file, so someone with a refused one has to list its alibis to move them to a new file.

## Vetting a pattern

Alibi refuses a pattern unless `Regexp.linear_time?` accepts it. A time limit alone would make the verdict depend on the machine's speed, so the limit on each file is only a backstop. RE2 would give the same guarantee, but it has no lookaround, which the project's own patterns use.

The cost is that the Ruby in Alibi's build decides which patterns pass, and no list of the refused ones is complete. A new Ruby can change the answer for a pattern, so treat a Ruby upgrade as a change to what Alibi accepts.

## The alibi file

**The seal catches a hand edit, not a forger.** It makes `alibi add` and its questions the ordinary way to get an alibi into the file. It has no key, because anyone who can run Alibi would have the key. It covers the file's bytes, not its parsed values, so an edited comment breaks it too, and a later Alibi can change its layout without invalidating old files.

**Nothing seals a file that Alibi didn't write.** A seal says that someone answered four questions for each alibi, so no command seals or imports a file written by hand. The files in `examples/alibi/` are sources for `alibi init`, not alibi files.

**The reader and the writer share one description of the format,** in `Formats`. A node added there is both read and written.

**Alibi writes its own KDL.** ferro-kdl keeps the layout of a document it read, but writes the strings of a node it is given on one line, with escapes. A reviewer would then read every snippet and reason in a diff as one escaped string. `CanonicalForm` writes only what an alibi file needs, and reads its own output back before returning it.

**Other tools read the format from a schema,** `schemas/alibi-file.kdl-schema.kdl`, which Alibi never reads.

**The layout is made for git.** Each alibi starts at the left edge with a letter, which git takes for the start of a function, so a diff can show the whole alibi. `alibi list` does the same, and serves as a textconv driver. It leaves out the name of a lone alibi file, because git gives the driver a temporary file whose name differs on each side of the diff.

## Commands that change an alibi file

They all work in one order: refuse everything that can be known, ask the questions, build a new `AlibiFile`, then write it whole. Nobody answers four questions for an alibi that can't be written, and a changed file has to satisfy the same rules as one that was read.

`alibi add` also checks the project against the new alibi file before writing it. The match has to end up with one alibi, and no other verdict may change; if either fails, Alibi chose a bad snippet. `alibi amend`, and `alibi remove` with IDs, need no project, since neither changes what any remaining alibi excuses.

**Writes are whole, and don't overwrite anyone's work.** The text goes to a temporary file in the same folder.

- `alibi init` names it with a hard link, which the system refuses when the name is taken.
- The other commands read the alibi file again, stop if it changed since they first read it, and rename over it. A change in the instant between is lost.
- Where a file system has no hard links, `alibi init` looks once more and renames. macOS gives `ENOTSUP` for exFAT and FAT32. Nobody has checked what Linux and Windows give for such a file system: if the error isn't in the list in `Linking`, `alibi init` fails and writes nothing.

**A walk is `alibi add` repeated.** It writes each alibi as soon as it is answered, so the alibi file is the only record of progress, and Ctrl-C loses at most one match's answers. The check that approves one alibi also finds the matches left for the next, so a walk checks the project once for each alibi and not twice.

## Asking questions

No question requires a prompt, and no flag takes an answer as text. Text of several lines is hard to quote for every shell, and other users can read a process's arguments. An answer comes from a file or standard input, then from an editor at a terminal, and otherwise the command stops and names the flag.

The questions are in an order that leads up to `reason`: whoever writes it has already thought through the other three. `alibi add` shows one question at a time. An agent that sees all four fills them in like a form, before `tried` has had a chance to change its mind. For the same reason, `--help` lists the flags but not the questions' text. `alibi amend` skips this, because its alibi has answers already.

The editor starts without a shell, so a value of `$VISUAL` can't run a second command. Unlike git, Alibi therefore doesn't expand `~` or `$NAME` in it.

The editor's file marks comment lines with a character that starts no line of the old answer. With a fixed `#`, saving an old answer untouched would drop its Markdown headings, and the new seal would hide the loss.

## The command line

`alibi.usage.kdl` describes the command line once. Alibi parses with it and prints its help from it, and the reference is generated from it. `Request` holds only the rules the spec can't state.

**A word with no `.` or `/` is never taken for a file.** No command's name will have either character, so adding a command can't change what an existing command line does.

**`--help` is read before anything else,** by `HelpAnywhere`. usage-lib would refuse a faulty command line first, which is when someone most needs the help.

**Every command line Alibi prints can be pasted,** so names go through `FileWord` or `ShellWord`. Globs and patterns are always shown as `"--files=GLOB"` and `"--pattern=REGEX"`: on Windows, Ruby expands a wildcard in an argument whatever the quotes around it, unless the word starts with `--`.

**Ctrl-C ends Alibi by SIGINT, not with status 130.** A shell stops a loop only when [the signal ended the child](https://www.cons.org/cracauer/sigint.html). `Interruption` flushes standard output first, since a process that a signal ends writes nothing more. Windows has no such signal, so there Alibi exits with 130.

## Public names

What users rely on is the command line and the alibi file. Of the Ruby, code outside `module Alibi` can reach only `Alibi::Program`, which `exe/alibi` runs, and `Alibi::VERSION`, so any other class can change in any release.

The hook in `lib/alibi/namespace.rb` makes each constant of `Alibi` private as Ruby defines it, so that no class has to remember to. Ruby refuses a private constant after `Alibi::` wherever that is written, and accepts its bare name inside the module. So the tests that use the library sit inside `module Alibi` too, as do their helpers.

RBS has no private classes, but it skips a folder whose name starts with `_` when it loads an installed gem's signatures. The signatures of the private classes are therefore in `sig/_internal/`. Steep and RDoc read them there, so they are checked and documented like the rest.

## Dependencies

Alibi uses only the public API of ferro-kdl and ferro-usage_lib, and leaves their faults to be fixed [in their repository](https://github.com/setdef/Ferro). Their messages reach users, and tests record them, so an upgrade that rewords one fails a test.

## Traps

- **Matches and alibis are hash keys by identity.** Two matches on identical lines are two matches, and two alibis with one ID are two alibis. Giving `Match` or `Alibi` equality by value would merge them without an error.
- **IDs can repeat in one alibi file.** Two alibis with the same path, snippet, and occurrence share an ID that no more digits tell apart. Any command that takes an ID has to decide what that means.
- **Project text can attack a terminal or fake a line.** Print a path, a line of code, or a message that quotes either only through `Escaped`.
- **A usage spec can run commands,** with `mount run=` or `choices run=`. Never use either in `alibi.usage.kdl`.
- **KDL can't hold every text raw.** Some characters are forbidden, and a line of only whitespace reads as empty. `CanonicalForm::Text` falls back to escapes, so a new kind of string needs the same care.
- **This project's alibi files contain what they ban.** Their globs, and the `.txt` samples in `test/fixtures/`, keep Alibi from matching its own definitions. Keep Markdown out of a glob whose pattern the documentation quotes.

## What Alibi leaves out on purpose

- **Judging a reason.** Alibi refuses a blank or repeated one. Whether it convinces is for review.
- **Knowing any linter.** A pattern may ban anything, so nothing in the code depends on a tool's syntax.
- **Writing alibis in bulk.** An alibi has to cost something to add.
- **Confirming a removal.** Fixing the code is what leads there, and version control undoes it.
- **Comparing two versions of an alibi file.** Git does that. A command that paired old alibis with new ones would be guessing, since an ID changes with its snippet.
- **A second output format.** The alibi file is KDL, which programs can read already.
- **Limiting the KDL it parses.** Ruby can't interrupt ferro-kdl's native parser, and a document nested past about 41,000 levels crashes the process. An alibi file belongs to the project of whoever runs Alibi, so the case to handle is a mistake, and ferro-kdl reports those.
