> This is a draft of a documentation page about how to create algorithms for
> LensKit.  It is probably full of errors and lies.

So you want to create an algorithm for LensKit.  Great!

But where do you start?

LensKit algorithms can be complex beasts.  But it is very possible — and highly
recommended — to build a simple algorithm implementation and let it grow as
needed.

## The `ItemScorer`

When we are building a LensKit *algorithm*, what we are often trying to do is
define a new way to compute scores for items.  There are other interesting
types of algorithms to create, such as new ways of producing recommendation
lists that don't just rank items by score, but even a lot of those reduce to a
method for adjusting item scores.  And once we've built a new scoring method,
it will be a lot easier to build other kinds of algorithms.

[ItemScorer]: http://lenskit.org/apidocs/org/grouplens/lenskit/ItemScorer.html

LensKit computes personalized scores for items with *item scorers*.  These
scorers are defined by classes implementing the [ItemScorer][] interface.

So what we will do is create a new implementation of `ItemScorer`, which can
then be used to score items; these scores can then be turned into rating
predictions by the rating predictor or recommendation lists by the top-*N* item
recommender, and all we have to do is create one class.

## Scoring Items

To get started, we'll create a simple scorer that scores items using the user's
mean rating.  Yes, this kind of scorer already exists in LensKit, but we'll
write a new one to see how it works.

The `ItemScorer` interface has three score methods to make it easier for
applications to compute scores in different contexts.  But they should all
implement the same logic; `AbstractItemScorer` makes this easy by letting us
implement just one method:

```java
public class CustomItemScorer extends AbstractItemScorer {
    public void score(long user, MutableSparseVector scores) {
        // TODO Compute the scores for items and put them in scores
    }
}
```
