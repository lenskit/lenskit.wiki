Fast Iteration: is it worth it?

## Fastutil Microbenchmarks

I wrote a microbenchmark using JMH that measures fast and slow iteration over a Fastutil `Long2DoubleMap`.   Each operation is a single pass over a 1000-element map.

Results:

| JVM | Fast (ns/op) | Slow (ns/op) |
| :-- | :----------: | :----------: |
| Java 8 | 3141 | 5649 |
| Java 6 | 3225 | 6632 |

Each loop is about 150ns slower on Java 8, and twice as slow on Java 6.

Do we care?

## Rating Iteration Microbenchmarks

When iterating over a bunch of ratings, either from a packed DAO or a CSV file, it is almost a tossup and depends on which JVM is in use whether fast iteration is actually faster.  It seems to be slightly slower on average. 

![CSV reading results](http://i.imgur.com/Mk8bNE2.png)

## Evaluation Timings

I ran some evaluations of a basic FunkSVD recommender (40 features, 125 iterations per feature) with fast iteration turned off (made it equivalent to normal iteration in `PackedPreferenceSnapshot`).

![FunkSVD build times](http://i.imgur.com/skK9hpr.png)

For ML-1M, it take takes about 2 more seconds (<4%) to build each model with fast iteration turned off.