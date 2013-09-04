## Branching Policy

[git-flow]: http://nvie.com/posts/a-successful-git-branching-model/

On LensKit and Grapht, we use a branching policy based on [git-flow][].  The default branch is used in place of git-flow's `develop` branch, and `stable` takes the place of `master`.  So the default branch is always the current trunk of development, with all completed features merged in.  Also, we do not currently use release branches, although that might change in the future.

We therefore have four types of branches:

`default`
:   The main line of new development.

`stable`
:   The current release.

`feature/user-issue-name`
:   A feature-in-progress, to be merged into `default`.

`hotfix/release-dscr`
:   A hotfix-in-progress, to be released.

### Developing a New Feature

New features, and bugfixes for the main line of development, are developed in feature branches.  These branches are initiated from the default branch, and are named `feature/<user>-<issue>-description`.  The description should be very short, with words separated by hyphens.  The issue is the ticket number associated with the feature or change, if there is one; if there is no ticket, just name it `feature/user-description`.  The user is just a user identifier, typically your BitBucket username.  It should be short and alphanumeric.

While you are developing the feature, you can push it to either the master repository or your personal fork.  Michael Ekstrand likes pushing to personal forks until the feature is ready for review.

Once the feature is ready for review, push its branch to the master repository, if you have access, and submit a pull request to merge the feature branch into the default branch.  If you do not have write access to the master LensKit repository, push the change to your own fork on BitBucket and submit a pull request for merging into the LensKit default branch.

### Cutting a Release

[mrp]: https://maven.apache.org/maven-release/maven-release-plugin/
[prepare]: https://maven.apache.org/maven-release/maven-release-plugin/

We want the released code to end up on the `stable` branch, while development continues on `default`.  Further, we want the release tag reference the revision `stable`.  Unfortunately, this doesn't work very well with [release:prepare][prepare] from [maven-release-plugin][mrp].  Fortunately, `release:prepare` doesn't do a whole lot, so it isn't too much work to do its work manually.

To make a release of LensKit (everything is orthogonal for Grapht):

~~~~
$ hg status                       # should be clean
$ hg up default                   # start on default branch
$ hg merge stable                 # so dev trunk is p1(release)
$ hg revert -r default --all      # get pristine default sources
$ mvn release:update-versions     # set versions to the new release version
$ edit pom.xml                    # and change the <tag> under SCM
$ hg commit                       # commit updated versions (on stable)
$ hg tag lenskit-<release>        # create tag
$ hg branch default               # re-start the default branch
$ mvn release:update-versions     # set versions to new SNAPSHOT
$ hg commit                       # commit new version numbers on default
~~~~

### Creating a Hotfix

If there is a bug we need to fix in the released version of LensKit, this will happen in a branch called `hotfix/<version>-description`.  Branch it off of `stable`, bump the version to `X.Y.Z-SNAPSHOT`, and start making the fix(es).  Release happens like it does for a real release from default, except it happens from the hotfix branch and the hotfix branch is closed after release.  Hotfixes also need to be cherry-picked or merged into the actual release.
