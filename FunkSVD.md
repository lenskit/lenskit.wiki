## Funk-SVD

[org.grouplens.lenskit.mf.funksvd]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/mf/funksvd/package-summary.html
[FunkSVD]: http://sifter.org/~simon/journal/20061211.html

LensKit provides an implementation of [FunkSVD][], an SVD-like collaborative filtering algorithm that uses gradient descent to learn a matrix factorization.  This code lives in the `lenskit-svd` module, under the [org.grouplens.lenskit.mf.funksvd][] package.

## Quick Start

[FunkSVDItemScorer]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/mf/funksvd/FunkSVDItemScorer.html
[ItemScorer]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/ItemScorer.html

Configuring [`FunkSVDItemScorer`][] as your [`ItemScorer`][] implementation is the main thing to do to use FunkSVD.  There are, of course, other knobs you can tweak as well.  This configuration will train 25 features for 125 iterations each, using the default learning rate and regularization:

```groovy
bind ItemScorer to FunkSVDItemScorer
set FeatureCount to 25
set IterationCount to 125
```


## Configuration Points

As with all LensKit algorithms, the FunkSVD implementation is highly configurable to allow you to experiment with a wide variety of variants and configurations.  This section describes the primary configuration points for customizing the default components that drive the FunkSVD implementation.

[FunkSVDUpdateRule]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/mf/funksvd/FunkSVDUpdateRule.html
[FunkSVDModel]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/mf/funksvd/FunkSVDModel.html
[FunkSVDModelBuilder]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/mf/funksvd/FunkSVDModelBuilder.html
The FunkSVD item scorer uses a [`FunkSVDModel`][], which in turn is built by [`FunkSVDModelBuilder`][].  The model builder JavaDoc is the starting point for discovering most of the configuration points for training the model.  Both the model and the scorer use a [`FunkSVDUpdateRule`][] to do training updates; this component cannot be directly replaced at present, but transitively depends on many of the other configuration variables that control FunkSVD.

