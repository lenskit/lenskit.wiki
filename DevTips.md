This page is to collect various random tips, tricks, and bug fixes
that we've figured out for our dev environment.

- [[Developing on Windows|DevOnWindows]]

## Importing into IntelliJ

Most of the LensKit developers use IntelliJ IDEA for developing.  You can import the Gradle project directly into IntelliJ, or use the Gradle `idea` plugin to configure your project.  @elehack has found the `idea` plugin to work a bit better, and has added support for it to the LensKit Gradle configuration.  To use, run `./gradlew :idea`.