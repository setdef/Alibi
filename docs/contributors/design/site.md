# The documentation site

How the site is built and published, for the people who change it.

[RDoculous](https://github.com/setdef/RDoculous) builds it from the repository's Markdown and the signatures in `sig/` and leaves out `sig/_internal/`, so the reference has only the [public names](check.md#public-names).

`docs.yml` publishes the site after each Build run that passed. A tag can't start it, because a release is tagged with a workflow's token, and GitHub starts no workflow for that. It isn't a job of `build.yml`, because a failed deployment would then turn the build red, and the build cop reverts commits for that.
