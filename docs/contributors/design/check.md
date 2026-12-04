# The check

How Alibi reaches a verdict on an alibi file, and why it is built this way, for the people who change it. The words are the [glossary](../../glossary.md)'s: alibi file, glob, pattern, project root, project file, match, verdict, alibi, snippet, occurrence, ID, reason, unexcused match, stale alibi, ambiguous alibi, canonical form, seal, command, list, usage spec, and hint.

## What the check does

For each alibi file it is given, Alibi:

1. reads the file's bytes and parses them as KDL 2 into a glob, a pattern, and alibis, refusing anything else;
2. finds the project root and the project files: in a git working tree, git gives the top of the tree that holds the alibi file, which is the root, and lists the files; anywhere else, the root is the folder where Alibi runs, and the files are every regular file found by walking it;
3. keeps the project files the glob matches, reads each one as UTF-8 with LF line breaks, and runs the pattern over its whole text;
4. reaches a verdict: a pass when every match has exactly one alibi and every alibi excuses one match, a failure otherwise, and an error when the glob matched no file;
5. prints the verdict, and returns an exit status. Over several alibi files, the highest status wins: 2 for an error, then 1 for a failure, then 0.

## How the pieces fit

The decisions sit in objects that do no I/O, and the I/O sits at the edges, in objects that hand the core plain values:

| Object | Its one job | Does I/O |
| --- | --- | --- |
| `CommandLine` | Reads a command line through `UsageSpec`, turns it into alibi files to check or to list, and answers its exit status. It prints `--version` and `--help` too, and the lines for a command line it refuses. | Writes to the two streams |
| `Verdicts` | Checks each alibi file a command line names against its project, has `Report` write each verdict, and picks the exit status of them all: the highest wins. `ExitStatus` names the three statuses. | Writes to the stream it is given |
| `AlibiFiles` | Reads the alibi files a command line names, one by one, and says why on standard error when it can't. | Reads alibi files |
| `ReadAlibiFiles` | The alibi files a command line named that could be read, each with its name, and whether that is every file it named. | No |
| `AlibiFolder` | Names the alibi files in a folder's `.config/alibi/`, for a bare `alibi`. | Lists the folder |
| `UsageSpec` | Reads `alibi.usage.kdl`, the file that describes the command line. With it, reads a command line, refusing what the spec refuses, writes the help that `--help` prints, and words the hint, which says which help page to run after a command line it refused. | Reads the spec |
| `UsageReading`, `ParsedCommandLine` | Turn what usage-lib made of a command line into the command (`list` or none), the flags, and the alibi files, with the words before a `--` told apart from those after it, or refuse the command line with each of its faults apart. A `list` that isn't the first argument is one of those words. | No |
| `Request` | Takes a `ParsedCommandLine`, refuses a word before a `--` that has no `.` and no `/` and so could be a command, and answers what the command line asks for: the version, the help, a check, or a list. | No |
| `AlibiFileReader` | Reads an alibi file's bytes and parses them, and says in plain words why it can't. | Reads the file |
| `AlibiFile` | Holds a glob, a pattern, and alibis, and checks a project against them, refusing a project the glob matches no file in. | No |
| `AlibiFile::KdlReader`, `AlibiFile::Diagnostic` | Read an alibi file's text as KDL 2 with ferro-kdl, and give the nodes at its top, and say a syntax error by the message of its first fault and where it starts. | No |
| `AlibiFile::Parser`, `AlibiFile::AlibiNode`, `AlibiFile::Nodes`, `AlibiFile::Node`, `AlibiFile::Argument` | Turn an alibi file's KDL into an `AlibiFile`, refusing anything else in it. `Nodes` holds the checks that apply to the nodes at one level: each is known, and a required one appears once. `Argument` reads a node's one string or integer. | No |
| `AlibiFile::Alibi`, `AlibiFile::Alibis` | One alibi, which asks its claim to say which match it excuses or why it excuses none, and an alibi file's alibis, which refuse two of them with the same reason and give each alibi the ID digits it shows. Each also gives what a list shows of an alibi, with no layout. | No |
| `AlibiFile::Claim` | What one alibi claims in a file: where its snippet occurs, and the match it excuses there, or the line that says why it excuses none, with the alibi named as a message names it. | No |
| `Id` | An alibi's ID, worked out from its path, snippet, and occurrence, and the first digits of it. | No |
| `Ids` | An alibi file's IDs, and how many digits of each a message shows: seven, or as many as tell it apart from the others that start with the same seven. | No |
| `Reason` | An alibi's reason: whether it is blank, whether another has the same words, whatever the whitespace between them, and its lines as written. | No |
| `Glob` | Chooses, among a project's paths, the ones the alibi file applies to. | No |
| `ProjectPath` | Refuses a path or glob that leaves the project root: an absolute one, or one with a `..` segment. | No |
| `Pattern` | Compiles and vets the regexp: it refuses one that can match empty text or can't match in linear time. | No |
| `ProjectFile` | Decodes one file's bytes, finds a regexp's matches in its text, and indexes its lines for snippets. | No |
| `Lines` | Tells which line, which column, and what text a byte offset in a text is on. | No |
| `Match` | One match, by the lines it starts and ends on, shown as `PATH:LINE: TEXT`. | No |
| `Snippet` | An alibi's lines without their indent, and the places they occur in a file. | No |
| `SnippetIndex` | A file's lines, numbered and hashed so that finding a snippet costs the snippet's length. | No |
| `RollingHash` | The hash of any run of numbers in a sequence, in constant time. | No |
| `CheckedFiles`, `CheckedFile` | The files the glob matched, each with where each alibi's snippet occurs and its matches, indexed only when an alibi names one. | No |
| `SnippetMatches` | The matches a snippet holds, and which one the occurrence picks. | No |
| `Excuses` | Collects the match each alibi excuses, and why each other alibi excuses none. | No |
| `Matches` | The matches found, each with the alibis that excuse it, and which fail. | No |
| `Verdict` | The files checked, the matches in them, and what the alibis excuse; it fails on each match without exactly one alibi and each alibi without one match. | No |
| `Projects` | Chooses the project for an alibi file's folder: the git working tree that holds it, or else the folder where Alibi runs. | Through `GitListing` |
| `Project` | Keeps the regular files among a listing's paths, and reads one. | Reads files |
| `GitListing` | Finds the top of a git working tree, and lists its files. | Runs git |
| `FolderListing` | Lists everything under a folder by walking it. | Walks the file system |
| `Report` | Writes a verdict for a person or a log. | Writes to the stream it is given |
| `AlibiList` | The lines of `alibi list`: each alibi laid out by `ListedAlibi`, escaped, a blank line between alibis, and each alibi file's name when there are several. | Writes to the stream it is given |
| `ListedAlibi` | One alibi as `alibi list` lays it out: a line with its ID and path, then its snippet and its reason, indented. | No |
| `Count` | A number with the word for one thing or several, as a report writes it. | No |
| `Series`, `LineSpan` | Items as a list in a sentence, and a range of line numbers as `line 3` or `lines 2 to 3`, as a failure line writes them. | No |
| `ErrorLine` | Writes an error as `alibi: ` and a message, safe to print. | Writes to the stream it is given |
| `ErrorLines` | Writes an error with several faults as an `ErrorLine` for each. | Writes to the stream it is given |
| `Escaped` | Shows a text from the project, such as a path, a line, or an error message that quotes one, so it is safe to print. | No |
| `CanonicalForm`, `CanonicalForm::Block`, `CanonicalForm::Comment`, `CanonicalForm::Node`, `CanonicalForm::Number`, `CanonicalForm::Quoted`, `CanonicalForm::Raw`, `CanonicalForm::Text` | Write comments and nodes as an alibi file's KDL in the canonical form, and read the text back with the reader of alibi files before returning it. Nothing calls them yet. | No |
| `CanonicalForm::Hashes`, `CanonicalForm::Escaping`, `CanonicalForm::Unicode` | The `#` fence of a raw string, the escapes of a string, and the refusal of text that isn't UTF-8. | No |
| `Seal` | The seal of the text above an alibi file's seal line: its digest, and its node. Nothing calls it yet. | No |
| `SealedFile` | Says whether an alibi file's seal matches, doesn't match, isn't the last line, or is missing. Nothing calls it yet. | No |

`AlibiFile#check` takes any object with `paths` and `file(path)`, the `_Project` interface in `sig/alibi/alibi_file.rbs`, and `CommandLine` takes any object with `containing(folder)`. `Project` and `Projects` are the real ones. The choice between git and a walk is made once, in `Projects`, and each of the two listings hands `Project` plain paths, so nothing in the core knows which one it has. The tests pass `MemoryProject` (in `test/memory_project.rb`), which holds its files in memory, so everything but the project, the two listings, and the executable is tested without a subprocess. Only `ProjectTest`, which builds one working tree for all its tests, and `ExecutableTest`, one run of `exe/alibi` for each exit status and one outside a working tree, start git or Ruby. `FolderListingTest` walks real folders, since a walk is I/O. Every test of what Alibi does outside a working tree uses a folder from `test/outside_git.rb`, which is under the system's temporary folder and raises when git finds a working tree there, so the result never depends on where the checkout is.

## Why it is shaped this way

**Objects answer questions instead of handing out their fields.** `Verdict#passed?`, `Verdict#files_checked`, and `Match#to_s` give the caller what it asks for, and no class has an attribute reader. This is the project's style under its gates as well as a design choice: Steep, with every diagnostic an error, counts only a `def` as a method's implementation, so a reader from `attr_reader` or `Data.define` would need a `# @dynamic` annotation, which switches off Steep's check that the method exists; and RuboCop's `Style/TrivialAccessors` flags a `def` that only returns an instance variable.

**An argument with a `.` or a `/` is a file, and a bare word is an error.** No command's name will have either character, so a command added later can't change what an existing command line does, which is the failure clig.dev's "Don't have a catch-all subcommand" warns of. The refusal started before any command existed, or the rule would protect nothing, and its message says to write `./NAME`. The first command is `list`, as [#27](https://github.com/setdef/Alibi/issues/27) decided, and it is a command only as the first argument. usage-lib reads a `list` after a flag as the command too, so `UsageReading` gives such a `list` as a word before the `--`, and `Request` refuses it with a message that says `list` is a command only as the first argument. `-- list` names a file. The usage spec gives `list` its argument and one flag, `--help`, which prints the help of `list`, as clig.dev's Help section asks of a program that has subcommands: add `--help` to the end of anything, and it shows help. Beside an alibi file, `--help` is an error after `list` as it is without it, and `--version` and `-h` are errors after `list`: the spec gives `list` neither. `--` ends the options, and each argument after it is a file, so any name can still be given. A bare `alibi` with no argument stays the check of `.config/alibi/`. This is [#9](https://github.com/setdef/Alibi/issues/9)'s decision.

**The command line is written once, in `alibi.usage.kdl`.** The file lists the flags, the argument, the `list` command with its own argument, the exit statuses, and the examples in the [usage](https://usage.jdx.dev/spec/) format, as [#48](https://github.com/setdef/Alibi/issues/48) decided. Alibi reads its command line, and writes its `--help`, from the file at run time, through `ferro-usage_lib`'s public API: `Parser.new(spec).parse(argv)` and `Docs::Cli.render_help`. `docs/reference/cli.md`, the command-line reference, is generated from the same file with `usage generate markdown --file alibi.usage.kdl --out-file docs/reference/cli.md`. Never edit the reference by hand: change the spec, and generate the reference again in the same commit. The gate runs `usage lint` on the spec and generates the reference again to compare it, byte for byte, with the committed file, since usage 7.4.1 has no check mode, and when they differ it fails with that command.

The spec says four things differently from usage's defaults: `unknown_flags "error"`, since usage otherwise gives a word that starts with `-` and names no flag to the alibi files; `disable_help`, since usage otherwise accepts `-h`, which Alibi refuses; `disable_help_subcommand`, since usage's help page otherwise lists a `help` command, and `alibi help` is a bare word, an error; and no `version` node, since the version is `Alibi::VERSION` and a spec with a version gets a `-V` that Alibi doesn't have. `--version` prints `Alibi::VERSION`, and `--help` prints the short page that usage-lib renders from the spec, in plain text with no color, for the command that comes before it: `alibi list --help` prints the page of `list`. The long page opens with the introduction that is written for the reference, which tells a reader of a terminal to regenerate a file.

**A help page ends with the support path, the documentation, and, for `alibi`, the exit statuses, all from the spec's `after_help`.** clig.dev's Help section asks for "a support path for feedback and issues" and "a link to the web version of the documentation", and bettercli.org's help page suggests the exit codes. usage-lib renders `after_help` last, after the examples, and a command's page shows that command's `after_help` alone, so the root and `list` each have one. The root's holds the three exit statuses in a list, since usage-lib renders no `exit_code` node in a help page and drops the two-space indent of a line that isn't a list item. Those lines say in fewer words what the `exit_code` nodes say for the reference, so `test/usage_spec_help_test.rb` checks that the page lists each status the nodes have and ends with the spec's `repository` as the issues page, the README as the web documentation, and the source. `list`'s page links to the README's section on listing, since clig.dev asks a subcommand's page to link to the part of the documentation about it. The options weighed:

- **Appending the statuses and the links in `CommandLine`, after the rendered page,** lost because the renderer can show them: `after_help` is the node usage renders at the end of a page, and Alibi carries as little code as it can.
- **A `help_template` that moves the examples,** lost because its sections, `HelpTemplate::SECTIONS`, don't include the examples, so a template can't place them, and the order of the page stays usage-lib's.
- **Writing the statuses once, from the `exit_code` nodes,** lost because usage-lib doesn't render them, and Alibi would need code to read the nodes and lay them out, for one list of three lines.

`usage generate markdown` leaves the root's `after_help` out of `docs/reference/cli.md`, which has the statuses in a table and the repository in its header, and writes a command's as one run-on paragraph, so `list` has an empty `after_help_md`.

The spec can't say two things, so `Request` does. A word with no `.` or `/` before a `--` is an error: usage gives it to `FILE`, and an argument's `validate` sees only the word, not whether a `--` came before it. And `list` is a command only as the first argument, which usage doesn't say either. `test/request_test.rb` has a test for each. Beside them, one thing differs from the `OptionParser` that read the command line before usage-lib did: usage-lib reads `--help=1` as `--help` and drops the value, where `OptionParser` refused it. `test/usage_spec_test.rb` records that answer, so a release of usage-lib that refuses it fails the test.

A command line that usage refuses is a line on standard error for each fault, `alibi: ` and usage-lib's message of that fault, shown through `Escaped` like any message that may quote the command line, with exit status 2. The hint comes last: `alibi: run alibi --help to see how to use Alibi`, or `alibi: run alibi list --help to see how to use alibi list` when the first argument is `list`. clig.dev's "suggest what to do when there is an error" asks for it. `UsageSpec#hint` words it from the spec's names and the command line's first word, and `CommandLine` writes it after the faults whether usage-lib or `Request` found them. An alibi file that can't be read gets none, since its message already says what to do. It comes last because a person reads the end of the output first. The options weighed:

- **Guessing what the person meant**, as `brew` and `heroku` do for a mistyped command (clig.dev), lost because usage-lib doesn't offer it, and code that guesses is code the project carries, and a guess makes the program support whatever it guessed.
- **Printing the help page after the fault** lost because the page runs to dozens of lines and would push the fault off the screen, and clig.dev asks for the page only when the program needs arguments and gets none.
- **The hint inside each fault line** lost because a command line with several faults would repeat it.

The spec says each conflict once, so no fault is written twice: the `list` command's `FILE` has no `conflicts "--help"`, since the root's `FILE` already refuses `alibi list a.kdl --help`, and with both usage-lib reported that one fault twice. `test/usage_spec_list_test.rb` records the one fault. The wording is usage-lib's: it calls `FILE` a flag in "Invalid flag `FILE`: conflicts with --help", and Alibi leaves that to usage-lib.

`UsageSpec` reads the command line with `Parser#explain`, which keeps each fault apart, as a `UsageErr` with its message, and `UsageError#faults` hands them on apart. The options weighed:

- **`Parser#parse` and a split of its message at the line breaks** lost because `parse` joins several faults with line breaks into one message, and a fault can quote a word of the command line that holds a line break, so a split cuts such a fault in two, and the second line shows as a fault of its own.
- **One line with each line break shown as `\x0A`**, which was the first version, joined faults that a reader takes for several, and put the first fault's `alibi: ` on all of them.

The program finds the spec relative to its own files, `File.dirname(__FILE__)` in `lib/alibi/usage_spec.rb`, never relative to the folder where it runs. The gemspec lists the file, Fledge packs the project folder, and `smoke-archive.sh` runs `alibi --help` from a folder of its own with each release archive. `test/executable_test.rb` does the same from a folder with no spec in it.

**ferro-usage_lib reads the command line, because the other two ways write it twice or read it second-hand.** Three ways to read the command line, weighed against the requirement that it is written once, and against [#48](https://github.com/setdef/Alibi/issues/48):
- **Keep `OptionParser` and test it against `usage explain`.** `Request` and the spec each said what the command line is, and `test/command_line_contract_test.rb` compared them on a list of cases that grew with the spec. Two statements of one fact needed a third thing to keep them equal, and the test only covered the command lines it listed. This lost on the requirement.
- **`usage-rb`**, in setdef/Proof's repository, is a separate gem of about 3,600 lines of Ruby. It reads the JSON that `usage generate json` writes, for usage 7.4.1, and refuses a spec that uses a part it doesn't implement. Alibi would carry that JSON beside the spec. This lost on carrying less code: its 3,600 lines do what a call to `ferro-usage_lib` does.
- **`ferro-usage_lib`** binds usage-lib 7.5.0, the library under the usage program, so it reads the spec file itself, and parses and renders as the program does. It is native code, like `ferro-kdl`, and ships precompiled for the four platforms Alibi builds for. It is on no gem host, and [setdef/Ferro#291](https://github.com/setdef/Ferro/issues/291) decided it won't be before 1.0.0, so the project carries its four gems in `vendor/cache` as it carries ferro-kdl's, with the SHA-256 of each in `Gemfile.lock`. A spec can make usage-lib run a command while it parses, through `mount run=` or `choices run=`. Alibi's holds neither.

**KDL is read as KDL 2, always.** `AlibiFile::KdlReader` reads with [ferro-kdl](https://github.com/setdef/Ferro), which binds the kdl crate of Rust, and the crate reads KDL 2 only. A document it can't read as KDL 2 is a syntax error, and is never read as KDL 1, so a typo can't make an alibi file mean something else. ferro-kdl keeps a type annotation as written and turns no value into an object of its type, so `Argument` sees the annotation on a node or on a value and refuses it, as it refuses a property, and a value that isn't the string or integer that its node needs.

**A syntax error says the first fault's message and where it starts.** ferro-kdl's `KdlError` has one message, `Failed to parse KDL document`, and a diagnostic for each fault, each with its message and a span of byte offsets, and no line or column. `Diagnostic` gives the first diagnostic's message, then its line and column in parentheses, as `Expected quoted string (2:9)`. It asks `Lines` for both, from the span's first byte offset in the text the error holds: the line counts LF alone, and the column counts characters from 1. The first fault is the one to fix, since a later one can follow from it: a `node {` with no `}` has a fault for the missing `}` and another for the end of the text. A fault at the very end of a text that has no final line break is on its last line. The span of some faults starts at the start of the text, and then the place is `(1:1)` wherever the fault is: a block comment with no end, and `Expected property value`, for a property with no value, as in `pattern "x" y=` on the second line.

**Alibi uses only ferro-kdl's public API, and leaves its faults to it.** [#56](https://github.com/setdef/Alibi/issues/56) decided that Alibi never reaches into a gem's internals. `AlibiFile::KdlReader` calls `KdlDocument.parse`, reads the nodes, entries, values, type annotations, and children of the document it returns, and rescues `KdlError`, since an alibi file is input that anyone may write and a fault in how it is read must not hang Alibi or crash it with a backtrace ([#49](https://github.com/setdef/Alibi/issues/49)). It rescues ferro-kdl's other error, which means a panic inside the crate, which no text is known to cause, for the same reason. What a person sees for the three faults of the kdl gem, 2.2.0, that [#49](https://github.com/setdef/Alibi/issues/49) and #56 found:

- **A block comment with no end is an error at once.** The gem looped forever. ferro-kdl says `Expected closing of multi-line comment`, and its span is the whole text, so the place is `(1:1)` wherever the comment starts. After a node on the same line, it says `Expected quoted string` at the string before the comment instead.
- **A string that a backslash ends the text in is an error where the string starts,** as `Expected quoted string (2:9)`. The gem raised a `TypeError`.
- **A space or a comment after a block's closing `}` on the same line is read.** The gem refused `node {\n}  // c\n` and `node {\n}  \n`, though KDL 2 allows both. ferro-kdl 0.1.3 reads both.

`test/alibi_file_kdl_faults_test.rb` records each message and place, and the two texts that are read, so a release of ferro-kdl that words one differently or reads one differently fails its test, which says what changed. A fault in ferro-kdl is for [setdef/Ferro](https://github.com/setdef/Ferro) to fix.

**Parsing has no time limit.** The kdl gem's loop on a block comment with no end made Alibi stop a parse after five seconds, by running it inside Ruby's `Timeout`. ferro-kdl's parse is native code that runs with Ruby's global VM lock released, and its reference says that `Thread#raise` and Ctrl-C take effect only when the call returns, since the crate has no way to stop one, so a limit would never fire. [#64](https://github.com/setdef/Alibi/issues/64) records why none is needed: an alibi file is part of the project of whoever runs Alibi, so the case to guard against is a mistake in it, such as a comment that is never closed, and ferro-kdl ends that with an error, in 0.23 seconds for one that is 10 MB long. A 10 MB string parses in 2.0 seconds.

**Inside a working tree, git chooses the files.** `git ls-files --cached --others --exclude-standard` lists the files git tracks and the untracked ones it doesn't ignore, so a new file counts before anyone stages it, and build output in an ignored folder is never read. Alibi skips a path that is no longer a regular file (a tracked file someone deleted, or a submodule) and never follows a symlink, so it reads nothing outside the project root. Every call to git carries `-c core.fsmonitor=false`, because a checkout's config can set `core.fsmonitor` to a command that git runs when it reads the index, and a clone that someone else wrote is untrusted. Git's documentation for version 2.53 names no other setting that makes `ls-files` or `rev-parse` run a command: `core.pager` and `pager.<cmd>` start a pager only when git writes to a terminal, and Alibi reads git's output through a pipe. A glob that is absolute or has a `..` segment is refused on every system, a Windows drive such as `C:` included, so an alibi file gets the same verdict wherever it is checked.

**Outside one, Alibi walks the folder where it runs.** An alibi file that no working tree holds is not an error, since ripgrep and fd search the current folder when no repository is there, and [#38](https://github.com/setdef/Alibi/issues/38) asked for that. The project root is the folder where Alibi runs. With no top of a tree to find, that is the one folder the person chose. The folder of the alibi file is the other candidate, and it loses because `.config/alibi/` is the place a bare `alibi` looks, not part of the format, so an alibi file kept anywhere else would get a different root. The project files are every regular file under the root: `FolderListing` lists what `Find` reaches, and `Project` keeps the regular files among them, so a symlink is never followed here either. Three choices in the walk are open to doubt:

- **No `.gitignore` is read.** ripgrep and fd respect `.gitignore` files only when they detect a git repository, and each has a `--no-require-git` flag that turns the requirement off. Outside a repository, such a file is an ordinary file. Reading one would add a parser for git's ignore syntax, code the project would carry in place of git.
- **Dot files and dot folders are listed,** though ripgrep and fd skip them by default. A glob's `*` already matches a name that starts with a dot, and inside a working tree git lists `.github/workflows/ci.yml`, so an alibi file that bans something in `.github/` has to check the same files with or without a `.git` folder above them.
- **A folder Alibi can't read is an error.** `Dir.glob` skips an unreadable folder without a word, and so does `Find` unless it is told `ignore_error: false`. A check that skipped a folder would pass on files it never saw, as a failed `git ls-files` would.

Which of the two Alibi is in comes from one question to git, `git rev-parse --show-toplevel`, and only git's answer that no repository is there means to walk. Any other failure is an error: git refuses a checkout that someone else owns ("dubious ownership") and a folder that is gone, and a walk after either would read the build output of a tree Alibi couldn't list. So is a `git` that isn't on the `PATH`: with no git to ask, Alibi can't tell whether a working tree holds the folder, and a walk would read the same build output. `GitListing` turns Ruby's `Errno::ENOENT` into an error that says git is needed and how to get it onto the `PATH`, as clig.dev asks of an error a person can fix. Git words its answer in the user's language, so the call sets `LC_ALL=C` to read it in English.

**A pattern can't hang Alibi.** Alibi refuses a regexp unless `Regexp.linear_time?` is true for it. That keeps the verdict from depending on how fast the machine is, which a timeout alone would not. Lookahead and lookbehind stay, which RE2's syntax would have dropped, and the build needs no native extension, which RE2 would bring to every platform. They stay with a cost: Alibi accepts what `Regexp.linear_time?` says at the Ruby in its build, and no list of constructs says it ahead of Ruby. Ruby counts the opcodes of the compiled regexp that its match cache can memoize (`count_num_cache_opcodes_inner` in `regexec.c`) and answers false when it meets one it can't, such as a back-reference, the absence operator, a conditional, a capture inside a lookahead, or an atomic group inside a lookaround. The last one catches a pattern with no atomic group in it: Ruby rewrites `a*b` as `(?>a*)b` when `a` can't match what `b` starts with (`next_setup` in `regcomp.c`), so `(?!\s*#)` holds one. That is why [#50](https://github.com/setdef/Alibi/issues/50)'s patterns for a line that isn't a comment are refused, and why `Pattern`'s message gives a list of common causes and not the causes. The 2-second timeout on each file is a backstop that a linear-time pattern reaches only on an enormous file.

**A match's line stays `PATH:LINE: TEXT`, and the advice is said once.** Editors link to that form and `grep` finds it, so the line for a match with no alibi carries nothing more. What to do about such a match, fix the code or write an alibi, ends the summary line instead, and only when some match has none. A match with several alibis has a line of its own that says what to do, and an alibi that excuses no match has one too, so neither adds to the summary.

**A glob that matches no file is an error.** An alibi file that checks nothing passes whatever the project holds, so a mistyped glob would leave a ban unenforced, unseen, for as long as nobody looks. Alibi refuses a bare `alibi` with no alibi file to run for the same reason. It is a fact about the alibi file and a project together, since the same glob matches in one project and none in another, so `AlibiFile#check` decides it, from the paths the project lists; `Glob` knows only its text, and `Verdict` only reports what was checked.

**A pattern that can match empty text is an error.** Alibi tests that by matching the compiled regexp against an empty string, which is true of every pattern that can match nothing, such as `a*`, `^`, or `(?:a|)`. Such a pattern matches at every position of every file, so it fails on every line, and no match in it can be the one that someone meant. It is a fact about the pattern alone, so `Pattern` refuses it where it vets the regexp, with the other refused patterns, before any file is read.

**Text is the same on every system.** Each file is read as UTF-8, and each CRLF becomes LF before matching, so a Windows checkout with `core.autocrlf` gets the Linux verdict, and a pattern can end a line with `\n` or `$` either way. A file that isn't valid UTF-8 is an error, with the file's path in its message: a glob that matches binary files is a mistake in the alibi file.

**An error outweighs a failure, and doesn't stop the run.** `AlibiFiles` reports an error in one alibi file and `Verdicts` checks the rest, so one broken file doesn't hide the verdicts of the others. The exit statuses are ordered by how much they need a person: 2 means the check itself couldn't run, and 1 that it ran and found something.

## How an alibi finds its match

The format of an `alibi` node is [#38](https://github.com/setdef/Alibi/issues/38)'s, what Alibi checks in a reason is [#11](https://github.com/setdef/Alibi/issues/11)'s, and the engine follows the decisions on [#4](https://github.com/setdef/Alibi/issues/4), [#5](https://github.com/setdef/Alibi/issues/5), [#6](https://github.com/setdef/Alibi/issues/6), and [#7](https://github.com/setdef/Alibi/issues/7).

An alibi has a path from the project root, a snippet, a reason, and an optional occurrence. After the pattern has run, `AlibiFile#check` takes each alibi in the order the alibi file lists them:

1. It looks up the alibi's file among the files the glob matched. A path the glob doesn't match counts as an empty file.
2. It finds where the snippet occurs in the file, comparing line by line, with each line's leading whitespace ignored on both sides. A snippet that occurs nowhere makes the alibi stale, and one that occurs more than once makes it ambiguous; either way, the alibi excuses nothing.
3. It takes the matches that start and end within the lines the snippet covers. The alibi excuses the only one, or the one its occurrence counts to, from 1. A snippet that holds no match, or several when the alibi has no occurrence, or fewer than its occurrence counts to, excuses nothing.

The verdict then counts the alibis that excuse each match. A match fails with none, as an unexcused match, and with more than one, in a line that names each of its alibis and the lines its snippet covers, so a reader with overlapping snippets sees which to keep. Each alibi that excuses nothing fails too, on a line that says why and what to do. Every line about an alibi refers to it by its ID and the first line of its snippet, as `the alibi 0a916d4 for "def total(lines)"`.

**A snippet is lines, compared whole.** Ignoring the indent means reindenting code doesn't make an alibi stale, as #5 decided; anything else on a line counts, trailing whitespace included, because a change there is a change to the code the reason was written about.

**Finding a snippet costs the snippet's length, not the file's.** `SnippetIndex` gives each distinct line of a file, without its indent, a number, so comparing two lines costs the same however long they are. For each number of lines that some snippet has, it hashes every run of that many lines once, with `RollingHash`: the polynomial hash of Rabin and Karp's string search, taken over line numbers and kept as the hash of each prefix of the file, so each run's hash costs a multiplication and a subtraction: `RollingHash` multiplies out the powers of its base once, when it is built, so no hash raises a number to a power. The index looks for the snippets of one size together, in one pass over the file's runs that keeps only the runs whose hash is some snippet's, and compares those in full, stopping at the second equal one, which is all an ambiguous alibi's message needs.

**The cost.** In time, a file costs its lines once for each distinct snippet size, and each alibi costs its snippet's length. In memory, a check holds one file's index at a time, which is a few numbers for each line, and for each size only the runs that hash like a snippet, so the memory doesn't grow with the number of sizes. `CheckedFiles` asks for it by collecting every snippet of a file's alibis first, searching the file once for all of them, and dropping the index, keeping the places (at most two for each snippet) for the alibis to read. The first version kept a table from each hash to the runs that start with it, for every size and every file, until the check ended: about 80 bytes a line for each size, 200 MB in a measured check of 50,000 lines and 50 sizes. The shapes weighed for the memory:

- **Keeping each size's table, but dropping it after its snippets are found** bounds the memory at one table, about 80 bytes a line, and needs the same grouping of snippets by file and size. Keeping only the runs that hash like a snippet does the same grouping and holds nothing for the file's other runs.
- **Rebuilding a table for each alibi** holds nothing, and costs the alibis times the file's length.
- **Keeping the last table built** serves only alibis that happen to be next to each other in the alibi file, so a file whose alibis alternate between sizes costs the alibis times the file's length.
- **Sorting the alibis by file and size, and checking them in that order** needs no collection first, but reports their failures in that order instead of the order the alibi file lists them, or sorts them back.
- **A smaller table**, such as sorted pairs of hash and start, still holds one for each size, so the memory still grows with the sizes.

The options set aside for the search:

- **Searching the file once for each alibi** costs the alibis times the file's length, the same shape as counting lines for each match, which made the check look like a hang before `Lines` replaced it.
- **Ruby's `String#index` over a string with one character for each distinct line** is the standard library's own substring search, written in C, and would save this code. It still searches the file once for each alibi, though, so it has the same shape as the option above, only with a smaller constant.
- **A gem** that indexes a text for repeated searches, such as a suffix array: a search of RubyGems for one found none, so `RollingHash` is a few lines of arithmetic in place of a dependency.
- **An index of the lines where each line occurs**, checking each place of a snippet's first or rarest line, degrades the same way on files of repeated lines, such as Ruby's `end`.
- **Aho and Corasick's automaton over all of a file's snippets** reports every place each snippet occurs, so a snippet that occurs a thousand times costs a thousand, where two are enough.
- **A suffix automaton** bounds every search by the snippet's length too, at a hash table for each of up to twice as many states as the file has lines, and several times the code.

The modulus, `2**31 - 1`, keeps every product under `2**62`, so the arithmetic never leaves Ruby's fixed-size integers. Equal hashes are compared in full, so a collision costs a comparison and never a wrong place.

**The matches in a snippet are found by binary search.** A file's matches are in the order they start, so `CheckedFile` bounds the ones that start within a snippet's lines with two searches, and keeps those that also end there. Scanning every match for each alibi would cost the matches squared in a file with many of both.

**A collector gathers what each alibi excuses.** `AlibiFile::Alibi#claim` hands `Excuses` either the match it excuses or the line saying why it excuses none, and the verdict counts each match's alibis in one pass. Asking every alibi about every match would cost their product.

**An alibi excuses one place, or none.** An ambiguous alibi excuses none of its places, and a snippet with several matches and no occurrence excuses none of them, so a reason is never stretched over places it wasn't written for, as #7 decided. The matches it leaves are reported as unexcused, beside the alibi's failure.

**Each reason argues for one place.** `AlibiFile.new` refuses alibis that share a reason, so the rule holds however an alibi file is built, as #11 decided. Reasons are compared as words, since a reason rewrapped across lines, or indented by a multi-line string, is still the same reason. A reason that is blank is refused by `Alibi.new` itself, as an occurrence below 1 is, since neither says anything about the alibi file around it.

**A parse error names the alibi by its path, and any other message by its ID.** An alibi that Alibi can't read has no snippet yet, and no ID, and its path is what a reader finds in the file. Once it is read, its ID is how a reader tells the alibis of one file apart, so `Alibi#to_s` and every failure line use that, beside the first line of the snippet, which is what a reader looks for in the file.

**An ID is derived each time and stored nowhere.** No alibi file holds one, so the format of an alibi file is the same, and an ID can never disagree with the alibi it names. It changes when the alibi's path, snippet, or occurrence does, as it should: those are what say which match an alibi excuses. The reason is left out, since rewording a reason excuses the same match. The digest covers the snippet's lines without their indent, as the snippet's comparison with the file ignores it, so reindenting the code changes no ID. The weighed options and why each lost:

- **A number the alibi file holds** needs a field the format doesn't have, and a number that stays unique when several people add alibis at once.
- **The alibi's place in the file, or a line number** changes when someone adds, removes, or reorders alibis, or edits the code above a match, so a message pasted into a review would name another alibi the next day.
- **The first line of the snippet alone,** which is what a message showed before, gives one name to two alibis whose snippets begin with the same line, such as `def total(lines) # rubocop:disable Metrics/AbcSize`.
- **A short checksum such as CRC-32** needs a library or code for nothing: SHA-256 is in Ruby's standard library, and `Seal` already uses it.
- **A fixed length of seven digits** gives two alibis one name when their digests start alike. That is rare, about one alibi file in 2,000 with 500 alibis, and it would be the very case a name exists for: two alibis a reader can't tell apart in the message.
- **The full 64 digits** is too long for a line that a person reads and pastes.

**Digits are added only where two alibis in one alibi file start alike.** `Ids` lengthens an ID as Git lengthens an abbreviated commit hash. Only the alibis of one alibi file are compared, since that is the set a message is read among, and the IDs are grouped by their first digits instead of compared in pairs, so the cost grows with the alibis and not their square. Alibis for the same path, snippet, and occurrence have one ID, which no more digits tell apart, so it stays at seven. A message about one alibi on its own, before its alibi file is built, such as the refusal of a path, shows seven digits, since the alibi file's other alibis aren't known yet.

**A file is indexed only when some alibi is for it.** `CheckedFiles` builds the index of each file that some alibi names, finds all of the file's snippets, and drops the index, so an alibi file with no alibis reads each file as it did before alibis existed.

## Listing the alibis

[#27](https://github.com/setdef/Alibi/issues/27) is for whoever answers for the code, who reads a change or the whole project and needs every alibi, with its reason, without reading the code around it. `alibi list` shows what the alibi files hold now, and git shows what a change did to them.

**`alibi list` reads only the alibi files.** `CommandLine` reads each alibi file as the check does, through `AlibiFiles` and `AlibiFileReader`, and never asks for a project, so it runs no git, matches no glob, and runs no pattern. A glob that matches no file fails the check and doesn't stop a list, and a list works outside a git working tree. An alibi file that can't be read or isn't valid is an error written as the check writes it, the others are still listed, and the exit status is 2. Nothing else fails a list, so the status is 0 or 2.

**A file that can't be read is not in the list.** `AlibiFiles#read` gives `AlibiList` only the alibi files it could read, as `ReadAlibiFiles`, after it has written the error line for each other, so `AlibiList` knows no file that failed and counts none. `CommandLine` takes the exit status from `ReadAlibiFiles#complete?`: 2 when fewer files were read than were named. The options weighed:

- **A `nil` for each file that couldn't be read** was the first version. It spread the failure into every consumer: the list passed `nil` to `AlibiFiles#map` to stand in for a file, `CommandLine` needed a cast to tell Steep that what remained was a file, and `AlibiList` counted its `nil`s.
- **An object that stands for an unread file**, which lists nothing, lost because the rule for a heading asks whether a file was read, so every consumer would still ask each file, with a message where it asked `nil?` before.
- **A status for each file**, with the block that lists a file adding it to a collection as a side effect, lost because the list would still be built by the block that has to say which files failed, in a variable that the block and its caller share.

**`AlibiList` and `ListedAlibi` own the layout, and the alibi file gives them facts.** `AlibiFile#listed` gives, for each alibi in order, its ID with the digits that tell it apart from the others, its path, the lines of its snippet, and the lines of its reason, and no layout. `ListedAlibi` lays out one alibi: the word `alibi`, the line `reason:`, and the indent are its. `AlibiList` adds the headings and the blank lines between alibis, and escapes. What `alibi list` prints is the command's output, as what the check prints is `Report`'s, so a change to the layout touches the classes that write it, and the classes that hold an alibi file's alibis stay as they are. The options weighed:

- **The layout in `Alibi#listing`**, as the first version had it, spread the format of a command's output over three classes of the alibi file, `Alibi`, `Alibis`, and `AlibiFile`, each passing the lines to the next, so that a change to the indent or the label changed the classes that hold the alibis.
- **An alibi that writes itself to the list**, by a method on `AlibiList` that takes each fact, would keep the facts inside the alibi, but gives `AlibiList` a public method that only an alibi file calls, and `AlibiFile` and `Alibis` would still pass the list down to each alibi.
- **A class for one listed alibi that `Alibi` builds** would make the classes of an alibi file depend on a class of the command line, so `AlibiList` builds `ListedAlibi` from the facts instead.

**The layout is plain lines, and a blank line always ends an alibi.** A blank line inside a snippet or a reason is written as the two spaces of its indent, so a reader or a program that splits the list at blank lines gets one alibi in each part. The snippet is shown without the indent of its lines, since that is the text the ID covers. `AlibiList` passes each line through `Escaped`, so an alibi file can't change what a terminal shows. It has no color and no other format.

**The name of an alibi file is written only when a list holds several.** Git runs a textconv driver on a temporary file for each side of a diff. For a version in the history, that file is `git-blob-XXXXXX/NAME` in the system's temporary folder, with a random folder name that differs between the sides, and for the working tree it is the file's own path. A line with the name would differ on every diff and show as a change in each. One alibi file needs no name, since the person who ran `alibi list FILE.kdl` named it, and `grep` writes no file name for one file for the same reason. With several files listed, a bare `alibi list` over a folder of them included, each file's name is the line before its first alibi, as the check's lines name it, and a blank line sets it apart from the file before. Files that couldn't be read are not among the several.

**Git shows what a change did to the alibis.** Each alibi is a node that starts with a letter at the left edge, and git's default function-line rule treats such a line as the start of a function, so `git diff -W` and `git log -p -W` show each added, changed, or removed node whole, with its reason. For the IDs, `alibi list PATH` serves as the textconv driver of a diff, with `*.kdl diff=alibi` in `.gitattributes` and `diff.alibi.textconv` set to `alibi list`. Git hands it the path of a temporary file, which holds a `/`, so `Request` reads it as an alibi file. In a diff of the list, the line `alibi ID PATH` is the line that starts a function, so the hunk header names the alibi before the change. `test/git_textconv_test.rb` builds a working tree with three commits and reads the diffs, and it is one of the few tests that start git and Ruby together.

**A version that `alibi list` can't read stops the diff.** Git treats a textconv command that exits with a status other than 0 as fatal and ends with `fatal: unable to read files to diff`, and `alibi list` exits with 2 for an alibi file that isn't valid, as #27 accepted. So `git log -p` and `git show` stop at a commit that holds an alibi file that isn't valid, and `--no-textconv` shows that commit's diff as KDL.

The options weighed:

- **An `alibi diff` command** lost because git already compares two versions of a file, and an `alibi diff` that paired the alibis of two versions would have to guess which new alibi is which old one when its snippet or reason changed, since an alibi file holds no name for an alibi and an ID changes with the snippet.
- **Printing the alibi files with `cat`** lost because it shows no IDs, which every message about an alibi uses, and a reader would need them to match a failure line with an alibi.
- **`--json`** lost because an alibi file is KDL, which programs read already. A second format would be a second contract to keep, and the issue accepted none.
- **Always writing the name of the alibi file** lost because git's temporary file for each side of a diff has a folder name of its own, so the name would make every textconv diff differ on its first line.

## The writer and the seal

Nothing reaches `CanonicalForm`, `Seal`, or `SealedFile` yet. Only their tests call them, so that the commands that write alibi files ([#14](https://github.com/setdef/Alibi/issues/14)) can use them once those exist, and users see no change. #14 hasn't settled which nodes an alibi file holds, so none of the three refers to a node by name: the caller says which nodes there are, in which order, and how to write each argument.

### Writing the canonical form

`CanonicalForm` takes blocks of comments and nodes, and writes the lines of each block with one blank line between blocks. A node has a name, arguments, and child nodes. The caller chooses the kind of each argument, since the kind says how Alibi writes the text:

| Kind | For | Written as |
| --- | --- | --- |
| `Number` | an integer | decimal digits |
| `Quoted` | a glob, a path, or a seal | one line in double quotes, with escapes |
| `Raw` | a pattern | one line as `#"…"#`, so it reads as Ruby reads it |
| `Text` | anything that runs over several lines | a multi-line raw string, `#"""` to `"""#` |

**Alibi writes this KDL itself because no library it could use writes the form.** Given a document with a header comment, a pattern, and an alibi with a two-line snippet, `Document#to_s` in the kdl gem, 2.2.0, which read alibi files before ferro-kdl did, wrote:

```kdl
format 1
files "**/*.rb"
pattern "#\\s*rubocop"
alibi "lib/a.rb" {
    snippet "def total(lines) # rubocop:disable Metrics/AbcSize\n  x = \"q\""
}
```

It dropped the comment and wrote the snippet on one line with `\n` and `\"`, so a reviewer would read every snippet in a diff as one escaped string. ferro-kdl 0.1.3 prints a document it read as it was, comments and spacing included, but makes and changes no document yet, so it can't write one either. Code written in place of a library needs a written reason ([CONTRIBUTING.md](../../../CONTRIBUTING.md), "Reuse before you build"), and this is it. The writer covers only what an alibi file holds: comments, nodes, integers, strings, and child nodes. It writes no property, type annotation, or float.

**The writer reads what it wrote.** `CanonicalForm#to_s` gives its text to `AlibiFile::KdlReader`, the reader of alibi files, and raises `Error` when the reader refuses it, as it does for a node name that isn't a KDL identifier. So the writer can't write a file that the reader refuses. That checks only that the text parses. The tests check that the values read back are the ones written, for every kind of text below.

Its traps:

- **KDL refuses some characters anywhere, and reads others as line breaks.** KDL 2 forbids U+0000 to U+0008, U+000E to U+001F, U+007F, U+200E, U+200F, U+202A to U+202E, U+2066 to U+2069, and U+FEFF, and reads U+000A, U+000B, U+000C, U+000D, U+0085, U+2028, and U+2029 as line breaks. A run of every code point through ferro-kdl 0.1.3, inside a multi-line raw string, refused each forbidden character but U+007F, which it reads as text, and read each of those seven as a line break. The writer escapes U+007F too, since another reader of KDL may follow the specification. A raw string can't hold any of them, so `Text` writes a text that holds one as a multi-line string with escapes, `\u{202E}` for a character, and a reviewer sees the escape and not a character that reorders the text around it. `Quoted` escapes them too. A CR counts: a CRLF reads as LF, and a CR alone ends a line.
- **A line of only whitespace reads as an empty line,** in a raw string and in a string with escapes alike, so a text with such a line, such as a snippet's blank line that holds spaces, would come back changed. `Text` writes the characters of such a line as escapes. Whitespace here is what the tokenizer reads as whitespace: tab, space, U+00A0, U+1680, U+2000 to U+200A, U+202F, U+205F, and U+3000. Whitespace after other text on a line survives in a raw string, though no editor shows it.
- **`"""#` in a text ends a raw string early.** `Hashes` gives each raw string one more `#` than the longest run that follows `"""` in the text, or `"` in a one-line text. A quote before the hash counts, as in `""""#`.
- **A one-line raw string can look like the start of a multi-line one.** `#"` followed by `""` reads as `#"""`, so `Raw` writes a pattern that is a single `"`, or that starts with `""`, as a `Text`. It does the same for a pattern with a line break or a character KDL refuses. A multi-line raw string whose one line is a single `"` looks like that to ferro-kdl 0.1.3, which refuses it as `Single-line raw strings cannot look like multi-line ones`, so `Text` writes a text that is one `"` as a string with escapes.
- **A text must be UTF-8.** `Unicode` raises `Error` for a string that isn't labeled UTF-8 or isn't valid, since the escapes depend on each character.
- **A name is written as given.** A name that isn't a KDL identifier is the caller's fault, and the reader refuses what it makes.

### The seal

`Seal` computes the digest of the text above the seal line and writes the seal's node. `SealedFile` takes a file's bytes and says what its seal is: `:matches`, `:mismatched` (the last line is a seal, but not the seal of the text above it), `:misplaced` (a line starts with the node `seal`, but it isn't the last line, no line break follows it, or it holds more than one string), or `:missing`. It reads bytes and doesn't parse KDL, so a file that doesn't parse, or isn't UTF-8, still has a state.

- **The digest covers bytes, not parsed alibis.** An edit to anything breaks the seal, a comment and the header included. A digest of the parsed alibis would let an edit to whitespace or a comment through, and would tie every version of Alibi to one canonical form.
- **Each CRLF is read as LF,** by `Seal` and by `SealedFile`, so a checkout with `core.autocrlf` gets the digest the file was written with. Without it, every sealed file would fail on such a checkout. A CR that no LF follows stays as it is.
- **`alibi seal` and a line break come first in the digest,** so the `sha256sum` of the text alone isn't a seal. The prefix is in Alibi's source, so the seal catches an edit made in an editor and not someone who reads that source. It has no key, since anyone who can run Alibi would have the key.
- **The seal is the last node,** a node and not a comment, so the reader that parses an alibi file sees it. The text above it ends with the blank line that sets it apart from the last block, and the digest covers that line.
- **`SealedFile` finds a seal by its line,** not by parsing: the last line has to be `seal`, one string, and a line break. Any other line that starts with `seal` and a space or a tab makes the state `:misplaced`. A file that Alibi wrote can't hold one inside a multi-line string, since every line of such a string is indented.
- **A file with two seals** holds the first among the text above the second, so its state says nothing about the first. The reader that parses the file has to refuse a second `seal` node, as it refuses any other node in the wrong place. Nothing does yet.

The check will say what each state means and which exit status it returns. It doesn't read seals yet.

## Traps

- **A snippet's lines match only whole lines.** `y` doesn't occur in a file whose line is `y # TODO`; copy the line whole.
- **A match that starts in a snippet and ends after it isn't in the snippet.** An alibi for a pattern that spans lines needs a snippet that covers the match's last line too.
- **An occurrence counts the matches in the snippet, not on one line.** When a snippet's context lines hold matches too, they count.
- **Two alibis can each occur once and still excuse the same match,** when one snippet's lines overlap the other's. The verdict fails on that match, saying it has two alibis, and on neither alibi.
- **`Verdict` counts a match's alibis with `Array#tally`,** which compares matches by identity, since `Match` defines no `eql?` or `hash`. Two matches with the same text on one line are two matches; defining equality on `Match` by value would merge them.
- **This project's alibi files contain what they ban,** and so do the samples that test them. `bundle exec rake` runs `exe/alibi` over the alibi files in `.config/alibi/`, whose globs match only Ruby, RBS, and the files Bundler, Rake, and Steep read. The alibi files themselves are KDL, and each sample is a `.txt` file under `test/fixtures/`, so the check never reads them. `test/alibi_files_test.rb` reads the samples for each alibi file: a path its glob has to match, the forms its pattern has to find, and lines it has to leave alone. A new alibi file there needs a folder of samples too, or that test fails. Markdown is left out of the globs, since its prose names the very forms they ban.
- **`.` doesn't match a line break** unless the pattern starts with `(?m)`, and `^` and `$` match at every line, as Ruby has them.
- **`ProjectFile#matches` reads `Regexp.last_match` inside `to_enum(:scan, regexp)`,** which gives each match's position without a hand-written loop that has to step past empty matches. It takes the byte offset from `MatchData#byteoffset`, and `Lines` finds the line by a binary search in the byte offsets of the line starts, which it lists once. Counting line breaks from the start of the text for each match took time in proportion to the matches times the length of the file, which a file of many short lines made slow enough to look like a hang.
- **Paths in the output start at the project root,** which in a working tree isn't always the folder where Alibi runs. A bare `alibi`, on the other hand, looks for `.config/alibi/` in the folder where it runs, not at the project root.
- **The two cases are chosen by the alibi file's folder, but the walk starts where Alibi runs.** An alibi file inside a working tree is checked against that tree wherever Alibi runs. An alibi file in no working tree is checked against the folder where Alibi runs, whatever folder it sits in, and when that folder is inside a working tree the alibi file isn't in, the walk reads that tree's ignored files too.
- **A walk reads what git would have left out.** `node_modules/`, build output, and every other ignored folder under the root are project files outside a working tree, so a glob such as `**/*.js` is slower there and matches more, and a glob that reaches a binary file is an error, as it is inside a tree. The README tells people to write the glob for the folders they mean.
- **On Windows, git checks a symlink out as a plain file** when `core.symlinks` is false, so Alibi reads it there as a file whose text is the path of its target.
- **A file's text reaches the terminal.** `Escaped` shows every control character but a tab as the escapes of its bytes, C1 characters such as U+009B included, and a byte that isn't UTF-8 the same way. So it does the bidirectional overrides and isolates (U+202A to U+202E, U+2066 to U+2069) and the line and paragraph separators (U+2028, U+2029), which would let a project file make a match's line read differently from what it holds. `Report` and the errors `CommandLine` writes use it, so a project file, a path, or an alibi file can't move the cursor, set the terminal's title, reorder or break a line, or crash Alibi with an invalid string.

## What the check doesn't do

- **Check a reason beyond two facts about it.** A reason must not be blank, and must not be another alibi's in the same alibi file, once whitespace is collapsed. Whether it holds up for a reader who wasn't there is for review, so a reason such as "same as above" passes.
- **Ignore whitespace inside or at the end of a line,** or match a snippet against part of a line.
- **Say every place of an ambiguous snippet.** Its message gives the first two, which is enough to show that the snippet needs more lines.
- **Tell a path the glob doesn't match from a snippet that occurs nowhere.** Both make the alibi stale, with one message, since the same two remedies fix both.
- **Look further for alibi files.** A bare `alibi` reads only `*.kdl` files directly in `.config/alibi/`, with no folders below it and no search upward.
- **Take more than one glob or pattern in an alibi file,** or flags for the pattern outside the pattern itself.
- **Guard against a document nested past about 41,000 levels.** ferro-kdl's parser calls itself once for each level of children, on a thread with a 256 MiB stack, and a document nested more deeply ends the process with `SIGSEGV`, which no rescue catches. About 160 KB of text can nest that deeply, and [#64](https://github.com/setdef/Alibi/issues/64) measured one that nests 100,000 levels. ferro-kdl's README ("Compatibility") and reference ("Limits") say so. An alibi file is two levels deep, and it is part of the project of whoever runs Alibi, so Alibi sets no limit on its size or depth.
- **Read a file outside the project root,** a file that git ignores, a file inside a submodule, or a file through a symlink.
- **Take an ID from an alibi file or the command line.** An ID is for naming an alibi in a message or a list, and Alibi works it out from the alibi.
- **Print color, or any format but lines of text,** whether it checks or lists.
