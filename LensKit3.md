This page is for planning the development of LensKit 3.0.  The [milestone](https://github.com/lenskit/lenskit/milestones/3.0) will collect concrete tickets pertaining to the development.

## Focuses

LensKit 3 will focus on providing a *stable*, *usable* platform for recommender systems R&D and education.  A lot of our work will be aimed at improving the long-term stability, usability, and documentation status.

- Reduce the amounts of nonstandard stuff we implement, such as weird data structures and evaluator scripting magic.
- Improve configuration and startup for common use cases
- Make evaluator more easily usable and extensible

## Compatability Breaks

- Java 6 will no longer be supported.  
- Java 7 will still be supported, pending reassessment in the summer. We considered dropping Java 7 support as well, and have a [survey of Java version requirements](https://docs.google.com/spreadsheets/d/1UwOJG89KZvAAv8_Hg0JNxkmizgZzvGa-I7V4uYKNXug/edit?usp=sharing).
- To support recommender component lifecycles ([#456](/lenskit/lenskit/issues/456)), recommenders will need to be closed.
- The short-lived `Vec` family of classes will be removed in favor of vectorz.

## Development Changes

- Pegdown doclet may be used for JavaDoc, to make it easier to write JavaDoc.

## New features

- Better parallelism, using fork-join from Java 7.
- Better error handling ([#722](https://github.com/lenskit/lenskit/issues/722))

## Data Structure Refactoring (proposed)

This is tracked by [#730](https://github.com/lenskit/lenskit/issues/730).

We are considering rewriting sparse vectors to be a structure more like R's data tables ([#472](/lenskit/lenskit/issues/472), [[ReplacingSparseVectors]]).  Instead of a vector with side channels, we will have a table that can have keys for the rows and one or more columns (one of which can be designated as primary).  Columns will support pairwise operations (dot products, etc.).

We may also have the public API methods (in `lenskit-api`) not expose score/predict methods with this interface, and instead put them in LensKit-specific versions.

Let's try to get rid of the entire data structures module.

## New Evaluator

The evaluator will be redone to be driven from the command line and Gradle, and configured via JSON specification files.