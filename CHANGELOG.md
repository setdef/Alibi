# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.6.1] - 2027-01-02

### Changed

- The builds for Linux with musl, such as Alpine, run without the `libgcc` package.

## [0.6.0] - 2027-01-01

### Added

- A [KDL Schema](https://github.com/kdl-org/kdl/blob/main/SCHEMA-SPEC.md) of the alibi file format,
  `schemas/alibi-file.kdl-schema.kdl`, for tools that read alibi files without running Alibi.

### Changed

- **Breaking:** Alibi chooses the files it checks by each alibi file's glob alone, and no longer needs git. It reads the
  files on disk, including those that git ignores and those in submodules and other repositories inside the project, so
  narrow a glob that reaches build output. An alibi goes stale if git's name for its file differs from the name on disk,
  as it can in letter case on macOS and Windows: remove that alibi, and add it again. Every path starts at the
  folder where you run Alibi, so run it at the top of the project. A check, `alibi init`, `alibi add`, and
  `alibi remove --stale` refuse an alibi file outside that folder.
- **Breaking:** Alibi skips `.git/` and `node_modules/` at any depth, and `vendor/`, `tmp/`, and `target/` at the
  project root. To check the files in one, spell its name in the glob, as in `vendor/our_gem/**/*.rb`.
- **Breaking:** A glob with a `**` that isn't a whole name with a `/` after it is an error in a command that reads the
  project. Such a glob can leave out files in deeper folders, as `lib/**` and `lib/**.rb` did. No command changes a
  glob: write a new alibi file with `alibi init` and `--files=lib/**/*`, and add its alibis again. `alibi list`
  still prints the old ones.
- **Breaking:** In a command that reads the project, a glob's braces may stand for at most 1000 alternatives, and a glob
  may hold at most 100 `{`.
- **Breaking:** Alibi runs on Ruby 4.1.0, and accepts some patterns that it refused, such as `^(?!\s*#).*TODO`, because
  this Ruby can match them in linear time. The message about a pattern that it refuses no longer lists nested
  quantifiers, or a quantifier followed by more of the pattern inside a lookahead, among the common causes.
- **Breaking:** The macOS build needs macOS 26 or later, where 0.5.3 needed macOS 14.
- The build for x86-64 Linux with glibc runs on glibc 2.28 or later, such as Debian 10's, where 0.5.3 needed glibc 2.38.
- **Breaking:** The build for ARM64 Linux with glibc is for glibc 2.39 or later, where 0.5.3's was for 2.38 or later.
  The Windows build is for Windows 11 or later.
- **Breaking:** The help of `alibi add`, `amend`, `init`, `list`, and `remove` links to the command-line reference.

### Fixed

- **Breaking:** When `alibi init`, `alibi add`, or `alibi remove --stale` can't read a folder of the project, or
  `alibi add` or `alibi remove --stale` can't read a file, it says so in one line, with exit status 2, where it ended
  with a backtrace.
- **Breaking:** Alibi checks a project with a non-ASCII folder name when `LC_ALL` is `C` or `POSIX`, where it ended with
  a backtrace.
- **Breaking:** A folder that Alibi can't read, and that the glob doesn't reach, no longer stops a check outside a git
  repository.
- **Breaking:** On Windows, Alibi checks a project outside a git repository that you reach through a symlink or a
  junction, where every glob matched no file.

## [0.5.3] - 2026-12-05

### Added

- Builds for Linux with musl, such as Alpine, on x86-64 and ARM64: each release has `alibi-x86_64-linux-musl.tar.gz` and
  `alibi-aarch64-linux-musl.tar.gz`, as 0.3.0 had. The README gives the `mise` recipe for them.

## [0.5.2] - 2026-12-05

### Changed

- The messages that show a command line with a glob or a pattern in it now write `--files=GLOB` and `--pattern=REGEX`,
  which works in every shell on Windows. Ruby on Windows expands a wildcard in an argument, whatever the quotes
  around it, unless the word starts with `--`, so `--files GLOB`, with a space, could reach Alibi as the names of
  several files, or as the name of one. The messages are the ones Alibi prints for an alibi file written by hand, for
  an alibi file that doesn't exist, and for an `alibi init` that leaves out `--files` or `--pattern`.
  The examples and the descriptions of `--files` and `--pattern` in `alibi init --help` show the same form. The form
  with a space is still accepted.

## [0.5.1] - 2026-12-05

### Changed

- When an alibi file written by hand has the glob and the pattern of an example in `examples/alibi/`, whatever the
  file is called, the line that refuses it says to run `alibi init FILE.kdl --example NAME`, with that example's name,
  in place of `alibi init FILE.kdl --files GLOB --pattern REGEX`. 0.5.0 gave the second for a copy of an example too.
- The line that refuses an alibi file written by hand says that Alibi reads only an alibi file that it wrote and sealed,
  where 0.5.0 said that the file was written by hand, which Alibi no longer reads.
- A walk of `alibi add FILE.kdl` checks the project once for each alibi it writes, where 0.5.0 checked it twice, so it
  waits less on a project whose check is slow. When someone changes the alibi file between two alibis of a walk, the
  walk refuses at the next write, with `FILE changed since Alibi read it, so nothing was written: run the command again`,
  and the alibis written before stay, where 0.5.0 read the changed file and went on with it.

### Fixed

- `alibi --version=1 --help` prints the version first and then how to use Alibi, as `alibi --version --help` does.
  0.5.0 printed how to use Alibi alone.

## [0.5.0] - 2026-12-05

### Added

- `alibi amend FILE.kdl ID` asks the four questions of one alibi in an alibi file that `alibi init` wrote again, and
  writes the answers in its place, whole, sealed, and says which alibi it amended, by its ID, which answers changed, and
  the command that checks the alibi file. Each answer comes from the file given to `--tried-file`, `--evidence-file`,
  `--unfixable-file`, or `--reason-file`, `-` for standard input, or, at a terminal, from the editor, which starts with
  the old answer. With no terminal, or with `--no-input`, an answer that no flag gives stays as it was. The alibi keeps
  its ID, since its path, snippet, and occurrence stay. The editor's file of each question shows the alibi as
  `alibi ID PATH`, above the question. The editor's file marks its comment lines with `#`, or, when a line of the old
  answer starts with `#`, with the first of `; @ ! $ % ^ & | :` that starts no line of it, so that no line of an old
  answer is dropped, as git does with `core.commentChar=auto`. It reads no project, so it needs no `git`. It refuses,
  with exit status 2 and nothing written, an alibi file that is missing, written by hand, or not valid, a command line
  with no ID, an ID that picks no alibi, or several, or that several alibis share, an answer with nothing in it, answers
  that are all as they were, and a reason that another alibi has.
- `alibi add FILE.kdl`, with no match address, goes through each match of an alibi file that `alibi init` wrote that has
  no alibi, in the order the check prints them, when standard input is a terminal. For each match it shows
  `PATH:LINE: TEXT` and how many matches are left, asks the four questions of `alibi add` in the editor, and writes the
  alibi as soon as its four answers are in, so Ctrl-C keeps the alibis already written. An answer with nothing in it
  writes nothing for that match, says the match is left for a fix of the code, and goes on to the next. At the end it
  says how many alibis it wrote and how many matches it left, and the command that checks the alibi file. With no
  terminal, or with `--no-input`, it asks nothing and writes nothing, and exits with 2 with the command line of
  `alibi add` for the first match with no alibi and how many there are. An editor that ends with a status other than 0,
  such as `:cq` in vim, ends the walk with exit status 2 and says that nothing was written for that match, and how many
  alibis the walk had added before it, which stay in the alibi file. An alibi file with no match that lacks an alibi
  gets a line that says so and exit status 0, with or without a terminal. `--tried-file`, `--evidence-file`,
  `--unfixable-file`, and `--reason-file` with no match address are an error, since one file of answers is for one
  match. The editor's file of each question shows the match, as for `alibi add FILE.kdl PATH:LINE` below. Before this,
  `alibi add FILE.kdl` was an error that asked for a match address.

### Changed

- The file that the editor opens for a question of `alibi add FILE.kdl PATH:LINE` shows the match as the check prints
  it, `PATH:LINE: TEXT`, in a comment line above the question, so that the match stays in view when the editor fills
  the screen. Alibi drops the line from the answer, as it drops the question. It shows a control character from a
  project file as an escape such as `\x1B`, so that no text of a project file can end the comment line or become part
  of the answer. 0.4.17 showed the question alone.
- **Breaking:** An alibi file with no `format` node, which someone wrote by hand, is an error with exit status 2 for a
  check, for `alibi list`, and for `alibi add`, `alibi amend`, and `alibi remove`. Its line says the alibi file was
  written by hand, which Alibi no longer reads, and gives the two command lines that create it anew, with the alibi
  file's name as you gave it: `alibi init FILE.kdl --files GLOB --pattern REGEX`, with the glob and the pattern of the
  old file, after you move it aside, and `alibi add FILE.kdl`, which walks each match that has no alibi. 0.4.16 read such
  a file, with no seal and no `id`, and its alibis, which had a `reason` and none of the other three answers. Alibi
  files that Alibi wrote, in format 1, are read as before. The alibi files in `examples/alibi/` are still written by
  hand, so a copy of one in `.config/alibi/` is an error too: start from one with
  `alibi init FILE.kdl --example NAME`.
- The line of a failed check about a stale alibi says
  `matches nothing: run alibi remove FILE.kdl ID, and, if its match is still there, alibi add FILE.kdl PATH:LINE for it`,
  with the alibi file's name as you gave it and the alibi's ID, where 0.4.16 said
  `matches nothing: remove it, or bring its path and snippet up to date`. Nobody can bring the snippet of an alibi in
  an alibi file that `alibi init` wrote up to date, since an edit by hand breaks its seal.
- `--help` anywhere on a command line prints how to use the command that the command line starts with, or Alibi, and
  exits with 0, whatever else is on it: an alibi file, other options, or a mistake such as an unknown option or an
  option with no value. `alibi add todo.kdl lib/invoice.rb:2 --help`, `alibi list a.kdl --help`, and
  `alibi todo.kdl --help` printed ``alibi: Invalid flag `FILE`: conflicts with --help`` and exited with 2 in 0.4.17,
  and `alibi add todo.kdl --bogus --help` printed the fault for `--bogus`. A word after `--` is still a file, and
  `--version` beside an alibi file without `--help` is still an error.

### Fixed

- `alibi init --help --files a --files b`, and `alibi add --help --tried-file a --tried-file b`, print how to use the
  command and exit with 0, as `alibi list --id ID --help` does, where they said the flag was given 2 times and exited
  with 2. A command line with a flag given twice and no `--help` is as it was.

## [0.4.18] - 2026-12-05

### Added

- `alibi amend FILE.kdl ID` asks the four questions of one alibi in an alibi file that `alibi init` wrote again, and
  writes the answers in its place, whole, sealed, and says which alibi it amended, by its ID, which answers changed, and
  the command that checks the alibi file. Each answer comes from the file given to `--tried-file`, `--evidence-file`,
  `--unfixable-file`, or `--reason-file`, `-` for standard input, or, at a terminal, from the editor, which starts with
  the old answer. With no terminal, or with `--no-input`, an answer that no flag gives stays as it was. The alibi keeps
  its ID, since its path, snippet, and occurrence stay. It reads no project, so it needs no `git`. It refuses, with
  exit status 2 and nothing written, an alibi file that is missing, written by hand, or not valid, a command line
  with no ID, an ID that picks no alibi, or several, or that several alibis share, an answer with nothing in it, answers
  that are all as they were, and a reason that another alibi has.
- `alibi add FILE.kdl`, with no match address, goes through each match of an alibi file that `alibi init` wrote that has
  no alibi, in the order the check prints them, when standard input is a terminal. For each match it shows
  `PATH:LINE: TEXT` and how many matches are left, asks the four questions of `alibi add` in the editor, and writes the
  alibi as soon as its four answers are in, so Ctrl-C keeps the alibis already written. An answer with nothing in it
  writes nothing for that match, says the match is left for a fix of the code, and goes on to the next. At the end it
  says how many alibis it wrote and how many matches it left, and the command that checks the alibi file. With no
  terminal, or with `--no-input`, it asks nothing and writes nothing, and exits with 2 with the command line of
  `alibi add` for the first match with no alibi and how many there are. An alibi file with no match that lacks an alibi
  gets a line that says so and exit status 0, with or without a terminal. `--tried-file`, `--evidence-file`,
  `--unfixable-file`, and `--reason-file` with no match address are an error, since one file of answers is for one
  match. Before this, `alibi add FILE.kdl` was an error that asked for a match address.
- `alibi remove FILE.kdl ID ...` takes the alibis whose IDs it is given out of an alibi file that `alibi init` wrote,
  writes the alibi file whole, sealed, and says which alibis it removed, by their IDs, and the command that checks the
  alibi file. An ID is an ID start, as `alibi list --id` takes it: seven to 64 hexadecimal digits that an alibi's ID
  starts with. It asks no question and reads no project, so it needs no `git`. It refuses, with exit status 2 and
  nothing written, an alibi file that is missing, written by hand, or not valid, a command line with no ID, and any ID
  that picks no alibi, or several, or isn't seven to 64 hexadecimal digits, with a line for each, in the words of
  `alibi list --id`. Alibis with the same path, snippet, and occurrence share an ID, and `alibi remove` takes out
  every one that has it, and says so.
- `alibi remove FILE.kdl --stale` takes out every alibi of an alibi file that `alibi init` wrote that matches nothing, the
  ones a check calls stale: its snippet occurs nowhere in its file, or the glob doesn't match its file. It finds them
  by checking the alibi file against its project, as `alibi FILE.kdl` does, so it needs `git`. It says which alibis it
  removed, by their IDs, and refuses, with exit status 2 and nothing written, an alibi file with no stale alibi, and a
  command line that has both `--stale` and an ID, or neither.

### Changed

- The line of a failed check about a stale alibi, in an alibi file that `alibi init` wrote, says
  `matches nothing: run alibi remove FILE.kdl ID, and, if its match is still there, alibi add FILE.kdl PATH:LINE for it`,
  with the alibi file's name as you gave it and the alibi's ID, where 0.4.16 said
  `matches nothing: remove it, or bring its path and snippet up to date`. Nobody can bring the snippet of an alibi in
  such a file up to date, since an edit by hand breaks its seal. For an alibi file written by hand, the line is as it
  was.
- When `alibi add` finds its alibi file changed since it read it, it writes
  `alibi: todo.kdl changed since Alibi read it, so nothing was written: run the command again`, where 0.4.16 said it
  changed `while the questions were asked`. The exit status, 2, and the refusal to write anything are as in 0.4.16.

### Fixed

- `alibi add` refuses a match that ends on a blank line that no line of text follows, such as a match of a pattern for
  two line breaks at the end of a file, before it asks its first question, and says that no alibi can excuse it. 0.4.16
  asked all four questions, and then failed with a request to report a fault. A match that ends on a blank line with
  text after it gets a snippet that runs on to that text, where 0.4.16 failed the same way.
- The command line that `alibi add` shows with each question after the first has `PATH` where an answer came from
  standard input, as `--tried-file PATH`. 0.4.16 wrote `--tried-file -`, which gave the next run no answer, since
  standard input is read once, and stopped it with a message to fix the code.
- `alibi add` writes the alibi into the file that a symlink links to, and leaves the symlink as it is. 0.4.16 replaced
  the symlink with a copy of the alibi file that held the new alibi, and left the file it linked to as it was.
- `alibi init --help --files a --files b`, and `alibi add --help --tried-file a --tried-file b`, print how to use the
  command and exit with 0, as `alibi list --id ID --help` does, where they said the flag was given 2 times and exited
  with 2. `--help` beside an alibi file is still an error, and a command line with a flag given twice and no `--help`
  is as it was.

## [0.4.17] - 2026-12-05

### Changed

- The first line of a failed check, for an alibi file that `alibi init` wrote, ends with
  `fix the code, or run alibi add FILE.kdl PATH:LINE for each match with no alibi`, with the alibi file's name as you
  gave it, when a match has no alibi. 0.4.15 said to write an alibi, which an edit by hand to such a file can't do,
  since it breaks the seal. For an alibi file written by hand, which `alibi add` refuses, the line still says
  `fix the code, or write an alibi for each match with no alibi`. The line for each match is still `PATH:LINE: TEXT`.

## [0.4.16] - 2026-12-05

### Changed

- When the command line of `alibi init` has `--files`, `--pattern`, `--example`, or `--about-file` more than once,
  Alibi writes `alibi: --files was given 2 times: give it once`, which names the flag and says how many times it was
  given, where 0.4.14 wrote `alibi: Variadic flag --files accepts at most 1 value(s), got 2`. The hint, exit status 2,
  and the refusal to write anything are as in 0.4.14.

## [0.4.15] - 2026-12-05

### Added

- `alibi add FILE.kdl PATH:LINE` writes an alibi for one match into an alibi file that `alibi init` wrote, and says which
  alibi it added, by its ID, and the command that checks it. `PATH:LINE` is the start of the line that the check prints
  for the match, and `PATH:LINE:COLUMN` picks one of several matches that start on that line. Before it writes, it asks
  four questions, one at a time: what was tried, to fix the code instead (`tried`), the evidence (`evidence`), why a
  fix is impossible (`unfixable`), and the reason (`reason`), and keeps each answer in the alibi. Each answer comes from
  the file given to `--tried-file`, `--evidence-file`, `--unfixable-file`, or `--reason-file`, `-` for standard input,
  or from the editor at a terminal. A run with no answer to a question shows that question, the command line to
  run with its flag, and how to stop, and exits with 2. An answer with nothing in it stops the command. `alibi add`
  chooses the snippet, the fewest lines around the match that occur once in its file, and the occurrence when they
  hold other matches. It refuses, with exit status 2 and nothing written, an alibi file that is missing or written by
  hand, a match address where no match starts, or several, or one that an alibi excuses already, and an alibi file that
  changed while the questions were asked.

### Changed

- `alibi init` refuses a `--files`, `--pattern`, `--example`, or `--about-file` that the command line gives twice, as a
  command line it can't use: it writes `alibi: --files was given 2 times: give it once`, naming the flag and how many
  times the command line gave it, then the hint, exits with 2, and writes nothing. 0.4.12 kept the last and ignored the
  first without a word.

## [0.4.14] - 2026-12-05

### Changed

- `alibi init` refuses a `--files`, `--pattern`, `--example`, or `--about-file` that the command line gives twice, as a
  command line it can't use: it writes `alibi: Variadic flag --files accepts at most 1 value(s), got 2`, naming the
  flag, then the hint, exits with 2, and writes nothing. 0.4.12 kept the last and ignored the first without a word.
- A bare `alibi init`, with no argument at all, prints the help page of `init` on standard error, as `alibi init --help`
  prints it on standard output, and exits with 2, where 0.4.12 wrote a line for each thing the command line leaves out,
  then the hint. Any other `alibi init` command line that is incomplete still gets those lines and the hint.

## [0.4.13] - 2026-12-05

### Fixed

- `alibi init` never replaces a file. 0.4.12 checked that the alibi file didn't exist, and then replaced whatever stood at
  its name when it finished writing, so a file that appeared in between was lost. Now the system refuses a name that is
  taken, at the step that gives the alibi file its name, and `alibi init` says the file exists already and leaves it as
  it is. On a file system that has no hard links, it still checks once more and then replaces, so a file that appears in
  that instant is lost there.

## [0.4.12] - 2026-12-05

### Fixed

- `alibi init` takes a name that starts with a tilde as a file of that name, as a check does. 0.4.11 read `~/x.kdl` as
  a file in the home folder, where the command it prints to check the file reads `./~/x.kdl`, and ended with a Ruby
  backtrace for `~x.kdl` when no user has that name.
- `alibi init` writes an alibi file whose name is 242 to 255 characters long. 0.4.11 gave its temporary file a name
  that held the file's name, so the system refused it as too long, and the command ended with an error.

## [0.4.11] - 2026-12-05

### Added

- `alibi init FILE.kdl --files GLOB --pattern REGEX` writes a new alibi file in format 1, sealed, with that glob and
  pattern, an `about`, and no alibis, and prints which alibi file it wrote and the command that checks it. The `about`
  says what the alibi file bans and why, and comes from the file that `--about-file PATH` names (`-` for standard
  input) or, when standard input is a terminal, from the editor that `$VISUAL` or `$EDITOR` names. `--no-input` opens
  no editor, and without a terminal or `--about-file` the command is an error that names the flag. Before it asks, it
  refuses what a check would refuse in the glob and the pattern, and an alibi file that exists, as an error with exit
  status 2 that writes nothing. It makes the folders above the alibi file, and writes the file whole or not at all.
  No command adds an alibi to such a file yet, and an edit by hand breaks its seal.
- `alibi init FILE.kdl --example NAME` starts from one of the alibi files in `examples/alibi/`, named without `.kdl`:
  its glob, its pattern, and an `about` taken from its opening comment, with the comment markers off. It asks no
  question. `--files GLOB` replaces the example's glob. `--example` conflicts with `--pattern` and `--about-file`, and
  an example that doesn't exist is an error that lists the names there are.

## [0.4.10] - 2026-12-05

### Changed

- `alibi list --help` shows an example of `--id`, as `alibi --help` does.

### Fixed

- An alibi file whose name starts with a tilde, such as `alibi ~x.kdl`, is a file of that name. Alibi read `~x` as the
  home folder of a user, and ended with a Ruby backtrace when no such user exists. A file of that name that is missing
  is now the usual error for a missing alibi file.

## [0.4.9] - 2026-12-05

### Fixed

- `alibi list --id ID --help` prints how to use `alibi list` and exits with 0. It was an error that said `--id` needs
  an alibi file, though `--help` on the end of a command line shows help.
- On Windows, the command that a line about an alibi ends with, `alibi list FILE.kdl --id ID`, runs in PowerShell and
  cmd.exe when the alibi file's name holds a space, a parenthesis, or an ampersand. Alibi wrote a backslash before
  each such character, which a POSIX shell reads and PowerShell does not. A name that holds anything but letters,
  digits, and `_ - . : + /` is now in double quotes, which PowerShell, cmd.exe, and bash read as one word.

## [0.4.8] - 2026-12-05

### Added

- The check reads an alibi file in format 1, which no Alibi command writes yet. Such a file opens with a comment and
  `format 1`, has an `about` that says what it bans and why, gives each alibi an `id` and four answers, `tried`,
  `evidence`, `unfixable`, and `reason`, and ends with a seal. Alibi reaches its verdict on it as on any alibi file.
  It is an error, with exit status 2, when its seal doesn't match the text above it, isn't its last line, or is
  missing, which means something other than Alibi changed the file, when an `id` isn't its alibi's ID, and when an
  `about` or any of an alibi's four answers is blank once whitespace is trimmed. A file in a newer format is an error
  that says the Alibi that wrote it reads it. An alibi file with no `format` node is read as before.

## [0.4.7] - 2026-12-05

### Added

- The check reads an alibi file in format 1, which no Alibi command writes yet. Such a file opens with a comment and
  `format 1`, has an `about` that says what it bans and why, gives each alibi an `id` and four answers, `tried`,
  `evidence`, `unfixable`, and `reason`, and ends with a seal. Alibi reaches its verdict on it as on any alibi file.
  It is an error, with exit status 2, when its seal doesn't match the text above it, isn't its last line, or is
  missing, which means something other than Alibi changed the file, and when an `id` isn't its alibi's ID. A file in
  a newer format is an error that says the Alibi that wrote it reads it. An alibi file with no `format` node is read
  as before.
- `alibi list` shows the four answers of an alibi in format 1, in that order, after its snippet, each after a line
  with its name, such as `tried:`.

### Changed

- A line about one alibi that excuses no match ends with the command that lists it,
  `; to see it, run alibi list FILE.kdl --id ID`, with the alibi file's name as you gave it and the digits of the ID
  that the line shows. The line for a match is still `PATH:LINE: TEXT`.

## [0.4.6] - 2026-12-05

### Added

- `alibi list FILE.kdl --id ID` prints only the alibi whose ID starts with `ID`, as `alibi list` prints it, with no line
  for the alibi file's name. An ID is seven to 64 hexadecimal digits. Give `--id` again for more alibis of the same
  alibi file: they come in the order the file lists them, each once. `--id` needs exactly one alibi file. An ID that
  starts no alibi's ID, or the IDs of several alibis, is an error with exit status 2 that says so, and the alibis that
  the other IDs pick are still listed.

## [0.4.5] - 2026-12-04

### Changed

- A command line with several faults prints a line on standard error for each fault, each starting with `alibi:`, where
  0.4.4 printed them as one line with `\x0A` between them. `alibi list a.kdl --help` prints its one fault once.
  The exit status is still 2.
- A command line that Alibi can't use ends with a line that says which help to run:
  `alibi: run alibi --help to see how to use Alibi`, or `alibi: run alibi list --help to see how to use alibi list`
  when the first argument is `list`. An error in an alibi file has no such line.
- `alibi --help` and `alibi list --help` end with where to report a problem (the issues page), where the documentation
  is on the web (the README, and for `alibi list --help` its section on listing), and where the source is.
  `alibi --help` also lists its exit statuses, 0, 1, and 2, after its examples.
- Ctrl-C ends Alibi with one line on standard error, `alibi: interrupted`, and exit status 130, where it printed Ruby's
  backtrace for the interrupt. Alibi only reads, so it leaves nothing to clean up. `alibi --help` lists 130 with the
  other statuses. On Linux and macOS, Alibi ends by SIGINT after it writes the line, which a shell shows as status 130
  and acts on, so a `for` loop or an `&&` chain stops. On Windows, Alibi exits with status 130.

## [0.4.4] - 2026-12-04

### Added

- `alibi list --help` prints how to use `alibi list` and exits with 0. It was an error. `alibi list a.kdl --help`,
  `alibi list --version`, and `alibi list -h` are still errors.

## [0.4.3] - 2026-12-04

### Changed

- `alibi --help` prints the help that usage renders from Alibi's usage spec, `alibi.usage.kdl`, in plain text: what
  Alibi is for, its usage, the `list` command, the alibi files it takes, its flags, and examples. It replaces the two
  usage lines.
- A command line that Alibi can't use gets a message from usage, still on one line on standard error, starting with
  `alibi:`, with exit status 2. `alibi --bogus` prints ``alibi: Invalid flag `--bogus`: no such flag`` where it
  printed `alibi: invalid option: --bogus`, and `alibi --help todos.kdl` prints
  ``alibi: Invalid flag `FILE`: conflicts with --help`` where it printed
  `alibi: --version and --help take no command or alibi file`.
- `--help=VALUE` and `--version=VALUE` are no longer errors: usage reads each as the flag and drops the value.

## [0.4.2] - 2026-12-04

### Added

- `alibi list [FILE.kdl ...]` prints every alibi in the alibi files it is given, or in each `*.kdl` file directly in
  `.config/alibi/` when it is given none: a line `alibi ID PATH`, then the alibi's snippet and its reason, indented.
  It reads only the alibi files, so it needs no `git` and no project, and it exits with 2 when an alibi file can't be
  read or isn't valid, after listing the others. `list` is a command only as the first argument.

### Changed

- `alibi --help` prints two lines, with the usage of `alibi list` after the usage of the check.

## [0.4.1] - 2026-12-04

### Fixed

- An alibi file with a `/*` comment that is never closed is an error at once, with a message such as
  `Expected closing of multi-line comment (1:1)`. 0.4.0 gave up after 5 seconds and said that reading the alibi file as
  KDL took longer than that. Alibi no longer sets a time limit on reading an alibi file: it reads alibi files with
  [ferro-kdl](https://github.com/setdef/Ferro) in place of the kdl gem, and ferro-kdl ends such a comment with an error.
- An alibi file may have a space or a comment after the `}` that closes an `alibi` node, on the same line, as KDL 2
  allows. 0.4.0 refused it with `unexpected NEWLINE` and a line and column.
- An alibi file that ends in the middle of a string, after a backslash, is an error that gives the place where the
  string starts, as `Expected quoted string (2:9)`. 0.4.0 said that the text ends in the middle of a string, at the
  place where the text ends.
- The message for a KDL syntax error may differ from 0.4.0's. It is ferro-kdl's message for the first fault in the alibi
  file, then the line and column where that fault starts, in parentheses: `Non-digit character found after the '.' of a
  float (1:5)`. The column counts characters.

## [0.4.0] - 2026-12-04

### Changed

- Every line Alibi prints about an alibi shows the alibi's ID, beside its path and the first line of its snippet, such
  as `lib/invoice.rb: the alibi 0a916d4 for "def total(lines) # rubocop:disable Metrics/AbcSize" matches nothing: ...`,
  so two alibis whose snippets begin with the same line can be told apart. The ID is the first seven hexadecimal
  digits of the SHA-256 digest of the alibi's path, its snippet's lines without their indent, and its occurrence. When
  two alibis in one alibi file share those seven digits, each is shown with as many digits as tell it apart from the
  other. An alibi file doesn't hold the ID, so no alibi file changes.

### Removed

- **Breaking:** Releases have no builds for Linux with musl (`x86_64-linux-musl` and `aarch64-linux-musl`) or for
  Windows on ARM64 (`aarch64-mingw-ucrt`). 0.3.0 is the last release with them. The README no longer has the install
  recipe for musl.

## [0.3.0] - 2026-12-04

### Changed

- **Breaking:** A space or a comment after the `}` that closes an `alibi` node, on the same line, is an error again,
  with the message of the kdl gem, which ends with the line and column, such as `unexpected NEWLINE "\n" (6:7)`.
  Alibi 0.2.1 read such a file, since it carried a patch to the gem's parser. Alibi now calls only the gem's public
  `KDL.parse`: end the line at the `}`, and put a comment on the line before or after it.
- The error for an alibi file with a `/*` comment that is never closed says that reading the alibi file as KDL took
  longer than 5 seconds. It named the line the text ends on in 0.2.1. It is still an error that names the file, and
  never a hang: Alibi no longer patches the kdl gem's tokenizer, and the time limit ends the hang.
- The error for a pattern that Ruby can't match in linear time says that Ruby can't, gives back-references, captures
  inside lookarounds, nested quantifiers, absence operators, and conditionals as common causes instead of the only
  ones, and adds a quantifier inside a lookahead that is followed by more of the pattern, as in `^(?!\s*#).*x`.
  The README says what Alibi accepts: what `Regexp.linear_time?` says, at the Ruby in Alibi's build.

## [0.2.1] - 2026-11-28

### Fixed

- An alibi file with a `/*` comment that is never closed no longer hangs Alibi. It is an error, which names the
  file and the line the text ends on.
- An alibi file that ends in the middle of a string, after a backslash, no longer crashes Alibi with a backtrace.
  It is an error that names the file, the line, and the column.
- An alibi file may have a space or a comment after the `}` that closes an `alibi` node, on the same line, as KDL 2
  allows. Alibi had refused it with `unexpected NEWLINE`.
- An alibi file that takes longer than five seconds to read as KDL is an error that names the file, so a fault in the
  KDL reader that nobody has found yet can't hang Alibi.

## [0.2.0] - 2026-11-28

### Added

- An alibi file may have `alibi` nodes, each excusing one match with the reason it is necessary there. An
  `alibi "PATH"` node has a `snippet`, lines copied from that file that hold the match; a `reason`; and, when the
  snippet holds several matches, an `occurrence` that counts to one of them from 1. An alibi file passes when
  every match has exactly one alibi and every alibi excuses one match. Alibi fails an alibi whose snippet occurs
  nowhere, occurs more than once, or holds no match or the wrong number of them, with a line that says what to do.
- Alibi refuses a blank reason, and two alibis in one alibi file with the same reason once whitespace is
  collapsed.
- When several alibis excuse one match, Alibi's line for that match lists each of them.

### Changed

- **Breaking:** An argument with no `.` and no `/`, such as `alibi unsafe`, is an error that says it isn't an Alibi
  command and that a file of that name is written `./unsafe`. Alibi took it for a file before. An argument with a
  `.` or a `/` is still a file, and so is every argument after `--`. Alibi has no commands yet, and none added later
  will have a `.` or a `/` in its name, so a command line that names a file with either keeps its meaning.
- The first line of a failed alibi file's output ends with what to do about a match that has no alibi: fix the code,
  or write an alibi for each such match. The line for each match stays `PATH:LINE: TEXT`.
- An alibi file that no git working tree holds is no longer an error. Alibi then takes the folder where you run it as
  the project root, and the glob matches every regular file under that folder, found by walking the folders, with
  no `.gitignore` read. Inside a git working tree, nothing changes.

### Fixed

- When `git` isn't on the `PATH`, Alibi writes one line to standard error that says git is needed and how to get it
  onto the `PATH`, and exits with 2. It wrote Ruby's "No such file or directory - git" before. Alibi still doesn't
  walk the folder then, since it can't tell whether a git working tree holds it, and a walk would read the build
  output that git leaves out.

## [0.1.0] - 2026-11-28

### Added

- Each GitHub release carries a build of Alibi for macOS on Apple silicon, Linux with glibc or musl on x86-64 and
  ARM64, and Windows on x64 and ARM64, and `mise` installs it from there. The build includes Ruby, so the
  computer needs none.
- `alibi --version` prints the version of Alibi.
- `alibi --help` prints a usage line.
- `alibi FILE.kdl` checks an alibi file: it runs the file's `pattern`, a Ruby regular expression, over each file
  that its `files` glob matches in the git working tree that holds it, and lists each match as `PATH:LINE: TEXT`.
  The glob matches among the files git tracks and the untracked ones it doesn't ignore. An alibi file passes when
  its pattern matches nothing. `alibi A.kdl B.kdl` checks each one.
- A bare `alibi` checks every `*.kdl` file directly in `.config/alibi/`.
- An alibi file is KDL 2 with one `files` node and one `pattern` node, each with one string. Anything else in it is
  an error, and so is an `alibi` node: this version doesn't read alibis.
- Alibi refuses a pattern that Ruby can't match in linear time, and stops a pattern that runs for more than 2
  seconds over one file.
- Alibi refuses a pattern that can match empty text, such as `a*` or `^`, since it would match at every position
  of every file.
- An alibi file whose glob matches no file in the project is an error, not a pass: its glob most likely has a typo.
- Alibi reads each file as UTF-8, with CRLF line breaks as LF.
- Alibi exits with 0 when every alibi file passes, 1 when one fails, and 2 on an error, which outweighs a failure:
  a command line it can't use, an alibi file that is missing, unreadable, or invalid, a glob that matches no
  file, a pattern it refuses, an alibi file outside a git working tree, a matched file that isn't UTF-8 text, or a
  bare `alibi` with no `*.kdl` file in `.config/alibi/`.

[Unreleased]: https://github.com/setdef/Alibi/compare/v0.6.1...HEAD
[0.6.1]: https://github.com/setdef/Alibi/releases/tag/v0.6.1
[0.6.0]: https://github.com/setdef/Alibi/releases/tag/v0.6.0
[0.5.3]: https://github.com/setdef/Alibi/releases/tag/v0.5.3
[0.5.2]: https://github.com/setdef/Alibi/releases/tag/v0.5.2
[0.5.1]: https://github.com/setdef/Alibi/releases/tag/v0.5.1
[0.5.0]: https://github.com/setdef/Alibi/releases/tag/v0.5.0
[0.4.18]: https://github.com/setdef/Alibi/releases/tag/v0.4.18
[0.4.17]: https://github.com/setdef/Alibi/releases/tag/v0.4.17
[0.4.16]: https://github.com/setdef/Alibi/releases/tag/v0.4.16
[0.4.15]: https://github.com/setdef/Alibi/releases/tag/v0.4.15
[0.4.14]: https://github.com/setdef/Alibi/releases/tag/v0.4.14
[0.4.13]: https://github.com/setdef/Alibi/releases/tag/v0.4.13
[0.4.12]: https://github.com/setdef/Alibi/releases/tag/v0.4.12
[0.4.11]: https://github.com/setdef/Alibi/releases/tag/v0.4.11
[0.4.10]: https://github.com/setdef/Alibi/releases/tag/v0.4.10
[0.4.9]: https://github.com/setdef/Alibi/releases/tag/v0.4.9
[0.4.8]: https://github.com/setdef/Alibi/releases/tag/v0.4.8
[0.4.7]: https://github.com/setdef/Alibi/releases/tag/v0.4.7
[0.4.6]: https://github.com/setdef/Alibi/releases/tag/v0.4.6
[0.4.5]: https://github.com/setdef/Alibi/releases/tag/v0.4.5
[0.4.4]: https://github.com/setdef/Alibi/releases/tag/v0.4.4
[0.4.3]: https://github.com/setdef/Alibi/releases/tag/v0.4.3
[0.4.2]: https://github.com/setdef/Alibi/releases/tag/v0.4.2
[0.4.1]: https://github.com/setdef/Alibi/releases/tag/v0.4.1
[0.4.0]: https://github.com/setdef/Alibi/releases/tag/v0.4.0
[0.3.0]: https://github.com/setdef/Alibi/releases/tag/v0.3.0
[0.2.1]: https://github.com/setdef/Alibi/releases/tag/v0.2.1
[0.2.0]: https://github.com/setdef/Alibi/releases/tag/v0.2.0
[0.1.0]: https://github.com/setdef/Alibi/releases/tag/v0.1.0
