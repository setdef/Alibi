# The documentation site

How the documentation site is built and published, and why, for the people who change it.

[RDoculous](https://github.com/setdef/RDoculous) builds the site from the repository's Markdown, the Ruby in `lib/`, and the signatures and doc comments in `sig/`, for the last commit and for the highest release of each minor version. Its settings are in [`.config/rdoculous/config.kdl`](../../../.config/rdoculous/config.kdl), and they count for every version. The site's front is the latest release, since readers come to it from the repository.

`rake docs:site`, one of the gate's tasks, builds the whole site into `tmp/site`, and fails on a link that leads nowhere. RDoculous reads what is committed, so commit before you run it. It doesn't fail on a name that has no doc comment: `rake rdoc:coverage` does, with the `rdoc` gem.

While GitHub Pages is on for the repository, with GitHub Actions as its source, GitHub publishes the site: `.github/workflows/docs.yml` calls RDoculous's reusable workflow. The release of RDoculous there is the one in the `Gemfile`.

## Pinning the release

RDoculous's release is pinned in the `Gemfile`, so that the gate and a contributor build with one RDoculous, and `Gemfile.lock` has its checksums. The options weighed:

- **`mise.toml`,** which downloads RDoculous's archive, lost because the project takes it from RubyGems.org, as it takes its other Ruby gems.
- **The `Gemfile`** won. RDoculous has no build for musl or for a Mac with an Intel processor, so a contributor on one of those can install the bundle only without the `check` group, and can't run the gate. Release builds leave that group out.

## When the site is published

The options weighed:

- **On each push to `trunk` and on a tag,** as RDoculous's guide first shows, lost because a release's tag is pushed with a run's token, and GitHub doesn't start a workflow for such a tag, so the site would have no docs of a release until the next push.
- **A job of the CI workflow, after its release job,** as the guide says for a project whose releases a workflow makes, lost because a deployment that fails would turn CI's run red, and the build cop reverts commits for a red run.
- **A workflow of its own, after each CI run that passed,** won. It publishes a release as soon as the run that made it ends, and only after a run that passed.
