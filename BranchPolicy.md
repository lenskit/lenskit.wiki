## Branching Policy

[git-flow]: http://nvie.com/posts/a-successful-git-branching-model/

On LensKit and Grapht, we use a branching policy based on [git-flow][].  The default branch is used in place of git-flow's `develop` branch, and `stable` takes the place of `master`.  So the default branch is always the current trunk of development, with all completed features merged in.

We therefore have four types of branches:

`default`
:   The main line of new development.

`stable`
:   The current release.

`feature/user-issue-name`
:   A feature-in-progress, to be merged into `default`.

`release/version`
:   Branch for preparing a new release.  These branches only exist for major-minor releases, not bugfix releases (e.g. there is `release/2.1`, but not `release/2.1.1`).  Bug fixes for 2.1.1 will treat `release/2.1` as their stable branch.

`hotfix/release-dscr`
:   A hotfix-in-progress, to be released.

### Developing a New Feature

New features, and bugfixes for the main line of development, are developed in feature branches.  These branches are initiated from the default branch, and are named `feature/<user>-<issue>-description`.  The description should be very short, with words separated by hyphens.  The issue is the ticket number associated with the feature or change, if there is one; if there is no ticket, just name it `feature/user-description`.  The user is just a user identifier, typically your BitBucket username.  It should be short and alphanumeric.

While you are developing the feature, you can push it to either the master repository or your personal fork.  Michael Ekstrand likes pushing to personal forks until the feature is ready for review.

Once the feature is ready for review, push its branch to the master repository, if you have access, and submit a pull request to merge the feature branch into the default branch.  If you do not have write access to the master LensKit repository, push the change to your own fork on BitBucket and submit a pull request for merging into the LensKit default branch.

### Cutting a Release

[mrp]: https://maven.apache.org/maven-release/maven-release-plugin/
[prepare]: https://maven.apache.org/maven-release/maven-release-plugin/

We want the released code to end up on the `stable` branch, while development continues on `default`.  Further, we want the release tag reference the revision `stable`.  Unfortunately, this doesn't work very well with [release:prepare][prepare] from [maven-release-plugin][mrp].  Fortunately, `release:prepare` doesn't do a whole lot, so it isn't too much work to do its work manually.  Also, release branches help keep things clean.

1. When the release is feature-complete, branch the code as `release/version` from `default` (or, for a bugfix release, from `stable`.
2. Prepare the release, with any last-minute bugfixes, on `release/version`.  This includes running `mvn release:prepare` on the release branch.  At the end of this, the release will be tagged on `release/version`, and the Maven version should be X.Y.Z+1-SNAPSHOT.
3. Graft bugfixes from the release version to `default`.
4. Deploy the release from the tag.
5. If the release is a new most-current version of LensKit (e.g. not 2.0.3 when 2.1 has been released), then go to the `stable` branch and merge the `lenskit-VER` tag into `stable`.  At this point, there should be no differences between `stable` and `lenskit-VER`.  Re-tag this version as `lenskit-VER` (overriding the previous tag).
6. Once a release branch will receive no further fixes, close it.

### Creating a Hotfix

If there is a bug we need to fix in the released version of LensKit, this will happen in a branch called `hotfix/<version>-description`.  Branch it off of the `release/VER` branch for the release it's patching and start making the fix(es).  Release happens like it does for a real release from default, except it happens from the hotfix branch and the hotfix branch is closed after release.  Hotfixes also need to be cherry-picked into the `default` branch (with `hg graft`).
