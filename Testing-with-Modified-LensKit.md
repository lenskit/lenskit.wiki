When you make changes to LensKit, it's often useful to test them in another experiment project.

There are two main steps to doing this:

1. Building LensKit into a directory where it can be used as dependencies.
2. Use that directory in your project.

## Building LensKit

The `installForTesting` task in LensKit's Gradle build setup will create a Maven repository under `build/lenskit-current-repo` that contains LensKit built from your current source directory:

    ./gradlew installForTesting

You can also run this task from the IntelliJ 'Gradle' pane.

## Using the Modified LensKit

Copy the `lenskit-current-repo` directory (under `build`) to your project (e.g. LensKit experiment) where you want to use the test version of LensKit.

Then add the following code to your `build.gradle`:
```groovy
repositories {
    /* Use local version of LensKit. This needs to be the first repository. */
    maven {
        url project.uri('lenskit-current-repo')
    }
    /* other Maven repositories such as mavenCentral() */
}
```

Then use the `-SNAPSHOT` version of LensKit (e.g. `3.0-SNAPSHOT`) in your dependencies.

If you are using the Gradle plugin, you need to do this twice: once in the `buildscript` block, and one in the main build file content.

Now LensKit will use your custom repository.  Whenever you need to update your custom LensKit version, just rerun the `installForTesting` task and copy the results into project or experiment's `lenskit-current-repo` directory.