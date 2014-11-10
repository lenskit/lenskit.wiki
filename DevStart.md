[README]: /lenskit/lenskit

This page describes how to get set up to contribute to LensKit.  The [README][]
has some details on importing and working with the source code, but these
instructions are to get the things needed to be a LensKit contributor.

> **Note:** You do not need to do this if you just want to *use* LensKit in
> your own project.

## Online Accounts

[ml]: https://wwws.cs.umn.edu/mm-cs/listinfo/lenskit

We use GitHub and a mailing list to coordinate LensKit development.

1.  Create a GitHub account, if you don't have one already.
2.  [Fork LensKit](https://github.com/lenskit/lenskit/fork) under your account
    to create a staging location for your changes.
2.  Join the [LensKit mailing list][ml].

## Software

In order to work on the LensKit code, you will need the following software:

[javase]: http://www.oracle.com/technetwork/java/javase/downloads/index-jsp-138363.html
[idea]: http://www.jetbrains.com/idea/

-   A Java development kit.  On Mac and Windows, [download it from Oracle][javase]; on Linux, we recommend installing your distribution's OpenJDK packages.  On Debian or Ubuntu, it's `openjdk-7-jdk`; on Fedora/RHEL/CentOS, it's `java-1.7.0-openjdk-devel`.  Make sure you install the `jdk` or `devel` package so you get the Java compiler.  LensKit is compatible with Java 6, but Java 7 and later work best. Java 8 is fine.

-   A Java development environment.  Most LensKit developers use [IntelliJ IDEA][idea]; the Community Edition is sufficient for the vast majority of LensKit work.  You can also use Eclipse or NetBeans if you prefer, but the primary developers do not have as much experience working with LensKit in those environments, so you may have to figure more things out on your own.

-   Git.  On Linux, this will be in your distribution's `git` package (or something with a similar name).  On recent versions of Mac OS, it is included with the developer command line tools (run `xcode-select --install`), or you can install a newer version with [brew](http://brew.sh).  On Windows, [download it directly](http://git-scm.com/) or use [Chocolatey](http://chocolatey.org/packages/git).

-   On Mac and Windows, [SourceTree](http://www.sourcetreeapp.com/) is a very useful tool for more advanced Git operations.  IntelliJ has good integrated Git support, but some of the developers still turn to SourceTree on a regular basis.

-   Python and [Pandas](http://pandas.pydata.org/) for running some of the integration tests.  On Linux, this can be installed from your distribution (`python-pandas` on Debian/Ubuntu).  On Mac (and Linux), you can install it with `easy_install`: `sudo easy_install pandas`.  On Windows, the easiest way to get it is to install [Anaconda](https://store.continuum.io/cshop/anaconda/), a scientifically-oriented Python distribution. If you do not want the full Anaconda download, use [miniconda](http://conda.pydata.org/miniconda.html) and install Pandas using the `conda` package manager.

    If you do not have Python and/or Pandas installed, the integration tests will be skipped with a warning, so the build will still succeed without this software.  These tests will be run on our CI server, so it's OK to skip them locally.

## Working with the Code

Once you have installed the software, you need to check out the project locally:

1.  Clone the LensKit sources.  We recommend cloning your fork (that you created up in the beginning of these instructions), and adding the main LensKit repository as a second remote.

    In IntelliJ, you can ‘Check out a new project from VCS’.  Enter `https://github.com/<user>/lenskit.git` as the URL (or `git@github.com:<user>/lenskit.git`, if you want to use SSH to talk to GitHub).

    To add the master repostiory as a second remote, use SourceTree or the command line.  On the command line, you can run:

        $ git remote add upstream https://github.com/lenskit/lenskit.git

2.  Make sure you can run the tests.  The `check` Gradle task runs all the tests for LensKit; on the command line, you can run `./gradlew check`.  You can also run this task from IntelliJ's Gradle pane.

3. [Find something to work on](https://github.com/lenskit/lenskit/labels/easy).

4.  Create a branch for your new work.  We do our work in Git branches; see [[BranchPolicy]].  In IntelliJ, you can do this by going to ‘VCS’ → ‘VCS Operations Popup’, choosing ‘Branches’, and finally ‘New Branch’.  Name your branch `feature/user-some-description`.

5.  Make your changes.

6.  Commit the changes, and push them to your fork of LensKit.

7.  Through the GitHub web UI, create a *pull request* asking us to merge changes from your branch to the LensKit `master` branch.

8.  Iterate on the feedback provided in code review.

9.  Once the changes are merged, make sure you have the latest LensKit code.  Switch to the `master` branch on your repository (you can do this with the ‘Branches’ popup in IntelliJ), fetch new changes from the upstream repository (`git fetch upstream`), and merge (`git merge`).  IntelliJ and SourceTree can both help you with this.