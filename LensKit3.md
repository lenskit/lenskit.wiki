This page is for planning the development of LensKit 3.0.  The [milestone](https://github.com/lenskit/lenskit/milestones/3.0) will collect concrete tickets pertaining to the development.

Things that can be introduced without breaking backwards compatibility, we will try to bring in to a 2.x release.

## Compatability Breaks

- Java 6 will no longer be supported.
- To support recommender component lifecycles ([#456](/issues/456)), recommenders will need to be closed.