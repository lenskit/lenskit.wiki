## Switching to Git

We have entertained, from time to time, switching to Git.  Last time this came up, we decided not to.

### Pros of Mercurial

- Simpler UI
    - No index to keep track of
    - UI more familiar to users of Subversion/CVS (decreasing concern)
- Superior design in certain respects
    - Branch names are preserved (historical information)
    - Changeset evolutions are awesome, but we can't use them until BitBucket develops support
- Simpler Windows story
- Better Eclipse integration

### Pros of Git

- More mindshare, more widely known
- Better tooling in some respects
    - More tools available
    - IntelliJ's support might be slightly better
    - Eclipse support is official. Not as good as Mercurial yet, but I expect that to change.
- GitHub's issue tracker is better than BitBucket's (milestone progress bars! tags!)
- More people have GitHub accounts
- Even BitBucket seems to be pushing Git over Mercurial
- We can use Travis-CI instead of hosting our own Jenkins
    - Would still need to host Sonar; this can be done on OpenShift
    - Or we could just use Maven reports instead of hooking up to Sonar
    - Would need some care for snapshot deployments
- Better integration with [BinTray](https://bintray.com/)
