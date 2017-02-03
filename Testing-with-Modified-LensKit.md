When you make changes to LensKit, it's often useful to test them in another experiment project.

There are two main steps to doing this:

1. Deploy LensKit to a local repository.
2. Use the local repository in the experiment.

## Deploying LensKit

The `install` task in LensKit's Gradle build setup will deploy compiled `jar`s to the Maven local repository:

    ./gradlew install

## Using Modified LensKit

Gradle does not consult the local Maven repository by default.  To make it do so, make the following modification:

```groovy
repositories {
    mavenLocal()
    /* other repositories, such as mavenCentral() */
}
```

Then use the `-SNAPSHOT` version of LensKit (e.g. `3.0-SNAPSHOT`) in your dependencies.

If you are using the Gradle plugin, you need to do this twice: once in the `buildscript` block, and one in the main build file content.

The `mavenLocal()` invocation must go *before* others, particularly before the Sonatype snapshot repository, because Gradle uses the first repository that can provide a dependency.

This then causes a problem when you're done testing: if you don't delete the deployed LensKit from `~/.m2/repository`, then it will keep using it even after newer LensKit snapshots are published.

What Michael does is to hide the `mavenLocal()` call behind an option:

```groovy
repositories {
    if (project.findProperty('useMavenLocal') == 'yes') {
        mavenLocal()
    }
}
```

Then, you can create a `gradle.properties` file with the following line:

```properties
useMavenLocal=yes
```

And that will enable using the Maven local repository, and it can easily be disabled later.