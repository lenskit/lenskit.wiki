[sv]: http://lenskit.grouplens.org/maven-site/apidocs/org/grouplens/lenskit/vectors/package-summary.html

LensKit uses [sparse vectors][sv] a lot in its implementation and exposes them via some of the public APIs.  If you're using LensKit, and especially if you are building algorithms for it, you will need to be able to use the sparse vector classes.

## Can I see some code?

```java
// create a vector with valid keys 3, 5, 7
MutableSparseVector msv = MutableSparseVector.create(3, 5, 7);
msv.set(3, 4.0);
msv.set(5, 4.5);
assert msv.get(5) == 4.5;
assert msv.containsKey(5);
// 7 has not been set, so it doesn't exist!
assert !msv.containsKey(7);
assert msv.size() == 2;
msv.set(4, 4.5); // throws IllegalArgumentException, 4 is not a valid key
```

## What are they?

A LensKit sparse vector is a mapping of long keys to double values, much like a Fastutil `Long2DoubleMap`.  It is optimized for performing fast linear algebra operations, low memory use, and good (and predictable) overall efficiency.

There are three main classes involved in the sparse vector API:

`SparseVector`
:   The root class of the sparse vector hierarchy; it provides a read-only API with all the query operations (`containsKey`, `get`, etc.).  It also provides some basic linear algebra and statistical operations (sum, mean, Euclidean length, dot product).

`ImmutableSparseVector`
:   Adds no new methods, but guarantees that the vector will not be modified.  Immutable sparse vectors also cache their lengths, sums, means, etc., so that those operations are fast when repeatedly applied.

`MutableSparseVector`
:   Adds mutation methods (set, add, subtract, multiply, etc.).

## How to I create one?

There are several ways you can create a sparse vector.

From a map:

```java
Map<Long,Double> someMap = /* create a map */;
// create an immutable vector
SparseVector sv = ImmutableSparseVector.create(someMap);
// or a mutable one
MutableSparseVector msv = MutableSparseVector.create(someMap);
```

With some keys, filled with a value:

```java
Set<Long> keys = /* get keys from somewhere */;
MutableSparseVector msv = MutableSparseVector.create(keys, 4.5);
assert msv.size() == keys.size();
// msv now maps every key in keys to 4.5
```

With some valid keys, but empty:

```java
Set<Long> keys = /* get keys from somewhere */;
MutableSparseVector msv = MutableSparseVector.create(keys);
assert msv.size() == 0;
```

