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

**The cost of a check grows with the files, not with the files times the alibis.** Searching a file once for each alibi would multiply the two, which looks like a hang on a large project.

## Choosing the files

The project root is the folder where Alibi runs, and a glob chooses among the files on disk there. Alibi asks git nothing, since two clones of one commit can have different untracked and ignored files, and would get different verdicts. Where an alibi file is kept doesn't decide what it covers either. Checked from a folder below the project, it would cover less than its reader thinks, so Alibi refuses an alibi file outside the folder where it runs.

**The walk enters only the folders a glob can reach,** so a large `node_modules` costs nothing.

## Vetting a pattern

Alibi refuses a pattern that Ruby can't match in linear time, so the Ruby in Alibi's build decides which patterns pass. A new Ruby can change the answer for a pattern, so treat a Ruby upgrade as a change to what Alibi accepts.

## The alibi file

**The seal catches a hand edit, not a forger.** It makes `alibi add` and its questions the ordinary way to get an alibi into the file.

**Nothing seals a file that Alibi didn't write.** A seal says that someone answered four questions for each alibi, so no command seals or imports a file written by hand.

**The layout is made for git.** Each alibi starts at the left edge with a letter, which git takes for the start of a function, so a diff can show the whole alibi. `alibi list` does the same, and serves as a textconv driver.

## Commands that change an alibi file

They all work in one order: refuse everything that can be known, ask the questions, build a new `AlibiFile`, then write it whole. Nobody answers four questions for an alibi that can't be written, and a changed file has to satisfy the same rules as one that was read.

`alibi amend`, and `alibi remove` with IDs, need no project, since neither changes what any remaining alibi excuses.

**Writes are whole, and don't overwrite anyone's work.** A new alibi file never replaces a file, and a changed one never replaces a change that Alibi didn't read.

## Asking questions

No question requires a prompt, and no flag takes an answer as text. Text of several lines is hard to quote for every shell, and other users can read a process's arguments. An answer comes from a file or standard input, then from an editor at a terminal, and otherwise the command stops and names the flag.

The questions are in an order that leads up to `reason`: whoever writes it has already thought through the other three. `alibi add` shows one question at a time. An agent that sees all four fills them in like a form, before `tried` has had a chance to change its mind. For the same reason, `--help` lists the flags but not the questions' text. `alibi amend` skips this, because its alibi has answers already.

## The command line

`alibi.usage.kdl` describes the command line once. Alibi parses with it and prints its help from it, and the reference is generated from it. `Request` holds only the rules the spec can't state.

**A word with no `.` or `/` is never taken for a file.** No command's name will have either character, so adding a command can't change what an existing command line does.

**Every command line Alibi prints can be pasted,** so names go through `FileWord` or `ShellWord`. Globs and patterns are always shown as `"--files=GLOB"` and `"--pattern=REGEX"`: on Windows, Ruby expands a wildcard in an argument whatever the quotes around it, unless the word starts with `--`.

## Public names

What users rely on is the command line and the alibi file. Of the Ruby, code outside `module Alibi` can reach only `Alibi::Program`, which `exe/alibi` runs, and `Alibi::VERSION`, so any other class can change in any release.

Ruby refuses a private constant after `Alibi::` wherever that is written, and accepts its bare name inside the module. So the tests that use the library sit inside `module Alibi` too, as do their helpers.

RBS has no private classes, but it skips a folder whose name starts with `_` when it loads an installed gem's signatures. The signatures of the private classes are therefore in `sig/_internal/`. Steep and RDoc read them there, so they are checked and documented like the rest.

A new public name goes in the hook in `lib/alibi/namespace.rb`, and its signature outside `sig/_internal/`. `PublicNamesTest` fails until its lists have it too.

## Dependencies

Alibi uses only the public API of ferro-kdl and ferro-usage_lib, and leaves their faults to be fixed [in their repository](https://github.com/setdef/Ferro). Their messages reach users, and tests record them, so an upgrade that rewords one fails a test.

## Traps

- **Matches and alibis are hash keys by identity.** Two matches on identical lines are two matches, and two alibis with one ID are two alibis. Giving `Match` or `Alibi` equality by value would merge them without an error.
- **IDs can repeat in one alibi file.** Two alibis with the same path, snippet, and occurrence share an ID that no more digits tell apart. Any command that takes an ID has to decide what that means.
- **Project text can attack a terminal or fake a line.** Print a path, a line of code, or a message that quotes either only through `Escaped`.
- **This project's alibi files contain what they ban.** Their globs, and the `.txt` samples in `test/fixtures/`, keep Alibi from matching its own definitions. Keep Markdown out of a glob whose pattern the documentation quotes.

## What Alibi leaves out on purpose

- **Judging a reason.** Alibi refuses a blank or repeated one. Whether it convinces is for review.
- **Knowing any linter.** A pattern may ban anything, so nothing in the code depends on a tool's syntax.
- **Writing alibis in bulk.** An alibi has to cost something to add.
- **Comparing two versions of an alibi file.** Git does that. A command that paired old alibis with new ones would be guessing, since an ID changes with its snippet.
- **A second output format.** The alibi file is KDL, which programs can read already.
