## Recommender Components

LensKit is organized around ''components'', which provide various services related to recommendation. A recommender itself provides many components; [configuring a recommender](Configuration) selects the implementations and parameters of the various components.

## Public Components

[Recommender]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/Recommender.html
[org.grouplens.lenskit]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/package-summary.html
[Mahout]: http://mahout.apache.org

Certain components, defined in the `lenskit-api` module, are commonly provided by many recommender configurations and are considered part of LensKit's public API. These components are accessed via the getter methods on the [Recommender][] interface, and are intended to be implementable without the rest of LensKit (e.g. as a shim on top of [Mahout][]).  Full documentation is available in the JavaDoc for the [org.grouplens.lenskit][] package.

[ItemRecommender]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/ItemRecommender.html
[ItemScorer]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/ItemScorer.html
[RatingPredictor]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/RatingPredictor.html 
[GlobalItemScorer]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/GlobalItemScorer.html
[GlobalRatingPredictor]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/GlobalRatingPredictor.html
[GlobalItemRecommender]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/GlobalItemRecommender.html

  `ItemScorer`::
    An [ItemScorer][] computes user-specific scores for items. These scores represent some concept of relevance or usefulness of the item to the user, with higher scores being more relevant.  The interface itself makes no particular guarantees about the range or interpretation of the scores; the specific implementation that is configured may provide additional guarantees.
  `RatingPredictor`::
    A [RatingPredictor][] is an `ItemScorer` whose scores are predicted preferences, in the same scale as the ratings the system collects from users.  This interface extends `ItemScorer` but adds no additional methods; its presence just indicates additional guarantees about the meaning of the results of the item scorer `score` methods.
  `ItemRecommender`::
    An [ItemRecommender][] recommends items for a user.
  `GlobalItemScorer`::
    The [GlobalItemScorer][] interface is like `ItemScorer`, except it scores items with respect to an item (or set of items) but ''not'' with respect to a user. It, along with related interfaces [GlobalRatingPredictor][] and [GlobalItemRecommender][] are useful for producing global statistic scores for new users, or for doing “people who bought the items in your shopping cart also bought X, Y, or Z” recommendations.

## Internal Components

[LenskitRecommender]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/core/LenskitRecommender.html

In addition to the public components, LensKit also provides many other components that are used in the LensKit implementations of the public components. These components can be accessed with the `get` method on [LenskitRecommender][].

### Baselines

[BaselinePredictor]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/baseline/BaselinePredictor.html

The [BaselinePredictor][] interface provides a ''baseline predictor'', which is like a rating predictor but has a restricted interface (only taking a user rating vector as input) and guarantees that it can generate a prediction for all items.  It is commonly used as a fallback or a normalization for more sophisticated prediction algorithms.
