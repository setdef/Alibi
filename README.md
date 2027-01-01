# Alibi

Fail your build until every lint suppression has a written reason.

[![Release](https://img.shields.io/github/v/release/setdef/Alibi?sort=semver&color=e8a33d)](https://github.com/setdef/Alibi/releases/latest) [![Build](https://img.shields.io/github/actions/workflow/status/setdef/Alibi/build.yml?branch=trunk&label=build&logo=githubactions&logoColor=white)](https://github.com/setdef/Alibi/actions/workflows/build.yml?query=branch%3Atrunk) [![License: MIT](https://img.shields.io/github/license/setdef/Alibi?color=57606a)](#license) [![Platforms: macOS, Linux, Windows](https://img.shields.io/badge/platforms-macOS%20%7C%20Linux%20%7C%20Windows-0e7490)](#compatibility) [![Works with any language](https://img.shields.io/badge/works%20with-any%20language-c2255c)](#compatibility)  
[![Docs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Falibi.setdef.com%2Fdocs%2Fllms.txt&search=v%5Cd%2B%5C.%5Cd%2B%5C.%5Cd%2B&label=docs&color=1d4ed8&logo=readthedocs&logoColor=white)](https://alibi.setdef.com/docs/) [![For agents: llms.txt](https://img.shields.io/badge/for%20agents-llms.txt-6d28d9?logo=markdown&logoColor=white)](https://alibi.setdef.com/docs/llms.txt) [![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/alibi/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/alibi/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/alibi/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

Your linter catches a mistake. Your coding agent adds a `# noqa`, an `#[allow(...)]`, or a `@SuppressWarnings`, and the build goes green. Nobody fixed the code, and nobody said why.

Alibi is a command-line tool that fails that build, and makes the agent answer for its shortcut, one question at a time. What did you try? What went wrong with it? Haven't tried anything? Stop here, and try. So the agent stops, thinks again, and fixes the code.

When no fix works, its answers become an *alibi*: what it tried, what proves the suppression is necessary, why no fix works, and why it has to be there. You review the alibi in the diff, like any other change.

Alibi works with any linter and any language, because you say what to ban with a regular expression. Ban a comment, a setting such as `Enabled: false`, or a function you never want called.

## How Alibi compares

- **Agents stop being lazy.** With [ESLint](https://eslint.org/) alone, a coding agent can silence an error with one comment and commit. With Alibi, your build fails, and the agent faces four questions that send it back to fix the code.
- **`-- x` is no excuse.** With [RuboCop](https://docs.rubocop.org/rubocop/latest/cops_style.html#styledisablecopswithinsourcecodedirective) or [ESLint's comments plugin](https://eslint-community.github.io/eslint-plugin-eslint-comments/rules/require-description.html), that passes for a reason. Alibi asks what you tried, what proves you need it, and why no fix works.
- **No amnesty.** With ESLint's [bulk suppressions](https://eslint.org/docs/latest/use/suppressions), one command excuses every error you have. With Alibi, each suppression needs a reason.
- **Excuse one line, catch the next.** With `grep` in your build, one legitimate exception means skipping the whole file. With Alibi, it means one alibi.
- **One tool for all of them.** With linter settings, you police each linter separately. With Alibi, you cover every linter, type checker, and compiler, in any language.

## Example

A TypeScript project has a mixin, a function that adds a field to any class you give it. [typescript-eslint](https://typescript-eslint.io/rules/no-explicit-any/) reports the `any` in its types, so an agent switched that rule off with a comment. Alibi catches it:

<!--
SPDX-SnippetBegin
SPDX-SnippetCopyrightText: 2026 setdef
SPDX-License-Identifier: MIT-0
-->

```console
$ alibi
.config/alibi/eslint-disable-never.kdl: failed: 1 match in 1 file: fix the code, or run alibi add .config/alibi/eslint-disable-never.kdl PATH:LINE for each match with no alibi
src/timestamped.ts:1: type Constructor = new (...args: any[]) => object; // eslint-disable-line @typescript-eslint/no-explicit-any
```

This suppression has to stay, so the agent runs `alibi add`, which asks four questions and writes the answers as an alibi:

```kdl
alibi "src/timestamped.ts" {
    id "01627f4"
    snippet #"""
        type Constructor = new (...args: any[]) => object; // eslint-disable-line @typescript-eslint/no-explicit-any
        """#
    tried #"""
        Replaced any[] with unknown[], then with never[]. The compiler rejects both with error TS2545.
        """#
    evidence #"""
        TypeScript's documentation says a mixin's constructor takes "a single rest argument of type any[]":
        https://www.typescriptlang.org/docs/handbook/release-notes/typescript-2-2.html
        """#
    unfixable #"""
        The compiler accepts no other type here, and this project can't change the compiler.
        """#
    reason #"""
        Timestamped is a mixin, so TypeScript makes its base class take any[]. Nothing here reads those arguments.
        """#
}
```

Then the check passes:

```console
$ alibi
.config/alibi/eslint-disable-never.kdl: passed: 1 match in 1 file, each with its alibi
```

<!-- SPDX-SnippetEnd -->

## Compatibility

| | Details |
| - | - |
| macOS | 26 or later, on Apple silicon |
| Linux | x86-64 with glibc 2.28 or later (such as Debian 10), ARM64 with glibc 2.39 or later (such as Ubuntu 24.04), or either one with musl 1.2.5 or later and the `libgcc` package (such as Alpine 3.20) |
| Windows | 11 or later, on x64 |
| Ruby | You don't need it. Each build includes the Ruby that Alibi runs on. |
| RubyGems | If you install with `bundle add`, every Linux computer that runs Bundler in your project needs 3.3.21 or later. Debian 12, Ubuntu 22.04, and AlmaLinux 9 come with an older one. |
| Your files | Any language, as UTF-8 text, under the folder where you run Alibi. A glob matches files that Git ignores too, but it skips `.git`, `node_modules`, and, at the top of the project, `vendor`, `tmp`, and `target`, unless it names the folder. |
| Your patterns | Ruby regular expressions that Ruby can match in linear time. Alibi refuses any other, such as one with a back-reference, because it could hang your build. |

## Installation

Add Alibi to your project the way you add any other development tool:

| Your project | Install | Run |
| - | - | - |
| JavaScript or TypeScript | `npm install --save-dev @setdef/alibi` | `npx alibi` |
| Python | `uv add --dev setdef-alibi` | `uv run alibi` |
| Ruby | `bundle add alibi --group development` | `bundle exec alibi` |
| Any other, with [mise](https://mise.jdx.dev/) | `mise use 'github:setdef/Alibi[strip_components=1,bin_path=.]'` | `mise exec -- alibi` |

Everyone who installs your project's dependencies then has Alibi too.

This page writes `alibi` for short. Type your project's command from the last column in its place, such as `npx alibi init` for `alibi init`.

## Usage

<!--
SPDX-SnippetBegin
SPDX-SnippetCopyrightText: 2026 setdef
SPDX-License-Identifier: MIT-0
-->

### Ban a pattern

At the top of your project, say which files to check, and what to ban in them:

```sh
alibi init .config/alibi/eslint-disable-never.kdl "--files=src/**/*.ts" "--pattern=eslint-disable-next-line.*\n.*|eslint-disable"
```

Your editor opens and asks what you're banning, and why. Alibi writes it all to an alibi file, which you commit. You can also start from a [ready-made one](https://github.com/setdef/Alibi/tree/trunk/examples/alibi).

### Answer for each suppression

Run `alibi` to list the suppressions. Fix the code where you can. For the rest, run:

```sh
alibi add .config/alibi/eslint-disable-never.kdl
```

Alibi asks its questions about each one in your editor. A coding agent gets them one at a time in what the command prints.

### Add Alibi to your build

Run `alibi` in your build, after the step that installs your project's dependencies. A suppression without an alibi fails the build.

### Update alibis when the code changes

When the code that an alibi excuses changes, the build fails again. Remove the alibis that no longer match, then answer for the suppressions that are left:

```sh
alibi remove .config/alibi/eslint-disable-never.kdl --stale
alibi add .config/alibi/eslint-disable-never.kdl
```

<!-- SPDX-SnippetEnd -->

## Documentation

- The [documentation site](https://alibi.setdef.com/docs/) has the documentation of the latest release.
- The [command-line reference](https://github.com/setdef/Alibi/blob/trunk/docs/reference/cli.md) has every command, flag, and exit status. In a terminal, `alibi --help` and `alibi add --help` print shorter versions.
- The [examples](https://github.com/setdef/Alibi/tree/trunk/examples/alibi) each say what they ban, why, and what they leave out.
- The [glossary](https://github.com/setdef/Alibi/blob/trunk/docs/glossary.md) defines the words in Alibi's messages.
- The [changelog](https://github.com/setdef/Alibi/blob/trunk/CHANGELOG.md) lists what changed in each release.

## Reporting problems

Ask questions and report problems on the [Alibi forum](https://forum.setdef.com/c/alibi). For a problem, include the command line, everything it printed, and the output of `alibi --version`. If Alibi missed something, or found something it shouldn't have, include the pattern and the line of code.

## Contributing

[CONTRIBUTING.md](https://github.com/setdef/Alibi/blob/trunk/CONTRIBUTING.md) has the project's working rules, and says how to run the tests and the quality checks.

## License

Alibi is under the [MIT license](https://github.com/setdef/Alibi/blob/trunk/LICENSE), and its documentation is under [CC-BY-4.0](https://github.com/setdef/Alibi/blob/trunk/LICENSES/CC-BY-4.0.txt). The files in `examples/alibi/` and the examples on this page are under [MIT-0](https://github.com/setdef/Alibi/blob/trunk/LICENSES/MIT-0.txt), so you can copy them into your project without a notice.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

All of Alibi (its code, tests, examples, and documentation, this README included) was requested. In place of review, the project's rules require each change to pass tests that run every line and branch, type checks, linters, a minimum score for code quality, and Alibi's check of the project's suppressions. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
