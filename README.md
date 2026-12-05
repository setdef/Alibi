# Alibi

Alibi fails your build when a pattern you ban, such as `# rubocop:disable`, turns up in your project's files.

Every linter, type checker, and compiler lets someone switch a check off at one place in the code, and each such place is easy to miss in review. Alibi puts them on the record. You write an alibi file for each thing you ban: the files it applies to, and a regular expression that finds it. Alibi runs the regular expression over those files and fails on every match. When a match is necessary at its place, you excuse it with an alibi: the lines of the file around the match, and the reason it is needed. An alibi excuses that one match, and stops excusing it when those lines change, so whoever answers for the code reads the reason again. Alibi works on files in any language, has no built-in knowledge of any linter, and takes no plugins, so the same alibi file can ban a suppression comment, a setting in a configuration file, or any other text.

Until Alibi 1.0.0, a minor version (0.X.0) may change what an alibi file may hold, and [`CHANGELOG.md`](CHANGELOG.md) says what changed. [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html) allows this: in a 0.y.z version, "Anything MAY change at any time."

## A first example

In a project's git working tree, `alibi init` writes an alibi file that bans [RuboCop](https://rubocop.org/)'s `disable` and `todo` comments in every Ruby file. Here `why.txt` holds the reason the project bans them, `RuboCop's checks hold everywhere in this project: fix the code instead.`, for whoever reads the alibi file later:

```console
$ alibi init .config/alibi/rubocop-disable-never.kdl --files '**/*.rb' --pattern '#\s*rubocop\s*:\s*(disable|todo)\b' --about-file why.txt
wrote .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

With one such comment in `lib/invoice.rb`, Alibi fails, and prints the name of the alibi file, what to do about the match, and the line with the match:

```console
$ alibi
.config/alibi/rubocop-disable-never.kdl: failed: 1 match in 1 file: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:2:   def total(lines) # rubocop:disable Metrics/AbcSize
```

Once the comment is gone, it passes, and says how many files it checked:

```console
$ alibi
.config/alibi/rubocop-disable-never.kdl: passed: no matches in 1 file
```

When the comment is necessary, keep it, and excuse it with `alibi add`, as the first line says: name the alibi file, and the match as the start of the line the check printed, `lib/invoice.rb:2`. Before it writes the alibi, `alibi add` asks four questions, one at a time: what you tried, to fix the code instead; what shows that the match is necessary; why no change to the code can remove it; and why the match is necessary at its place. Here each answer is in a file:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2 --tried-file tried.txt --evidence-file evidence.txt --unfixable-file unfixable.txt --reason-file reason.txt
added the alibi 0a916d4 for lib/invoice.rb:2:20 to .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
$ alibi
.config/alibi/rubocop-disable-never.kdl: passed: 1 match in 1 file, each with its alibi
```

The alibi holds the line of `lib/invoice.rb` with the match, as its snippet, and the four answers. `0a916d4` is its ID, which Alibi shows in every line it prints about the alibi. [Adding an alibi](#adding-an-alibi) shows how `alibi add` asks each question, and [Alibi files in format 1](#alibi-files-in-format-1) shows the alibi file it wrote. When an answer goes out of date, `alibi amend` changes it, as [Amending an alibi](#amending-an-alibi) shows, and when the code around the alibi changes, `alibi remove` takes the alibi out and `alibi add` writes a new one, as [Removing alibis](#removing-alibis) shows.

## Install

Alibi installs through [mise](https://mise.jdx.dev/) from its [GitHub releases](https://github.com/setdef/Alibi/releases). Each release has a build for each platform, and each build includes Ruby, so your computer needs none. Put this in a project's `mise.toml`, or in `~/.config/mise/config.toml` for every project, and run `mise install`:

```toml
[tools."github:setdef/Alibi"]
version = "latest"
strip_components = 1
bin_path = "."

[tools."github:setdef/Alibi".platforms]
macos-arm64 = { asset_pattern = "alibi-arm64-darwin.tar.gz" }
linux-x64 = { asset_pattern = "alibi-x86_64-linux.tar.gz" }
linux-arm64 = { asset_pattern = "alibi-aarch64-linux.tar.gz" }
windows-x64 = { asset_pattern = "alibi-x64-mingw-ucrt.zip" }
```

`mise exec -- alibi --version` then prints the installed version. With `strip_components` and `bin_path`, mise puts the `alibi` program on your `PATH` and leaves out the Ruby that comes in the build. Without them, mise puts that Ruby first on your `PATH`, ahead of any Ruby you use.

With mise 2026.10.11 and newer, mise's github backend applies a default `minimum_release_age` of 24 hours when it resolves `latest`, so `version = "latest"` installs the newest release that is at least a day old. To install a release sooner, write that release's number in place of `latest`, as in `version = "X.Y.Z"`: mise doesn't filter an exact version.

| Platform | Runs on |
| --- | --- |
| `arm64-darwin` | macOS 14 or newer, on Apple silicon |
| `x86_64-linux`, `aarch64-linux` | Linux with glibc 2.39 or newer, such as Ubuntu 24.04 |
| `x64-mingw-ucrt` | Windows 11, on x64 |

Alibi has no build for Linux with [musl](https://musl.libc.org/), such as [Alpine](https://alpinelinux.org/), or for Windows on ARM64.

Alibi runs `git` to tell whether a folder is in a git working tree and to list the files of one, so it needs `git` on the `PATH`. Without it, Alibi checks nothing: it can't tell whether a git working tree holds an alibi file, and walking the folder instead would read build output that git leaves out. It writes an error that says so, with exit status 2.

## Usage

### Running Alibi

`alibi FILE.kdl` checks one alibi file, and `alibi A.kdl B.kdl` checks each in turn. A bare `alibi` checks every `*.kdl` file directly in `.config/alibi/` of the folder you run it in, in order of name, so a new alibi file there runs without anyone adding it to a command line. Keep one alibi file for each thing you ban, named for what it bans and to what bar, such as `rubocop-disable-never.kdl`.

An argument with a `.` or a `/` in it is an alibi file, and so is every argument after a `--`, which ends the options. An argument with neither, such as `alibi unsafe`, is an error: it isn't an Alibi command, and a file of that name is written `./unsafe` or `-- unsafe`. `add`, `amend`, `init`, `list`, and `remove` are Alibi's commands, and each is a command only as the first argument, as [Writing an alibi file](#writing-an-alibi-file), [Adding an alibi](#adding-an-alibi), [Amending an alibi](#amending-an-alibi), [Listing the alibis](#listing-the-alibis), and [Removing alibis](#removing-alibis) say. No command has a `.` or a `/` in its name, so a command line that names a file with either keeps its meaning when a command is added.

For each alibi file, Alibi prints one line on standard output with the alibi file's name, whether it passed, and how many files it checked. A failure that includes a match with no alibi ends that line with what to do about it, once for all such matches: fix the code, or excuse each match. That is `run alibi add FILE.kdl PATH:LINE`, with the alibi file's name as you gave it, and `PATH:LINE` to copy from the line of the match, as [Adding an alibi](#adding-an-alibi) says. After a failure, it prints a line for each match that has no alibi as `PATH:LINE: TEXT`, with the path from the project root and the whole line where the match starts, then a line for each other failure, which says what is wrong and what to do about it: a match that has several alibis, and an alibi that excuses no match. For an alibi that matches nothing, a stale alibi, the line ends with what to do: `run alibi remove FILE.kdl ID, and, if its match is still there, alibi add FILE.kdl PATH:LINE for it`, with the alibi file's name as you gave it. Each line about an alibi shows its ID, as [How an alibi excuses a match](#how-an-alibi-excuses-a-match) says, except an error about an alibi that Alibi can't read: it has no snippet to work an ID out from, so Alibi writes its path instead. A line about one alibi that excuses no match ends with the command line that lists that alibi, `alibi list FILE.kdl --id ID` with the alibi file's name as you gave it, so that you can paste it and read the alibi with its reason. Alibi prints no color. It shows a control character from a file, other than a tab, as an escape such as `\x1B`, and does the same for each character that changes the order of the text around it or breaks the line: a bidirectional override or isolate, and the line and paragraph separators.

Errors go to standard error, one line each, starting with `alibi:` and the alibi file's name. After an error in one alibi file, Alibi still checks the rest. A command line that Alibi can't use gets a line for each fault in it, then a last line that says which help to run:

```console
$ alibi --bogus
alibi: Invalid flag `--bogus`: no such flag
alibi: run alibi --help to see how to use Alibi
```

For a command line that starts with `add`, `amend`, `init`, `list`, or `remove`, that line names the command, such as `alibi: run alibi init --help to see how to use alibi init`. An error in an alibi file has no such line, and neither has a bare `alibi add`, `alibi amend`, `alibi init`, or `alibi remove`, which gets the help page of its command instead, as [Writing an alibi file](#writing-an-alibi-file), [Adding an alibi](#adding-an-alibi), [Amending an alibi](#amending-an-alibi), and [Removing alibis](#removing-alibis) say.

| Exit status | When |
| --- | --- |
| 0 | Every alibi file passed, or the command line was `--version` or `--help`. |
| 1 | An alibi file failed, and none had an error. |
| 2 | An error: a command line Alibi can't use, such as an unknown option or a word with no `.` or `/` in it; an alibi file that is missing, unreadable, written by hand, or isn't valid, such as one in format 1 that something other than Alibi changed, or one in a newer format; a glob that matches no file; a pattern Alibi refuses; a matched file that isn't UTF-8 text; no `git` on the `PATH`; a bare `alibi` with no `*.kdl` file in `.config/alibi/`; an `alibi init` that has no argument at all, that has no alibi file to write, `--files`, or `--pattern`, that has `--files`, `--pattern`, `--example`, or `--about-file` more than once and no `--help`, whose alibi file exists, or whose about has no text; an `alibi add FILE.kdl PATH:LINE` that writes no alibi, or an `alibi add FILE.kdl` that can't go through the matches, as [Adding an alibi](#adding-an-alibi) and [Adopting Alibi in a project with many matches](#adopting-alibi-in-a-project-with-many-matches) say; an `alibi amend` that writes nothing, as [Amending an alibi](#amending-an-alibi) says; or an `alibi remove` that writes nothing, as [Removing alibis](#removing-alibis) says. |
| 130 | Someone interrupted Alibi with Ctrl-C. Alibi writes `alibi: interrupted` on standard error, with no backtrace, and stops. On Unix, it ends by SIGINT, which a shell shows as 130 and acts on, so a loop or an `&&` chain stops. On Windows, it exits with 130. It leaves nothing half written: a check and a list only read, and `alibi init`, `alibi add`, `alibi amend`, and `alibi remove` remove their temporary file and write no half of an alibi file, and a walk of `alibi add` keeps the alibis it wrote before. |

`--help` anywhere on a command line prints how to use the command that the command line starts with, or how to use Alibi when it starts with none, and exits with 0, whatever else is on it: an alibi file, another option, or a mistake. Add it to the end of a command line that failed, such as `alibi add todo.kdl lib/invoice.rb:2 --tried-file`, to read how to write it. A word after `--` is a file, so it is never `--help`. `--version` beside `--help` prints the version first. `--version` beside an alibi file and no `--help` is an error. `alibi --help` prints how to use Alibi on standard output: what it is for, its usage, the `add`, `amend`, `init`, `list`, and `remove` commands, the alibi files it takes, its options, examples, the exit statuses above, and where to report a problem and read the documentation. `alibi list --help` prints how to use `alibi list`, with an example of `--id`, and ends with the same support lines, with its documentation link to [Listing the alibis](#listing-the-alibis). `alibi init --help` prints how to use `alibi init`, with an example of each way to start an alibi file, and ends with the same support lines, with its documentation link to [Writing an alibi file](#writing-an-alibi-file). `alibi add --help` prints how to use `alibi add`, with the command line to start with, and links to [Adding an alibi](#adding-an-alibi). `alibi amend --help` prints how to use `alibi amend`, with each answer's flag and the command line that changes one answer, and links to [Amending an alibi](#amending-an-alibi). `alibi remove --help` prints how to use `alibi remove`, with the command line that takes out one alibi, and links to [Removing alibis](#removing-alibis). [`docs/reference/cli.md`](docs/reference/cli.md) has the same facts for reading on the web. Alibi has no `-h`, and `alibi help` is an error, as any word with no `.` or `/` is.

### Writing an alibi file

`alibi init` writes a new alibi file, in [format 1](#alibi-files-in-format-1), with no alibis. Give it the name of the alibi file, the glob of the files it applies to, and the pattern it bans. Put the glob and the pattern in quotes, so that your shell leaves them to Alibi:

```console
$ alibi init .config/alibi/rubocop-disable-never.kdl --files '**/*.rb' --pattern '#\s*rubocop\s*:\s*(disable|todo)\b' --about-file why.txt
wrote .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

The `about` says what the alibi file bans, and why the project bans it, for a reader who wasn't there when it was written. Here `why.txt` holds one line, `RuboCop's checks hold everywhere in this project: fix the code instead.` `--about-file PATH` takes the about from a file, and `--about-file -` from standard input. Without that flag, when standard input is a terminal, `alibi init` opens the editor that `$VISUAL`, or else `$EDITOR`, names, with the question in the file. What you write above its comment lines, the lines that start with `#`, is the about when the editor ends. The editor has to wait until you are done, as `code --wait` does. `--no-input` stops Alibi from opening an editor, and with no terminal and no `--about-file`, the command is an error that names the flag. An about with nothing in it stops the command, and nothing is written.

Before it asks for the about, Alibi refuses what a check would refuse, in the check's words, and an alibi file that exists:

- An alibi file that exists is an error, since `alibi init` never replaces one.
- A glob that is absolute, that has a `..` segment, or that matches no file where a check would read files is an error, as the paragraph on the glob says.
- A pattern that can match empty text, that Ruby can't match in linear time, or that isn't a Ruby regular expression is an error, as the paragraph on the pattern says.

```console
$ alibi init .config/alibi/rubocop-disable-never.kdl --files '**/*.rb' --pattern 'x' --about-file why.txt
alibi: .config/alibi/rubocop-disable-never.kdl exists already: Alibi doesn't replace it, so name another file, or delete this one
$ alibi init todo.kdl --files 'src/**/*.ts' --pattern 'x' --about-file why.txt
alibi: the glob "src/**/*.ts" matches no file in the project: check it for a typo, or delete the alibi file
```

A command line with no `--files` or no `--pattern`, and no `--example`, is an error that names the flag, ends with the hint, and writes nothing. So is a command line that has `--files`, `--pattern`, `--example`, or `--about-file` more than once, since Alibi would otherwise keep the last and ignore the first without a word. Two command lines get no line for a fault and no hint. `alibi init todo.kdl --help --files 'lib/**/*.rb' --files 'src/**/*.rb'` prints the help page of `init` and exits with 0, since `--help` anywhere on a command line prints the help of its command. `alibi init` with no argument at all prints the help page that `alibi init --help` prints, on standard error, and exits with 2, since you most likely want to know how to use it. Neither writes anything.

```console
$ alibi init todo.kdl --files 'lib/**/*.rb' --files 'src/**/*.rb' --pattern 'x' --about-file why.txt
alibi: --files was given 2 times: give it once
alibi: run alibi init --help to see how to use alibi init
$ alibi init
Write a new alibi file that bans a pattern, with no alibis

Usage: alibi init [FLAGS] [FILE]
...
```

The command makes the folders above the alibi file, such as `.config/alibi/`, writes the alibi file whole or not at all, so that Ctrl-C or a crash never leaves half of one, and prints one line that says which alibi file it wrote and the command that checks it. The alibi file it wrote here:

```kdl
// Alibi wrote this file. Change it only with alibi init, add, amend, or remove: an edit by hand breaks its seal.
format 1

about #"""
    RuboCop's checks hold everywhere in this project: fix the code instead.
    """#
files "**/*.rb"
pattern #"#\s*rubocop\s*:\s*(disable|todo)\b"#

seal "sha256:15714145678af313ed516f26a375cd940c19ffd5ca5489574c8976979ce77825"
```

With one RuboCop comment in `lib/invoice.rb`, a check of it fails on that match, and says to fix the code or to run `alibi add`:

```console
$ alibi .config/alibi/rubocop-disable-never.kdl
.config/alibi/rubocop-disable-never.kdl: failed: 1 match in 1 file: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:2:   def total(lines) # rubocop:disable Metrics/AbcSize
```

To start from one of the [example alibi files](#example-alibi-files) instead, name it with `--example`, without `.kdl`. Its glob, its pattern, and an about taken from its opening comment come with it, so `alibi init` asks no question:

```console
$ alibi init .config/alibi/rubocop-disable-never.kdl --example rubocop-disable-never
wrote .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

Add `--files GLOB` to replace the example's glob with one that fits your folders, since a glob that matches no file of the project is an error. `--example` takes the place of `--pattern` and `--about-file`, and with either it is an error. An example that doesn't exist is an error that lists the names there are.

An edit by hand breaks the seal of an alibi file that `alibi init` wrote, so `alibi add` writes each alibi in it, as [Adding an alibi](#adding-an-alibi) says.

The glob and the pattern follow these rules.

**The glob** starts from the project root. In a git working tree, that is the top of the tree that holds the alibi file, wherever the alibi file sits in it. Anywhere else, it is the folder where you run `alibi`. `*` matches any part of a name, `**/` matches any number of folders, and braces list alternatives, as in `{lib,test}/**/*.rb`. A `*` also matches a name that starts with a dot. Write `/` between folders on every system. A glob that is absolute, such as `/etc/*` or `C:/src/*`, or that has a `..` segment or a null character, is an error.

Which files the glob can match depends on where the alibi file is:

- **In a git working tree,** Alibi matches the glob against the files git tracks and the files git would track: untracked files that no `.gitignore` lists. A new file counts before anyone stages it, and ignored build output never does.
- **Anywhere else,** Alibi matches the glob against every regular file under the folder where you run `alibi`, in folders of any depth, including dot files and the files in dot folders. It reads no `.gitignore` there, so a glob such as `**/*.rb` also matches build output and installed dependencies under that folder. Write the glob for the folders you mean.

Alibi never follows a symlink, and skips a tracked file that has been deleted. A glob that matches no file is an error, since an alibi file that checks nothing most likely has a mistyped glob.

**The pattern** is a [Ruby regular expression](https://docs.ruby-lang.org/en/master/Regexp.html) that finds what the alibi file bans. Alibi runs it over each file's whole text, so it can span lines. A match on several lines is shown at the line where it starts. A pattern has no flags in the alibi file; write them inline, such as `(?i)` to ignore case or `(?m)` to let `.` match a line break.

Alibi refuses a pattern that can match empty text, such as `a*` or `^`, because it would match at every position of every file; write it so that every match has at least one character. Alibi also refuses a pattern that Ruby can't match in linear time, so no pattern can hang it. Alibi takes the answer of Ruby's `Regexp.linear_time?`, at the Ruby that comes in Alibi's build, so no list here is complete. Back-references, the absence operator, and conditionals always fail it, and so do a capture inside a lookahead and, in some patterns, a quantifier inside another quantifier. Lookahead and lookbehind pass or fail by the same test. A lookahead that holds a quantifier followed by more of the pattern, such as `(?!\s*#)`, can fail it, and the natural pattern for a line that isn't a comment does:

| Pattern | Alibi |
| --- | --- |
| `^(?![ \t]*#).*\buntyped\b` | Refused: Ruby can't match it in linear time. |
| `^[ \t]*+(?!#).*\buntyped\b` | Accepted. |

Both find a line whose first character that isn't a space or a tab is not `#`, and that has `untyped` after it. The second moves the quantifier out of the lookahead and makes it possessive (`*+`), so it takes every blank at the start of the line and the lookahead looks at the character after them. As a backstop, a pattern that runs for more than 2 seconds over one file is an error.

Alibi reads each file as UTF-8 and reads each CRLF line break as LF, so a Windows checkout gets the same verdict as a Linux one. A file the glob matches that isn't valid UTF-8, such as an image, is an error: write the glob so that it matches only text files.

### Adding an alibi

`alibi add` writes an alibi for one match into an alibi file that `alibi init` wrote, as a failed check of such a file says. Name the alibi file, and the match as `PATH:LINE`, the start of the line that the check prints for it, such as `lib/invoice.rb:2` for `lib/invoice.rb:2:   def total(lines) # rubocop:disable Metrics/AbcSize`. When several matches start on that line, add the column where the one you mean starts, as `lib/invoice.rb:2:20`.

Before it writes, `alibi add` asks four questions, one at a time, in this order: what was tried, to fix the code instead (`tried`); what shows that the match is necessary (`evidence`); why no change to the code can remove it (`unfixable`); and the reason the match is necessary at its place (`reason`). Each says how to stop: an answer with nothing in it stops the command, nothing is written, and the line it prints says to fix the code instead.

When standard input is a terminal, `alibi add` opens the editor that `$VISUAL`, or else `$EDITOR`, names, once for each question, with the question in the file, as `alibi init` does for its about. Write the answer on the empty first line. Below it, the file shows the match the alibi is for, as the check prints it, so that the match stays in view when the editor fills the screen, and then the question and how to answer and stop it. Those lines start with `#`, and Alibi drops them from the answer. This is the file for the first question of the alibi in the [first example](#a-first-example):

```text

# lib/invoice.rb:2:   def total(lines) # rubocop:disable Metrics/AbcSize
#
# What did you try, to fix the code so that it no longer matches?
# Name each change you made, and what went wrong with it.
# If you haven't tried one, stop here and try one first.
#
# Write the answer above these lines. Lines that start with # are dropped.
# To stop and write nothing, leave the answer empty.
```

Anywhere else, such as in a script or for an AI agent, each answer comes from the file you give its flag: `--tried-file`, `--evidence-file`, `--unfixable-file`, and `--reason-file`, with `-` for standard input. A run that has no answer to a question shows that question and stops, with exit status 2 and nothing written:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2
alibi: alibi add asks 4 questions before it writes an alibi for lib/invoice.rb:2, one at a time. Question 1 of 4, `tried`, has no answer yet, since standard input isn't a terminal:
alibi:   What did you try, to fix the code so that it no longer matches?
alibi:   Name each change you made, and what went wrong with it.
alibi:   If you haven't tried one, stop here and try one first.
alibi: to answer it, write the answer in a file and run alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2 --tried-file PATH, with - for standard input
alibi: to stop instead, and write nothing: fix the code so that lib/invoice.rb:2 no longer matches, and run alibi .config/alibi/rubocop-disable-never.kdl to check it
```

Write the answer in a file, and run the command line that it shows, with the file in place of `PATH`. An answer that came from standard input shows as `PATH` too, since standard input is read once. That run shows the second question, with a command line that has both flags, and so on until the fourth. `--no-input` never opens an editor, so each question is shown in the same way at a terminal. With an answer to each question, `alibi add` writes the alibi and says which one it added, by its ID and the match address of its match:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2 --tried-file tried.txt --evidence-file evidence.txt --unfixable-file unfixable.txt --reason-file reason.txt
added the alibi 0a916d4 for lib/invoice.rb:2:20 to .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
$ alibi .config/alibi/rubocop-disable-never.kdl
.config/alibi/rubocop-disable-never.kdl: passed: 1 match in 1 file, each with its alibi
```

`alibi add` chooses the snippet: the line of the match, and then one line after it and one before it, in turn, until the lines occur once in the file, as the check compares them. A blank line comes with the line of text past it. The snippet keeps the indent its lines have in the file, so a reviewer reads the code as it is. When the snippet holds other matches, the alibi gets the occurrence that counts to this one. The new alibi goes after the last alibi for the same file, or last when there is none, and the others keep their order. `alibi add` checks the project again with the new alibi before it writes, and writes the alibi file whole, as `alibi init` does. [Alibi files in format 1](#alibi-files-in-format-1) shows an alibi file with the alibi that this run wrote.

Before the first question, `alibi add` refuses, with exit status 2 and nothing written:

- an alibi file that doesn't exist, saying to write it first with `alibi init`;
- an alibi file written by hand, as a check refuses it, saying how to [move it to format 1](#moving-an-alibi-file-written-by-hand-to-format-1);
- an alibi file that isn't valid, such as one that something other than Alibi changed, in the check's words;
- a match address that isn't one, and an `alibi add` with no match address, each with the hint;
- a match that ends on a blank line that no line of text follows, since a snippet ends on a line of text, so no snippet holds it: fix the code instead;
- a line where no match starts, a line where several start and the address has no column, which gives the address of each, and a match that an alibi excuses already, with that alibi:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:3
alibi: no match starts on lib/invoice.rb:3: run alibi .config/alibi/rubocop-disable-never.kdl to see where each match with no alibi starts
$ alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2
alibi: the match at lib/invoice.rb:2 has an alibi already, the alibi 0a916d4 for "def total(lines) # rubocop:disable Metrics/AbcSize" on line 2: run alibi list .config/alibi/rubocop-disable-never.kdl to read it
```

After the questions, it writes nothing when an answer has nothing in it, when the new alibi has the reason of another, since each reason argues for one place, and when the alibi file changed while the questions were asked. A bare `alibi add` prints the help page of `add`, on standard error, and exits with 2. To write an alibi for each match of a project that has many, leave out the match address, as [Adopting Alibi in a project with many matches](#adopting-alibi-in-a-project-with-many-matches) says.

### Amending an alibi

`alibi amend` asks the four questions of one alibi again, and writes the new answers in the alibi's place, in an alibi file that `alibi init` wrote. Name the alibi file and the alibi's ID, as a line about the alibi, or `alibi list`, shows it. Use it when an answer is out of date or incomplete, such as a reason that has stopped saying why the match is necessary. Here the reason of the alibi `a533552` gets the worksheet's number, which `reason2.txt` holds:

```console
$ alibi amend .config/alibi/rubocop-disable-never.kdl a533552 --reason-file reason2.txt
amended the alibi a533552 in .config/alibi/rubocop-disable-never.kdl, changing reason; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
$ alibi list .config/alibi/rubocop-disable-never.kdl --id a533552
alibi a533552 lib/invoice.rb
  def total(lines, rate) # rubocop:disable Metrics/AbcSize
  tried:
  Split `total` into three methods. Each then covers part of two
  worksheet lines, and the auditor's line-by-line check fails.
  evidence:
  Worksheet 7, lines 12 to 31, which the 2026 audit report cites by
  line number.
  unfixable:
  The auditor reads `total` beside the worksheet, so its lines stay
  in the worksheet's order.
  reason:
  `total` follows worksheet 7 of the tax authority line by line, and an
  auditor checks it against that worksheet. Splitting it into methods
  would break the correspondence.
```

The alibi keeps its ID, since `alibi amend` changes no path, snippet, or occurrence, and its place among the other alibis. Each answer comes from the file that its flag names, `--tried-file`, `--evidence-file`, `--unfixable-file`, or `--reason-file`, with `-` for standard input, as for `alibi add`. When standard input is a terminal, `alibi amend` opens the editor that `$VISUAL`, or else `$EDITOR`, names, once for each question that no flag answers. The file starts with the old answer, and the alibi and the question follow it in comment lines: change the answer above them, or leave it as it is to keep it. The comment line for the alibi is the first line that `alibi list` prints for it, `alibi ID PATH`. This is the file for the first question of the alibi `a533552`:

```text
Split `total` into three methods. Each then covers part of two
worksheet lines, and the auditor's line-by-line check fails.
# alibi a533552 lib/invoice.rb
#
# What did you try, to fix the code so that it no longer matches?
# Name each change you made, and what went wrong with it.
# If you haven't tried one, stop here and try one first.
#
# Write the answer above these lines. Lines that start with # are dropped.
# To stop and write nothing, leave the answer empty.
```

The comment lines start with `#`. When a line of the old answer starts with `#`, Alibi marks the comment lines of that file with the first of `; @ ! $ % ^ & | :` that starts no line of the old answer, as git does with `core.commentChar=auto`, and the last comment lines of the file say which character it is, so that Alibi drops no line of your old answer. An old answer with a line that starts with each of those ten characters is an error that says to give the answer in a file. Anywhere else, such as in a script or for an AI agent, an answer that no flag gives stays as it was, and `--no-input` stops Alibi from opening an editor at a terminal too. So a run that gives one flag changes one answer. No question is shown as the next question, as `alibi add` does for a new alibi, since the alibi has its answers already. `alibi amend --help` lists each flag.

An answer with nothing in it stops the command, with nothing written, and says to run `alibi amend` again with an answer, or to take the alibi out with `alibi remove`. Answers that are all as they were change nothing, which is an error too, and nothing is written:

```console
$ alibi amend .config/alibi/rubocop-disable-never.kdl a533552 --reason-file reason2.txt
alibi: no answer of the alibi a533552 changed, so nothing was written: give one of --tried-file, --evidence-file, --unfixable-file, or --reason-file a file with an answer that differs from the one it has, or leave the alibi as it is
```

Before it asks, `alibi amend` refuses, with exit status 2 and nothing written:

- an alibi file that doesn't exist, saying to write it first with `alibi init`;
- an alibi file written by hand, as a check refuses it, and an alibi file that isn't valid, such as one that something other than Alibi changed, in the check's words;
- a command line with no ID, an ID that picks no alibi, or several, or isn't seven to 64 hexadecimal digits, in the words of `alibi list --id`, and an ID that two alibis share, which no command can tell apart: take them out with `alibi remove`, and write the alibi again with `alibi add`.

After the answers, it writes nothing when the new alibi would be one that an alibi file in format 1 can't hold, such as a reason that another alibi has, since each reason argues for one place, and when the alibi file changed after `alibi amend` read it:

```console
$ alibi amend .config/alibi/rubocop-disable-never.kdl a533552 --reason-file tax-reason.txt
alibi: the alibi a533552 for "def total(lines, rate) # rubocop:disable Metrics/AbcSize" in lib/invoice.rb and the alibi ed640cb for "def tax(lines) # rubocop:todo Metrics/MethodLength" in lib/tax.rb share a reason, whitespace aside: give each its own, since a reason argues for one place
```

`alibi amend` reads only the alibi file, as `alibi remove` does by ID, so it runs without `git`. A bare `alibi amend` prints the help page of `amend`, on standard error, and exits with 2.

### Removing alibis

`alibi remove` takes alibis out of an alibi file that `alibi init` wrote. Name the alibi file, then the ID of each alibi to take out, as a line about the alibi, or `alibi list`, shows it, or `--stale` for every alibi that matches nothing. An alibi stops excusing its match when the lines of its snippet change, and Alibi then fails it with a line that says `matches nothing` and what to do. An edit by hand breaks the seal of an alibi file that Alibi wrote, so the line says to run `alibi remove`, and then, if the match is still there, `alibi add` for the match as it is now. Here someone changed `def total(lines)` to `def total(lines, rate)`, after `alibi add` had written the alibi `0a916d4` for the line:

```console
$ alibi
.config/alibi/rubocop-disable-never.kdl: failed: 1 match and 1 alibi in 1 file: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:2:   def total(lines, rate) # rubocop:disable Metrics/AbcSize
lib/invoice.rb: the alibi 0a916d4 for "def total(lines) # rubocop:disable Metrics/AbcSize" matches nothing: run alibi remove .config/alibi/rubocop-disable-never.kdl 0a916d4, and, if its match is still there, alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for it; to see it, run alibi list .config/alibi/rubocop-disable-never.kdl --id 0a916d4
$ alibi remove .config/alibi/rubocop-disable-never.kdl 0a916d4
removed the alibi 0a916d4 from .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
$ alibi
.config/alibi/rubocop-disable-never.kdl: failed: 1 match in 1 file: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:2:   def total(lines, rate) # rubocop:disable Metrics/AbcSize
```

The match has no alibi now, and the first line of the check says what to do about it: fix the code, or run `alibi add` for it, as [Adding an alibi](#adding-an-alibi) says. When the match is still necessary, its new alibi has its own ID:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2 --tried-file tried.txt --evidence-file evidence.txt --unfixable-file unfixable.txt --reason-file reason.txt
added the alibi a533552 for lib/invoice.rb:2:26 to .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
$ alibi
.config/alibi/rubocop-disable-never.kdl: passed: 1 match in 1 file, each with its alibi
```

`alibi remove` asks no question and no confirmation. Fixing the code is what makes an alibi stale, and an alibi that nobody needs any more costs nothing to remove. [`git diff`](#reviewing-what-a-change-did-to-the-alibis) shows each alibi that a change took out of an alibi file in version control, with its reason, and `alibi list FILE.kdl --id ID` prints an alibi before it goes. By ID, it reads only the alibi file, as `alibi list` does, so it runs without `git`.

Give more IDs to take out more alibis of the same alibi file. The command says each by its ID, in the order the alibi file listed them, and writes the alibi file whole:

```console
$ alibi remove .config/alibi/rubocop-disable-never.kdl a533552 ed640cb
removed the alibis a533552 and ed640cb from .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

An ID is an ID start, as `alibi list --id` takes it: seven to 64 hexadecimal digits that the ID of an alibi starts with, in either case. `alibi list` prints each alibi with the digits that tell it apart, so you can read an alibi before you remove it. Where `alibi list` goes on and prints the alibis that the other IDs pick, `alibi remove` writes nothing when any ID is wrong, since someone who typed an ID that picks nothing didn't mean the others alone. It says what is wrong with each ID, in the words of `alibi list --id`, and exits with 2:

```console
$ alibi remove .config/alibi/rubocop-disable-never.kdl a533552 0000000
alibi: .config/alibi/rubocop-disable-never.kdl: no alibi has an ID that starts with 0000000: run alibi list .config/alibi/rubocop-disable-never.kdl to see the ID of each
```

`--stale` takes out every alibi that matches nothing, the alibis whose line says `matches nothing`, without naming each by its ID. It runs the check of the alibi file against the project, as `alibi` does, to find them, so it needs `git`, as a check does. Here someone changed `lib/invoice.rb` to `def total(lines, rate, tax)`, and the alibi `a533552` for the line before no longer matches anything, while the alibi `ed640cb` for `lib/tax.rb` still does:

```console
$ alibi
.config/alibi/rubocop-disable-never.kdl: failed: 1 match and 1 alibi in 2 files: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:2:   def total(lines, rate, tax) # rubocop:disable Metrics/AbcSize
lib/invoice.rb: the alibi a533552 for "def total(lines, rate) # rubocop:disable Metrics/AbcSize" matches nothing: run alibi remove .config/alibi/rubocop-disable-never.kdl a533552, and, if its match is still there, alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for it; to see it, run alibi list .config/alibi/rubocop-disable-never.kdl --id a533552
$ alibi remove .config/alibi/rubocop-disable-never.kdl --stale
removed the stale alibi a533552 from .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

The alibis that a check fails for another reason, such as one whose snippet occurs twice in its file, or holds no match, stay, since each of them has a snippet that occurs in its file, and its line says how to bring it up to date. `--stale` with an ID is an error, since each says which alibis to take out, and so is `--stale` when no alibi is stale:

```console
$ alibi remove .config/alibi/rubocop-disable-never.kdl ed640cb --stale
alibi: alibi remove takes the IDs of the alibis to remove, or --stale, and this command line has both: write alibi remove .config/alibi/rubocop-disable-never.kdl ID, or alibi remove .config/alibi/rubocop-disable-never.kdl --stale
alibi: run alibi remove --help to see how to use alibi remove
$ alibi remove .config/alibi/rubocop-disable-never.kdl --stale
alibi: no alibi in .config/alibi/rubocop-disable-never.kdl is stale, so nothing was removed: run alibi .config/alibi/rubocop-disable-never.kdl to see what the check finds
```

Two alibis with the same path, snippet, and occurrence have the same ID, as [How an alibi excuses a match](#how-an-alibi-excuses-a-match) says, and no check passes with both. `alibi remove` takes out every alibi that has the ID you give, since no ID tells them apart, and says so:

```console
$ alibi remove .config/alibi/rubocop-disable-never.kdl a533552
removed the alibi a533552 (2 alibis share it, so all of them are removed) from .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

Before it writes, `alibi remove` refuses, with exit status 2 and nothing written:

- an alibi file that doesn't exist, saying to write it first with `alibi init`;
- an alibi file written by hand, as a check refuses it, and an alibi file that isn't valid, such as one that something other than Alibi changed, in the check's words;
- a command line with neither an ID nor `--stale`, or with both, and an ID that picks no alibi, or several, or isn't seven to 64 hexadecimal digits;
- with `--stale`, an alibi file that has no stale alibi, one that a check refuses, such as one whose glob matches no file of the project, and a computer with no `git` on the `PATH`.

It writes nothing either when the alibi file changed after `alibi remove` read it. A bare `alibi remove` prints the help page of `remove`, on standard error, and exits with 2.

### Adopting Alibi in a project with many matches

A project that adds an alibi file for something it already does in many places, such as a type checker's `untyped` in a hundred signatures, starts with a hundred matches and no alibi. Each match gets its alibi through `alibi add` and its four questions. Alibi writes no alibi for many matches at once, since an alibi that costs nothing to write excuses a match that nobody thought about.

On a terminal, leave out the match address, and `alibi add` goes through each match that has no alibi, in the order the check prints them. For each match it shows the line the check prints, how many matches are left, and where this one starts, then opens the editor for the four questions, and writes the alibi as soon as the fourth has an answer. The editor's file of each question shows the same line, above the question, as [Adding an alibi](#adding-an-alibi) shows. An answer with nothing in it leaves the match: `alibi add` writes nothing for it, says so, and goes on to the next. In a project where `lib/invoice.rb` has three matches, the walk below answers every question for `total` and `rounded`, and leaves the editor's file empty for the first question of `tax`:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl
lib/invoice.rb:2:   def total(lines) # rubocop:disable Metrics/AbcSize
3 matches left; this one starts at lib/invoice.rb:2:20
added the alibi 0a916d4 for lib/invoice.rb:2:20 to .config/alibi/rubocop-disable-never.kdl
lib/invoice.rb:6:   def tax(lines) # rubocop:todo Metrics/MethodLength
2 matches left; this one starts at lib/invoice.rb:6:18
nothing was written for lib/invoice.rb:6:18: an answer had nothing in it, so the match is left for a fix of the code
lib/invoice.rb:10:   def rounded(lines) # rubocop:disable Metrics/AbcSize
1 match left; this one starts at lib/invoice.rb:10:22
added the alibi e4f4855 for lib/invoice.rb:10:22 to .config/alibi/rubocop-disable-never.kdl
wrote 2 alibis and left 1 match for a fix of the code; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

The match that was left still fails the check. Fix the code, or run the same command line again, which goes through only the matches that have no alibi:

```console
$ alibi
.config/alibi/rubocop-disable-never.kdl: failed: 1 match in 1 file: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:6:   def tax(lines) # rubocop:todo Metrics/MethodLength
```

`alibi add` writes the alibi file whole after each match, so Ctrl-C keeps the alibis already written, leaves none half written, and the next run goes on where Ctrl-C stopped. It checks the project once at the start and once for each alibi it writes, so a project whose check is slow makes the walk wait once for each alibi and not twice. When someone else changes the alibi file while the walk runs, the walk refuses at its next write, and the alibis it wrote before stay. An editor that quits with a status other than 0, such as `:cq` in vim, ends the walk the same way: the alibis written before it stay, and the line it prints says so, with how many there are, as ``alibi: nothing was written for lib/invoice.rb:6:18, since the editor `vim` ended with status 1; .config/alibi/rubocop-disable-never.kdl keeps the 1 alibi that this walk added before it``, with exit status 2. A question that no editor can ask, such as a `$VISUAL` and `$EDITOR` that aren't set, ends the walk too. When no match lacks an alibi, `alibi add` says so, writes nothing, and exits with 0:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl
no match is without an alibi in .config/alibi/rubocop-disable-never.kdl, so nothing was written; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

Without a terminal, or with `--no-input`, there is no editor to answer in, so `alibi add FILE.kdl` asks nothing and writes nothing. It exits with 2, says how many matches have no alibi, and gives the command line of `alibi add` for the first one, so that an AI agent or a script goes one match at a time, with the answer flags that [Adding an alibi](#adding-an-alibi) describes. Once that match has its alibi, the same command line gives the next:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl
alibi: alibi add walks each match with no alibi only at a terminal, and standard input isn't a terminal: .config/alibi/rubocop-disable-never.kdl has 3 matches with no alibi, so add them one at a time, starting with the first: alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2:20
```

A file given to `--tried-file`, `--evidence-file`, `--unfixable-file`, or `--reason-file` holds the answer to one match. With no match address those flags are an error that says to name the match or to give no file of answers, and nothing is written:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl --tried-file tried.txt
alibi: --tried-file can't be used with no match, since a file of answers is for one match: name the match, as alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE, or give no file of answers to walk each match with no alibi
alibi: run alibi add --help to see how to use alibi add
```

### How an alibi excuses a match

An alibi excuses one match, and says why that match is necessary where it is. It has the path of the file that holds the match, a snippet of that file, an occurrence when the snippet holds several matches, and four answers: what was tried to fix the code instead (`tried`), the evidence that the match is necessary (`evidence`), why a fix is impossible (`unfixable`), and the reason (`reason`). `alibi add` chooses the snippet and the occurrence, and writes the alibi with the answers you give it, as [Adding an alibi](#adding-an-alibi) says.

**The path** is the file that holds the match, from the project root. It follows the glob's rules: `/` between folders, and an absolute path, or one with a `..` segment or a null character, is an error. An alibi for a file that the glob doesn't match excuses nothing, so Alibi fails it as an alibi that matches nothing.

**The snippet** is lines of that file. Alibi compares the snippet with the file one line at a time, and ignores each line's leading whitespace on both sides, so reindenting the code doesn't change the verdict. Everything else on a line counts, trailing whitespace included: the snippet `y` doesn't occur in a file whose line is `y # TODO`.

The snippet has to occur exactly once in the file, and the match has to lie inside it: a match is in the snippet when it starts and ends within the snippet's lines. When the snippet includes the code the suppression applies to, such as the line after a `-next-line` comment, the alibi stops excusing the match when that code changes, and whoever changes it reads the reason again.

**The reason** is for a reader who wasn't there when the match was added. Alibi checks two things in a reason. A reason that is blank once whitespace is trimmed is an error. So are two alibis in one alibi file with the same reason once whitespace is collapsed, since each reason has to argue for one place. Alibi checks nothing else, so a reason such as "same as above" passes, and whether a reason holds up is for whoever reviews the change.

**The occurrence** picks one match when the snippet holds several, which happens most often when two matches share a line. It counts the matches in the snippet in the order they start, including those on lines other than the one you mean. Without an occurrence, a snippet that holds several matches excuses none of them. A number below 1, or a value that isn't an integer, is an error, and a number past the matches in the snippet fails the alibi.

An alibi file passes when every match has exactly one alibi and every alibi excuses exactly one match. Otherwise Alibi fails, and prints for each alibi that excuses nothing a line that says why and what to do:

- The snippet occurs nowhere in the file, or the glob doesn't match the file: the alibi matches nothing. Take it out, and write an alibi for the match as it is now. For an alibi file that Alibi wrote, that is [`alibi remove`](#removing-alibis), and then [`alibi add`](#adding-an-alibi).
- The snippet occurs more than once: the alibi is ambiguous, and excuses none of its places. Add lines to the snippet until it occurs once.
- The snippet holds no match, or several and the alibi has no occurrence, or fewer than its occurrence counts to.

When two alibis excuse one match, because their snippets overlap, Alibi prints a line for that match that lists each of them, and one has to go.

**The ID** is how Alibi refers to an alibi it has read in every line it prints about the alibi, beside the first line of the snippet, so two alibis whose snippets begin with the same line can be told apart. In `lib/invoice.rb` here, two methods begin with the same line, so `alibi add` made each snippet longer, until it occurred once, and the two alibis have snippets that begin alike:

```console
$ alibi list
alibi 44fea2a lib/invoice.rb
  def total(lines) # rubocop:disable Metrics/AbcSize
  lines.sum * RATE
  tried:
  Split `total` into three methods, which fails the
  auditor's line-by-line check.
  evidence:
  Worksheet 7, lines 12 to 31, which the 2026 audit report
  cites by line number.
  unfixable:
  The auditor reads `total` beside the worksheet, so its
  lines stay in the worksheet's order.
  reason:
  `total` mirrors the tax authority's worksheet, which an auditor reads.

alibi 75901f5 lib/invoice.rb
  def total(lines) # rubocop:disable Metrics/AbcSize
  lines.sum
  tried:
  Split `total` into three methods, which fails the
  auditor's line-by-line check.
  evidence:
  Worksheet 7, lines 12 to 31, which the 2026 audit report
  cites by line number.
  unfixable:
  The auditor reads `total` beside the worksheet, so its
  lines stay in the worksheet's order.
  reason:
  `total` is the only method that an auditor reads line by line.
```

After someone changes both lines to `def total(lines, rate) # rubocop:disable Metrics/AbcSize`, neither snippet occurs in the file, and each line about an alibi names it by its ID:

```console
$ alibi
.config/alibi/rubocop-disable-never.kdl: failed: 2 matches and 2 alibis in 1 file: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:2:   def total(lines, rate) # rubocop:disable Metrics/AbcSize
lib/invoice.rb:6:   def total(lines, rate) # rubocop:disable Metrics/AbcSize
lib/invoice.rb: the alibi 44fea2a for "def total(lines) # rubocop:disable Metrics/AbcSize" matches nothing: run alibi remove .config/alibi/rubocop-disable-never.kdl 44fea2a, and, if its match is still there, alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for it; to see it, run alibi list .config/alibi/rubocop-disable-never.kdl --id 44fea2a
lib/invoice.rb: the alibi 75901f5 for "def total(lines) # rubocop:disable Metrics/AbcSize" matches nothing: run alibi remove .config/alibi/rubocop-disable-never.kdl 75901f5, and, if its match is still there, alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for it; to see it, run alibi list .config/alibi/rubocop-disable-never.kdl --id 75901f5
```

The ID is the first seven lowercase hexadecimal digits of the SHA-256 digest of the alibi's path, a NUL byte, its snippet's lines without their indent joined with LF, a NUL byte, and its occurrence as a decimal number, which is empty when the alibi has none. Alibi works it out each time, and an alibi file holds a copy of it in each alibi's `id`, so it changes when the path, the snippet, or the occurrence does. When two alibis in one alibi file share their first seven digits, Alibi shows each with as many digits as tell it apart from the other, as Git lengthens a short commit hash. [Listing the alibis](#listing-the-alibis) shows how to read one alibi by its ID.

### Alibi files in format 1

Alibi writes alibi files in format 1 with [`alibi init`](#writing-an-alibi-file), [`alibi add`](#adding-an-alibi), [`alibi amend`](#amending-an-alibi), and [`alibi remove`](#removing-alibis), reads them, and seals them so that an edit by hand shows. Beside the glob, the pattern, and the alibis, an alibi file in format 1 holds:

- a comment that says Alibi wrote the file, and a `format 1` node;
- `about`: what the alibi file bans, and why the project bans it;
- in each alibi, its `id`, and four answers: what was tried, to fix the code instead (`tried`), the evidence that the match is necessary (`evidence`), why a fix is impossible (`unfixable`), and the reason (`reason`);
- a seal on its last line: `sha256:` and a digest of every byte above it.

This alibi file in format 1 has the alibi that `alibi add` wrote in [Adding an alibi](#adding-an-alibi):

```kdl
// Alibi wrote this file. Change it only with alibi init, add, amend, or remove: an edit by hand breaks its seal.
format 1

about #"""
    RuboCop's checks hold everywhere in this project: fix the code instead.
    """#
files "**/*.rb"
pattern #"#\s*rubocop\s*:\s*(disable|todo)\b"#

alibi "lib/invoice.rb" {
    id "0a916d4"
    snippet #"""
          def total(lines) # rubocop:disable Metrics/AbcSize
        """#
    tried #"""
        Split `total` into three methods. Each then covers part of two
        worksheet lines, and the auditor's line-by-line check fails.
        """#
    evidence #"""
        Worksheet 7, lines 12 to 31, which the 2026 audit report cites by
        line number.
        """#
    unfixable #"""
        The auditor reads `total` beside the worksheet, so its lines stay
        in the worksheet's order.
        """#
    reason #"""
        `total` follows the tax authority's worksheet line by line, and an
        auditor checks it against that worksheet. Splitting it into methods
        would break the correspondence.
        """#
}

seal "sha256:6d617643d7da858a2db0166a7253c77a397e4de148a9fb0f45a867262f6cdf80"
```

`id` holds the alibi's ID with the digits the check shows, so that `grep` finds the alibi whose ID Alibi printed in a line of output. The check looks at the seal before it reaches its verdict, so any edit by hand is an error with exit status 2. Here someone changed `Worksheet 7` to `Worksheet 8` in an editor:

```console
$ alibi
alibi: .config/alibi/rubocop-disable-never.kdl: the seal doesn't match the text above it: something other than Alibi changed the alibi file; undo that change
```

A seal that isn't the last line, or no seal at all, is the same error. So is an `id` that isn't its alibi's ID, a node of format 1 that is missing, and any node that format 1 doesn't have. The `about` and each of the four answers are required, and one that is blank once whitespace is trimmed is an error that names it, as a blank `reason` is. The seal has no key: Alibi catches an edit made in an editor, and not a seal written to match by someone who has read Alibi's source.

A `format` node with a higher number is an error that says the file is newer than this Alibi reads, and that the Alibi that wrote it reads it. An alibi file with no `format` node was written by hand, and Alibi reads only an alibi file that it wrote and sealed: [Moving an alibi file written by hand to format 1](#moving-an-alibi-file-written-by-hand-to-format-1) says how to create it anew.

### Moving an alibi file written by hand to format 1

An alibi file with no `format` node was written by hand, and Alibi refuses it. A check, `alibi list`, `alibi add`, `alibi amend`, and `alibi remove` each end with exit status 2 and a line that says how to create the file anew. Here `.config/alibi/rubocop-disable-never.kdl` is such a file: it holds a `files` node, a `pattern` node, and an `alibi` node for `lib/invoice.rb`, and no seal.

```console
$ alibi
alibi: .config/alibi/rubocop-disable-never.kdl: was written by hand, and Alibi reads only an alibi file that it wrote and sealed: move it aside, run alibi init .config/alibi/rubocop-disable-never.kdl --files GLOB --pattern REGEX with its glob and pattern, then run alibi add .config/alibi/rubocop-disable-never.kdl, which walks each match
$ alibi list
alibi: .config/alibi/rubocop-disable-never.kdl: was written by hand, and Alibi reads only an alibi file that it wrote and sealed: move it aside, run alibi init .config/alibi/rubocop-disable-never.kdl --files GLOB --pattern REGEX with its glob and pattern, then run alibi add .config/alibi/rubocop-disable-never.kdl, which walks each match
```

The line gives two command lines. `alibi init` never replaces a file, so move the old one aside first. Then run `alibi init` with the glob and the pattern of the old file, and an about, which can be the comment that opens the old file. When the glob and the pattern are those of an [example alibi file](#example-alibi-files), whatever the file is called, the line says `alibi init FILE.kdl --example NAME` in place of `alibi init FILE.kdl --files GLOB --pattern REGEX`, with the example's name, which takes the glob, the pattern, and the about from the example:

```console
$ mv .config/alibi/rubocop-disable-never.kdl ../old-rubocop-disable-never.kdl
$ alibi init .config/alibi/rubocop-disable-never.kdl --files '**/*.rb' --pattern '#\s*rubocop\s*:\s*(disable|todo)\b' --about-file why.txt
wrote .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
```

`alibi add FILE.kdl` writes an alibi for each match that has no alibi, as [Adopting Alibi in a project with many matches](#adopting-alibi-in-a-project-with-many-matches) says. At a terminal it asks the four questions for each match, in the editor. Without a terminal, it asks nothing and gives the command line for the first match, which you answer with a file for each question, as [Adding an alibi](#adding-an-alibi) says. The old alibi's reason answers one of the questions, and `tried`, `evidence`, and `unfixable` are the questions that a hand-written alibi never had to answer:

```console
$ alibi add .config/alibi/rubocop-disable-never.kdl
alibi: alibi add walks each match with no alibi only at a terminal, and standard input isn't a terminal: .config/alibi/rubocop-disable-never.kdl has 2 matches with no alibi, so add them one at a time, starting with the first: alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2:20
$ alibi add .config/alibi/rubocop-disable-never.kdl lib/invoice.rb:2:20 --tried-file tried.txt --evidence-file evidence.txt --unfixable-file unfixable.txt --reason-file reason.txt
added the alibi 0a916d4 for lib/invoice.rb:2:20 to .config/alibi/rubocop-disable-never.kdl; to check it, run alibi .config/alibi/rubocop-disable-never.kdl
$ alibi
.config/alibi/rubocop-disable-never.kdl: failed: 1 match in 1 file: fix the code, or run alibi add .config/alibi/rubocop-disable-never.kdl PATH:LINE for each match with no alibi
lib/invoice.rb:6:   def tax(lines) # rubocop:todo Metrics/MethodLength
```

The alibi has the ID that the old one had, since an ID comes from the path, the snippet, and the occurrence. The match at `lib/invoice.rb:6` has no alibi yet, so the check still fails on it: write its alibi in the same way, or fix the code.

### Listing the alibis

`alibi list` prints every alibi in the alibi files you name, or in every `*.kdl` file directly in `.config/alibi/` when you name none, so that you can read each alibi and its answers without reading the code around it. For each alibi, it prints a line that starts with `alibi`, then the alibi's ID and its path, then its snippet and its four answers, indented by two spaces. Each answer comes after a line with its name: `tried`, `evidence`, `unfixable`, and `reason`. The alibi file of the [first example](#a-first-example), with the alibis for `total` and `tax` added, lists them:

```console
$ alibi list
alibi 0a916d4 lib/invoice.rb
  def total(lines) # rubocop:disable Metrics/AbcSize
  tried:
  Split `total` into three methods. Each then covers part of two
  worksheet lines, and the auditor's line-by-line check fails.
  evidence:
  Worksheet 7, lines 12 to 31, which the 2026 audit report cites by
  line number.
  unfixable:
  The auditor reads `total` beside the worksheet, so its lines stay
  in the worksheet's order.
  reason:
  `total` follows the tax authority's worksheet line by line, and an
  auditor checks it against that worksheet. Splitting it into methods
  would break the correspondence.

alibi 3716f88 lib/invoice.rb
  def tax(lines) # rubocop:todo Metrics/MethodLength
  tried:
  Moved the rate lookup into its own method. `tax` is still over the
  method length that RuboCop allows while the rate table has open rows.
  evidence:
  The rate table of the tax office, which still has four open rows.
  unfixable:
  Each open row is a branch of `tax`, and the table isn't final.
  reason:
  The rate table is still being agreed with the auditor.
```

The alibis come in the order the alibi file lists them, with a blank line between one and the next. The ID is the one [How an alibi excuses a match](#how-an-alibi-excuses-a-match) describes, so this is where you read it before it appears in a failure line. The snippet is shown without the indent of its lines, and a blank line inside a snippet or an answer is written as the two spaces, so a blank line always ends an alibi. Alibi shows a control character as an escape, as it does in a check.

When you name several alibi files, or `.config/alibi/` holds several, the name of each alibi file is a line before its first alibi, and a blank line sets one file's alibis apart from the next. For one alibi file, there is no name line.

To read one alibi, name its alibi file and give `--id` the start of its ID: seven to 64 of its hexadecimal digits, such as the seven that a failure line shows. `alibi list` prints that alibi as it prints it among the others, with no line for the alibi file's name:

```console
$ alibi list .config/alibi/rubocop-disable-never.kdl --id 3716f88
alibi 3716f88 lib/invoice.rb
  def tax(lines) # rubocop:todo Metrics/MethodLength
  tried:
  Moved the rate lookup into its own method. `tax` is still over the
  method length that RuboCop allows while the rate table has open rows.
  evidence:
  The rate table of the tax office, which still has four open rows.
  unfixable:
  Each open row is a branch of `tax`, and the table isn't final.
  reason:
  The rate table is still being agreed with the auditor.
```

Give `--id` again to list more alibis of the same alibi file. They come in the order the alibi file lists them, each once, whatever the order of the `--id` options:

```console
$ alibi list .config/alibi/rubocop-disable-never.kdl --id 3716f88 --id 0a916d4
alibi 0a916d4 lib/invoice.rb
  def total(lines) # rubocop:disable Metrics/AbcSize
  tried:
  Split `total` into three methods. Each then covers part of two
  worksheet lines, and the auditor's line-by-line check fails.
  evidence:
  Worksheet 7, lines 12 to 31, which the 2026 audit report cites by
  line number.
  unfixable:
  The auditor reads `total` beside the worksheet, so its lines stay
  in the worksheet's order.
  reason:
  `total` follows the tax authority's worksheet line by line, and an
  auditor checks it against that worksheet. Splitting it into methods
  would break the correspondence.

alibi 3716f88 lib/invoice.rb
  def tax(lines) # rubocop:todo Metrics/MethodLength
  tried:
  Moved the rate lookup into its own method. `tax` is still over the
  method length that RuboCop allows while the rate table has open rows.
  evidence:
  The rate table of the tax office, which still has four open rows.
  unfixable:
  Each open row is a branch of `tax`, and the table isn't final.
  reason:
  The rate table is still being agreed with the auditor.
```

`--id` lists from exactly one alibi file, so `alibi list --id 3716f88` and `alibi list a.kdl b.kdl --id 3716f88` are errors. An ID that starts no alibi's ID in the alibi file is an error that says so, and `alibi list` still lists the alibis that the other IDs pick:

```console
$ alibi list .config/alibi/rubocop-disable-never.kdl --id 0000000
alibi: .config/alibi/rubocop-disable-never.kdl: no alibi has an ID that starts with 0000000: run alibi list .config/alibi/rubocop-disable-never.kdl to see the ID of each
```

When two alibis in one alibi file share their first seven digits, Alibi shows each with more digits, and an ID that starts both is an error that gives the longer IDs, as Git does for an ambiguous short hash. These two alibis, in `.config/alibi/todo-never.kdl`, have IDs that begin alike:

```console
$ alibi list .config/alibi/todo-never.kdl
alibi 2fea7698 lib/queue.rb
  retries = 3 # TODO(#2420)
  tried:
  Wrote the backoff, but its numbers wait on the design in #2420.
  evidence:
  Issue #2420, which asks for the backoff design.
  unfixable:
  The numbers come from the design, which nobody has written.
  reason:
  Waits on the backoff design in #2420.

alibi 2fea7695 lib/queue.rb
  retries = 3 # TODO(#3163)
  tried:
  Picked a retry count, but the limits that bound it are in #3163.
  evidence:
  Issue #3163, which lists the rate limits.
  unfixable:
  The count depends on the limits, which are open.
  reason:
  Waits on the rate limits in #3163.
$ alibi list .config/alibi/todo-never.kdl --id 2fea769
alibi: .config/alibi/todo-never.kdl: 2fea769 starts the IDs of 2 alibis, 2fea7698 and 2fea7695: write more of the ID you mean
```

`alibi list` reads only the alibi files. It doesn't look at the project, so it runs without `git`, and an alibi file whose glob matches no file is listed, though a check refuses it. Its options are `--help`, which prints how to use `alibi list` whatever else is on the command line, and `--id`. An alibi file that is missing, unreadable, or isn't valid is an error on standard error, as in a check, and `alibi list` still lists the others and exits with 2. An `--id` that isn't seven to 64 hexadecimal digits, or that starts no alibi's ID or the IDs of several alibis, is an error too, with exit status 2. Otherwise `alibi list` exits with 0.

### Reviewing what a change did to the alibis

A change to an alibi file changes what the project excuses, and whoever answers for the code reads it. Git shows it, and Alibi has no command for it. `git diff -W -- .config/alibi/` shows each `alibi` node that the change added, changed, or removed whole, answers included, and not just the few lines around the edit. Here someone rewords the reason of one alibi with `alibi amend` and adds another with `alibi add`:

```console
$ git diff -W -- .config/alibi/
diff --git a/.config/alibi/rubocop-disable-never.kdl b/.config/alibi/rubocop-disable-never.kdl
index 36c5284..9fec665 100644
--- a/.config/alibi/rubocop-disable-never.kdl
+++ b/.config/alibi/rubocop-disable-never.kdl
@@ -34,21 +34,40 @@ alibi "lib/invoice.rb" {
 alibi "lib/invoice.rb" {
     id "3716f88"
     snippet #"""
           def tax(lines) # rubocop:todo Metrics/MethodLength
         """#
     tried #"""
         Moved the rate lookup into its own method. `tax` is still over the
         method length that RuboCop allows while the rate table has open rows.
         """#
     evidence #"""
         The rate table of the tax office, which still has four open rows.
         """#
     unfixable #"""
         Each open row is a branch of `tax`, and the table isn't final.
         """#
     reason #"""
-        The rate table is still being agreed with the auditor.
+        The rate table is still being agreed with the auditor and the tax office.
         """#
 }
 
-seal "sha256:7df3ef1b6ae4bc0bb5e1ab87c365c9467ad1ef117471a464b147b7e8c57926db"
+alibi "lib/invoice.rb" {
+    id "e4f4855"
+    snippet #"""
+          def rounded(lines) # rubocop:disable Metrics/AbcSize
+        """#
+    tried #"""
+        Inlined `rounded` into `total`, which made `total` longer.
+        """#
+    evidence #"""
+        The worksheet requires the rounding as a step of its own.
+        """#
+    unfixable #"""
+        `rounded` shares the length that `total` has, since both follow the worksheet.
+        """#
+    reason #"""
+        `rounded` rounds `total`, which the worksheet requires, so it shares its length.
+        """#
+}
+
+seal "sha256:e933ea61b9cde3a834e62cbe80136e6fc7d7d28c737db80bb7bf8b139c722557"
```

`-W` is short for `--function-context`. By default, Git starts a function at each line that begins with a letter, an underscore, or a dollar sign, and each `alibi` node begins with a letter, so Git shows a node from its first line to the line before the next. `git log -p -W -- .config/alibi/` and `git show -W` do the same for commits. The diff shows each alibi's `id` and the new seal, which changes whenever anything above it does.

To see the change as `alibi list` prints alibis, with each ID on the line that starts the alibi, make `alibi list` git's *textconv driver* for alibi files, which has git run it on each version of an alibi file and compare the two lists. Name the driver for the alibi files in `.gitattributes`, which is committed:

```gitattributes
.config/alibi/*.kdl diff=alibi
```

Then, in your clone, set the driver's command once. Git takes it from your configuration and never from the repository, so a clone where nobody has set it shows the KDL, as the diff above did:

```console
$ git config diff.alibi.textconv "alibi list"
```

The same change then shows as alibis, each with its ID, and `git diff -W` still shows each changed alibi whole:

```console
$ git diff -W -- .config/alibi/
diff --git a/.config/alibi/rubocop-disable-never.kdl b/.config/alibi/rubocop-disable-never.kdl
index 36c5284..9fec665 100644
--- a/.config/alibi/rubocop-disable-never.kdl
+++ b/.config/alibi/rubocop-disable-never.kdl
@@ -17,11 +17,22 @@ alibi 0a916d4 lib/invoice.rb
 alibi 3716f88 lib/invoice.rb
   def tax(lines) # rubocop:todo Metrics/MethodLength
   tried:
   Moved the rate lookup into its own method. `tax` is still over the
   method length that RuboCop allows while the rate table has open rows.
   evidence:
   The rate table of the tax office, which still has four open rows.
   unfixable:
   Each open row is a branch of `tax`, and the table isn't final.
   reason:
-  The rate table is still being agreed with the auditor.
+  The rate table is still being agreed with the auditor and the tax office.
+
+alibi e4f4855 lib/invoice.rb
+  def rounded(lines) # rubocop:disable Metrics/AbcSize
+  tried:
+  Inlined `rounded` into `total`, which made `total` longer.
+  evidence:
+  The worksheet requires the rounding as a step of its own.
+  unfixable:
+  `rounded` shares the length that `total` has, since both follow the worksheet.
+  reason:
+  `rounded` rounds `total`, which the worksheet requires, so it shares its length.
```

Git hands `alibi list` the path of a temporary file for a version from the history, a path with a `/` in it, so Alibi reads it as an alibi file. When `alibi list` lists one alibi file, it prints no line with the file's name, so the two sides of a diff differ only where the alibis do. A textconv diff is for reading: add `--no-textconv` to get a patch that `git apply` can use. When a version in a diff isn't a valid alibi file, `alibi list` writes its error and git stops with `fatal: unable to read files to diff`: add `--no-textconv` there too. The ID of an alibi that changed its snippet is a new ID, so a reader sees the old alibi go and a new one arrive, and the answers beside each say why.

### Example alibi files

[`examples/alibi/`](examples/alibi/) holds example files that you can start from with `alibi init --example NAME`. Each bans one thing, is named for what it bans and to what bar, and opens with a comment that says what it bans and why someone would ban it. They are written by hand, with a `files` node, a `pattern` node, and that comment, and Alibi doesn't read one as an alibi file, so a copy in `.config/alibi/` is an error. `alibi init NAME.kdl --example NAME` writes a new alibi file in format 1 from one instead, sealed, with the example's opening comment as its `about` and the example's glob and pattern. Add `--files` to replace the glob with one that fits your folders, and delete the ones for tools you don't use:

```console
$ alibi init .config/alibi/rubocop-lib.kdl --example rubocop-disable-never --files 'lib/**/*.rb'
wrote .config/alibi/rubocop-lib.kdl; to check it, run alibi .config/alibi/rubocop-lib.kdl
```

| Alibi file | What it bans |
| --- | --- |
| `rubocop-disable-never.kdl` | RuboCop comments that switch a cop off: `disable`, `todo`, `push`, `next`, and their `-next` forms, with the spaces RuboCop accepts |
| `rubocop-cop-enabled-false-never.kdl` | `Enabled: false` in `.rubocop.yml` and other `.rubocop*.yml` files |
| `steep-ignore-never.kdl` | Steep's `# steep:ignore`, with or without `:start` and `:end` |
| `rust-allow-never.kdl` | Rust's `#[allow(...)]` and `#![allow(...)]`, in `cfg_attr`, and in doctests |
| `rust-expect-never.kdl` | Rust's `#[expect(...)]` and `#![expect(...)]`, in the same forms |
| `rust-allow-unsafe-code-never.kdl` | An allow or expect of the `unsafe_code` lint, in every form of the two files above |
| `cargo-lint-allow-never.kdl` | A lint set to `"allow"` in `Cargo.toml` |
| `ts-ignore-never.kdl` | TypeScript's `@ts-ignore` comment |
| `ts-expect-error-never.kdl` | TypeScript's `@ts-expect-error` comment |
| `ts-nocheck-never.kdl` | TypeScript's `@ts-nocheck` comment |

A Rust attribute can span lines, and these patterns find it: a match is shown at the line where it starts. The Rust files overlap, so start from the ones that match the bar you want: `rust-allow-never.kdl` and `rust-expect-never.kdl` ban every lint, and `rust-allow-unsafe-code-never.kdl` bans one lint. The examples are under [MIT-0](LICENSES/MIT-0.txt), so using them asks nothing of you.

## Documentation

- [`CHANGELOG.md`](CHANGELOG.md) lists what changed in each release.
- [`docs/reference/cli.md`](docs/reference/cli.md) lists the options, the argument, and the exit statuses of the `alibi` command.
- [`examples/alibi/`](examples/alibi/) holds example files to start from with `alibi init --example`, for RuboCop, Steep, Rust, and TypeScript.
- [`docs/glossary.md`](docs/glossary.md) defines the words Alibi uses, such as alibi file, glob, pattern, and match.

## Reporting problems

Open an issue at [github.com/setdef/Alibi/issues](https://github.com/setdef/Alibi/issues) with the alibi file, the command line you ran, what Alibi printed, and its exit status.

## Contributing

[`CONTRIBUTING.md`](CONTRIBUTING.md) has the rules for changing Alibi, and [`docs/contributors/design/check.md`](docs/contributors/design/check.md) explains how the check works.

## License

Alibi's code is under the [MIT License](LICENSE), its documentation under [CC BY 4.0](LICENSES/CC-BY-4.0.txt), and its example alibi files under [MIT-0](LICENSES/MIT-0.txt), copyright setdef.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

Alibi's code, tests, and documentation, this README included, were requested. Agents built them from my goals and decisions. In place of review, the project's rules require every change to be test-driven, every line and branch to be covered by tests on every system CI runs, and every change to pass RuboCop, Steep, RubyCritic, RDoc coverage, `reuse lint`, and Alibi's own check that the project switches none of those checks off before it lands. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
