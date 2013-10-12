LensKit provides a flexible framework for conducting offline evaluations of recommenders. Currently, train-test evaluation of recommender prediction accuracy is supported; in the future, we will be adding additional evaluation capabilities.

## Warm-up Example

Let's start with an example:

```groovy
import org.grouplens.lenskit.knn.item.*
import org.grouplens.lenskit.transform.normalize.*

trainTest {
    dataset crossfold("ml-100k") {
        source csvfile("u.data") {
            delimiter "\t"
            domain {
                minimum 1.0
                maximum 5.0
                precision 1.0
            }
        }
    }

    algorithm("PersMean") {
        bind ItemScorer to UserMeanItemScorer
        bind (UserMeanBaseline, ItemScorer) to ItemMeanRatingItemScorer
    }

    algorithm("ItemItem") {
        bind ItemScorer to ItemItemScorer
        bind UserVectorNormalizer to BaselineSubtractingUserVectorNormalizer
        within (UserVectorNormalizer) {
            bind (BaselineScorer, ItemScorer) to ItemMeanRatingItemScorer
        }
    }

    metric CoveragePredictMetric
    metric RMSEPredictMetric
    metric NDCGPredictMetric

    output "eval-results.csv"
}
```

Save this script in the ML-100K directory as `eval.groovy` and run `lenskit-eval` (included in the LensKit binary distribution).

This script does a few things:

1.  Splits the MovieLens 100K data set into 5 partitions for cross-validation.
2.  Generates predictions for test user/item pairs using two
    algorithms: personalized mean and item-item CF.
3.  Evaluates these two algorithms with three metric families:
    coverage, RMSE, and nDCG.
4.  Writes the evaluation results to `eval-results.csv`, one row for
    each combination of algorithm and fold.

You can then load `eval-results.csv` into R, Excel, LibreOffice, or your favorite data analysis tool to inspect and plot the algorithm performance.  So let's use R and draw a box plot of the per-user RMSE:

```r
library(ggplot2)
library(data.table)
results = data.table(read.csv("eval-results.csv"))
ggplot(results[,list(RMSE=mean(RMSE.ByUser)),by=list(Algorithm,Partition)]) +
    aes(x=Algorithm, y=RMSE) +
    geom_boxplot()
```

![Per-user RMSE](eval-rmse.png)

## Walking through the script

To run an evaluation, you need four basic things:

-   Data to evaluate with.
-   Algorithms to evaluate.
-   Metrics to measure their performance.
-   Somewhere to put the output.

In LensKit, the train-test evaluator builds and tests the algorithms on the data, measures their output with the metrics, and writes the results to a file.  The outer block, `trainTest`, tells LensKit that we want to do a train-test evaluation.  There are other commands as well, but we'll get to those later.

### Input Data

At the beginning of the `trainTest` block, we have the following:

```groovy
dataset crossfold("ml-100k") {
    source csvfile("u.data") {
        delimiter "\t"
        domain {
            minimum 1.0
            maximum 5.0
            precision 1.0
        }
    }
}
```

This piece of code loads the main ratings file from the data set and prepares it for cross-validation.

The first important piece is `dataset`.  It's a directive provided by `trainTest` that adds a data set to the evaluation.  You can have multiple data sets and evaluate on all of them at once.  In fact, under the hood that is what this is doing, because…

The `crossfold` command takes a data set and partitions it for crossfold validation.  The result is actually *N* separate train-test data sets, one for each fold.  The `crossfold` command returns these data sets, and LensKit sees `dataset` is being invoked with a list of data sets and adds them all to the evaluation.

The crossfolder operates on a data source.  In this case it is a CSV file (actually tab-separated, but LensKit calls all delimited text files CSV files).  The file name is `u.data`, the delimiter is `\t`, and it is on a 1–5 star scale with a precision of 1 star (the `domain` block specifies the domain of ratings).

### Specifying the Algorithms

Next comes a pair of `algorithm` blocks specifying the algorithms to test:

```groovy
algorithm("PersMean") {
    bind ItemScorer to UserMeanItemScorer
    bind (UserMeanBaseline, ItemScorer) to ItemMeanRatingItemScorer
}

algorithm("ItemItem") {
    bind ItemScorer to ItemItemScorer
    bind UserVectorNormalizer to BaselineSubtractingUserVectorNormalizer
    within (UserVectorNormalizer) {
        bind (BaselineScorer, ItemScorer) to ItemMeanRatingItemScorer
    }
}
```

Each algorithm has a name (‘PersMean’ and ‘ItemItem’).  The [[algorithm configuration|Configuration]] is based on the concept of *bindings*: binding component interfaces (e.g. `ItemScorer`) to the desired implementations (e.g. `ItemItemScorer` for item-item collaborative filtering).

The personalized mean (PersMean) algorithm operates by computing user and item average offsets from the global rating.  It implements the prediction rule *p(u,i) = μ + bᵢ + bᵤ*, where *μ* is the global mean rating, *bᵢ* is the difference between the item's mean rating and the glob mean, and *bᵤ* is the mean of the differences between the user's rating for each item and that item's mean.  This is done by using `UserMeanItemScorer`, which scores items using a user average, as the `ItemScorer`, and telling it to use the item mean rating as the offset from which to compute user means (the `UserMeanBaseline`).

The item-item CF algorithm (ItemItem) uses standard item-item collaborative filtering.  This is enabled by choosing `ItemItemScorer` as the item scorer implementation.  It then sets up normalization, normalizing the ratings by subtracting item means prior to computing similarities and scores.  This is done by the `UserVectorNormalizer`, which here is configured to subtract a baseline; the baseline, in turn, is set to the item mean rating.  The default settings are used for the rest of the algorithm's parameters, such as similarity function and neighborhood size.

For more on configuring algorithms, see:

-   [[Anatomy of an Algorithm|RecommenderAnatomy]] (describes the core components common to many algorithms, as well as LensKit baselines)
-   [[Configuration]]
-   The documentation for various algorithm families in the [[manual|Manual]]

### Metrics

Next, we set up three metrics:

    metric CoveragePredictMetric
    metric RMSEPredictMetric
    metric NDCGPredictMetric

[org.grouplens.lenskit.eval.metrics.predict]: http://lenskit.grouplens.org/maven-site/apidocs/org/grouplens/lenskit/eval/metrics/predict/package-summary.html

These metrics are each classes in the [org.grouplens.lenskit.eval.metrics.predict][] package.  The `metric` directive takes either a metric instance or a metric class; it will automatically instantiate the class using its default constructor.

Each metric computes some measurement over the recommender's output and adds it to the evaluation output.  Each metric can produce multiple measurements that will appear in separate columns in the output file.  These metrics produce:

-   `CoveragePredictMetric`: coverage and general counting statistics (you'll usually want to include it).  These include:
    -   `NUsers`, the number of users tested
    -   `NAttempted`, the number of predictions attempted
    -   `NGood`, the number of predictions made
    -   `Coverage`, the fraction of attempted predictions actually made
-   `RMSEPredictMetric`: computes the RMSE of predictions with respect to actual user ratings.  It computes both per-user (`RMSE.ByUser`) and global (`RMSE.ByRating`) RMSE.
-   `NDCGPredictMetric`: Computes the nDCG of the prediction output, ranking items by prediction and computing the normalized discounted cumulative gain of this list using the user's rating as each item's gain.

## Old Content

Evaluation is configured using a scripting language built on Groovy. A simple configuration looks a lot like a sectioned key-value configuration file. For more sophisticated evaluation needs, the full power of Groovy is available.

[EvalTask]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/EvalTask.html

Unfortunately, this guide does not yet fully describe all the evaluator's capabilities.  The commands available are all subclasses of [EvalTask][]; you can explore those for more commands and directives.

## Intro & Example

To get started, here is an example configuration that evaluates item-item recommendation on the MovieLens 1M data set:

```groovy
import org.grouplens.lenskit.eval.data.crossfold.RandomOrder

import org.grouplens.lenskit.knn.NeighborhoodSize
import org.grouplens.lenskit.knn.item.*
import org.grouplens.lenskit.knn.user.*
import org.grouplens.lenskit.baseline.*
import org.grouplens.lenskit.transform.normalize.*

def ml100k = crossfold("ml-100k") {
   source csvfile("ml-100k/u.data") {
      delimiter "\t"
      domain {
         minimum 1.0
         maximum 5.0
         precision 1.0
      }
   }
   order RandomOrder
   holdout 10
   partitions 5
}

trainTest("item-item algorithm") {
   dataset ml100k
   
   // Three different types of output for analysis.
   output "eval-results.csv"
   predictOutput "eval-preds.csv"
   userOutput "eval-user.csv"
   
   metric CoveragePredictMetric
   metric RMSEPredictMetric
   metric NDCGPredictMetric
   
   algorithm("ItemItem") {
      // use the item-item rating predictor with a baseline and normalizer
      bind ItemScorer to ItemItemScorer
      bind (BaselineScorer, ItemScorer) to UserMeanItemScorer
      bind (UserMeanBaseline, ItemScorer) to ItemMeanRatingItemScorer
      bind UserVectorNormalizer to BaselineSubtractingUserVectorNormalizer

      // retain 500 neighbors in the model, use 20 for prediction
      set ModelSize to 500
      set NeighborhoodSize to 20

      // apply some Bayesian smoothing to the mean values
      within(BaselineScorer, ItemScorer) {
         set MeanDamping to 25.0d
      }
   }
}
```

[Maven plugin]: http://lenskit.grouplens.org/maven-site/lenskit-eval-maven-plugin

If this is saved in `eval.groovy`, it can be run by running `lenskit-eval` from the binary distribution, the `org.grouplens.lenskit.eval.cli.EvalCLI` class, or the `run-eval` MOJO in the [Maven plugin][].

## Simple Scripts

[EvalTask]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/EvalTask.html

LensKit evaluations operate by running a set of ''tasks'' (the [EvalTask][] interface). In the example above, two tasks are defined; a `crossfold` task and a `trainTest` task.  The `def` assigns the results of the crossfold task to a variable so they can be used later. 

Other Groovy code is permitted inside and before the evaluator block. So a script can import classes and parameters, define variables, query the environment, etc.

## Targets

LensKit eval scripts can also define *targets* to allow complex evaluations to be run in a piecewise fashion.  A target is just like an Ant target: a named sequence of tasks to run.  Targets can also depend on other targets.

Here's a rewrite of the script to use targets:

```groovy
import org.grouplens.lenskit.eval.data.crossfold.RandomOrder

import org.grouplens.lenskit.knn.NeighborhoodSize
import org.grouplens.lenskit.knn.item.*
import org.grouplens.lenskit.knn.user.*
import org.grouplens.lenskit.baseline.*
import org.grouplens.lenskit.transform.normalize.*

// use the target method to define a target
def ml100k = target("crossfold") {
    crossfold("ml-100k") {
        source csvfile("ml-100k/u.data") {
            delimiter "\t"
            domain {
                minimum 1.0
                maximum 5.0
                precision 1.0
            }
        }
        order RandomOrder
        holdout 10
        partitions 5
    }
}

target("evaluate") {
    // require the crossfold target to be run first
    // can also require it by name
    requires ml100k

    trainTest("item-item algorithm") {
        dataset ml100k
   
        // Three different types of output for analysis.
        output "eval-results.csv"
        predictOutput "eval-preds.csv"
        userOutput "eval-user.csv"
   
        metric CoveragePredictMetric
        metric RMSEPredictMetric
        metric NDCGPredictMetric
   
        algorithm("ItemItem") {
            // use the item-item rating predictor with a baseline and normalizer
            bind ItemScorer to ItemItemScorer
            bind (BaselineScorer, ItemScorer) to UserMeanItemScorer
            bind (UserMeanBaseline, ItemScorer) to ItemMeanRatingItemScorer
            bind UserVectorNormalizer to BaselineSubtractingUserVectorNormalizer

            // retain 500 neighbors in the model, use 20 for prediction
            set ModelSize to 500
            set NeighborhoodSize to 20
 
            // apply some Bayesian smoothing to the mean values
            within(BaselineScorer, ItemScorer) {
                set MeanDamping to 25.0d
            }
        }
    }
}
```

### Tasks and Targets

When a task, such as `trainTest` or `crossfold`, is invoked outside of a target, the task is configured and run (with its `execute()` method) immediately, and the value it yields is returned.  When the task is run within a `target` block, its execution is deferred: it is added to the open target's list of tasks, and the task itself is returned.  The tasks's configuration block is run, to set it up, but the `execute()` method is not invoked until the target is executed.

A task is a `Future` of its value.  You can use an unexecuted task as the parameter to a configuration directive, such as `dataset`, so long as that directive is used within a target; the evaluator takes care of supplying the real value once the task has been executed.  This allows the `dataset ml100k` line to work in the target-based example: since the crossfold target is run before evaluate, the task will be executed, and its value supplied, before the evaluate target and its `trainTest` task are executed.

The return value of the `target` method is the last task added to the target.

The default target can be specified with `defaultTarget`.

## Running Evaluations

Evaluations can be run from the command line using the `org.grouplens.lenskit.eval.cli.EvalCLI` class. The `lenskit-package` project, responsible for building the binary distribution, creates a `lenskit-eval` script which runs this class with all of LensKit and its dependencies on the classpath.

The command line runner operates much like a traditional build tool such as Ant or Make: it looks for a configuration file (either `eval.groovy` in the current directory, or the file specified by the `-f` command line option) and reads it to get the targets.  If no targets are defined, the runner terminates; it assumes that the script just executed tasks directly rather than using targets.

To specify specific targets to run, just specify them as command line arguments. All non-option arguments are interpreted as target  names. Specifying no targets tells the evaluator to run the default target, if there are targets and one is defined.

If you have additional directories or JARs containing classes you need for your evaluation, the `-C` option allows you to add them to the classpath.

Run the evaluator CLI with the option `--help` for information on additional command line arguments.

## Configuring Train-Test Evaluators

There are four main parameters to configure for a train-test evaluation:
- The output file (the `output` directive, it takes the name of the output file; files ending in `.gz` will automatically be compressed)
- The data sets
- The algorithms
- The evaluation metrics

### Specifying data sets 

The `dataset` directive adds a data set (or data sets) to the evaluation. In the above example, a crossfold data set is added. A simpler form of the `dataset` directive just specifies test and training sets manually:

```groovy
dataset {
    train "train.csv"
    test "test.csv"
}
```

You can also give a user-visible name to the data set, and set additional input parameters:

```groovy
dataset("simple") {
    train csvfile {
        file "train.csv"
        delimiter "\t"
        domain {
            minimum 1.0
            maximum 5.0
            precision 1.0
        }
    }
    test "test.csv"
}
```

`test "test.csv"` is a shortcut for `test csvfile("test.csv")`.  Parameters are '''not''' shared between test and train sets, so the `domain` specification on the training data does not affect the test data (although the test data domain is typically ignored).

CSV file data sets support several directives:
- `name` is the user-visible name of the data set (defaults to the filename)
- `delimiter` is the field delimiter (defaults to tab)
[PreferenceDomain]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/data/pref/PreferenceDomain.html - `domain` is the[PreferenceDomain][] for the data set
- `file` is the input file

If you specify a string parameter to `csvfile`, it is used as both the name and the file name unless one is overridden in the block. This leads us to another aspect of the configuration: most directives can take a parameter, a block, or both.

## Cross-folding

[CrossfoldTaskBuilder]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/data/crossfold/CrossfoldTaskBuilder.html 
Cross-folding — splitting a single data set into train-test sets — is supported by the `crossfold` task. It takes several parameters (see[CrossfoldTaskBuilder][] for details):

[RandomOrder]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/data/crossfold/RandomOrder.html
[TimestampOrder]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/data/crossfold/TimestampOrder.html

- `source`: the input data
- `partitions`: the number of train-test splits to create.
- `holdout N`: hold out ''N'' items per user.
- `holdoutFraction f`: hold out a fraction ''f'' of each user's items.
- `order`: specify an ordering for user items prior to holdout. Can be either [RandomOrder][] for random splitting or [TimestampOrder][] for time-based splitting.
- `name`: a name for the data source, used for referring to the task & the default output names. The string parameter to the crossfold directive, if provided, sets the name.
- `train`: a format string taking a single integer specifying the name of the training data output files, e.g. `ml-100k.train.%d.csv`. The default is `name + ".train.%d.csv"`. The format string is applied to the number of the partition.
- `test`: same as `train`, but for the test set.

Crossfold tasks also supply a list of train-test data sets from their output. The configuration machinery knows how to use this, so you can use a crossfold task as the argument to a `dataset` directive in a `trainTest` block.

### Wrapping DAOs

The CSV data source allows you provide a wrapper function that will wrap the DAO factories, allowing you to perform transformations of them or augment them with additional data. This is done via a `wrapper` directive:

```groovy
csvfile("ml-10m") {
    file "ml-10m/ratings.dat"
    wrapper {
        return new MyDAOWrapper.Factory(it)
    }
}
```
[Function]: http://lenskit.grouplens.org/apidocs/com/google/common/base/Function.html 
The parameter to `wrapper` is a Groovy closure or [Guava function][Function] that takes the CSV DAO factory as its argument and returns a new DAO factory that should be used instead. When writing it as a Groovy closure, as shown in the example, the base DAO is passed in as the special variable `it`.

### Specifying metrics

[PredictEvalMetric]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/metrics/predict/PredictEvalMetric.html 
The `metric` directive configures a metric to use in evaluating predictions. It accepts either a [PredictEvalMetric][] instance, or a class that implements it.

### Specifying algorithms

[LenskitRecommenderEngineFactory]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/core/LenskitRecommenderEngineFactory.html 
The `algorithm` directive specifies an algorithm to use. It takes the algorithm name as a parameter, and the block configures the algorithm. The `set`, `setComponent`, and `setBuilder` methods of [LenskitRecommenderEngineFactory][] can be used in the block to configure the recommender.

## Dumping graphs

Besides `trainTest`, the LensKit evaluator also supports `dumpGraph` command that writes a GraphViz file diagramming the configuration of an evaluator:

```groovy
dumpGraph {
    output "graph.dot"
    algorithm algoDef
}
```

`algorithm` is both a directive and a function, so you can run it separately and assign its return value to a variable to share an algorithm definition between `trainTest` and `dumpGraph` commands.

The `dumpGraph` command also takes a couple other directives:

`domain`
:   Specifies the preference domain, as in a data source.

`daoType`
:   Specifies the type (class or interface) of DAOs that will be used in the configuration.  This allows configurations of components that depend on subclasses of the DAO to be built and rendered.

## How it works

[EvalScript]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/script/EvalScript.html 
Evaluation scripts are Groovy scripts, compiled as subclasses of [EvalScript][]. Using Groovy's meta-programming support for creating domain-specific languages along with builder objects, they are high-level scripts that can rather easily run evaluations.

[EvalTask]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/EvalTask.html

At the top level, [EvalTask][] classes provide the entry point to configuring a recommender. Commands are registered by name in `META-INF/lenskit-eval/methods/<method>.properties` files on the classpath. For example, the train-test evaluator is registered with the following content in `META-INF/lenskit-eval/methods/trainTest.properties`:

```
task=org.grouplens.lenskit.eval.traintest.TrainTestEvalTask
```

[TrainTestEvalTask]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/traintest/TrainTestEvalTask.html

This tells the configurator that, when looking for a method called `trainTest`, instantiate the task [TrainTestEvalCommand][], configure it using an appropriate constructor, invoke its `execute()` method, and return the output. If the last argument to the method is a closure, it invoked to configure the builder prior to calling `execute()`.

Methods can also be registered for builders; in this case, the `build()` method is called rather than `execute()`.  Also, unlike tasks, builders are always run immediately, even when they are used within a target.

### Configuring builders and tasks

[DefaultConfigDelegate]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/script/DefaultConfigDelegate.html 

When a command is configured with a closure, the closure is invoked with appropriate bridge object as its *delegate*. This delegate is responsible for handing individual directives. The default delegate is [DefaultConfigDelegate][], which resolves directives against the methods of the command using reflection. For a directive `foo`:

- If the value is a future that has not yet completed, schedule the directive to actually be called when the future is available.
- If there exists a `setFoo` method, it is used. Arguments are converted using Groovy's standard conversions; in addition, a single `String` argument can be be converted to a `File` and classes with public no-arg constructors are automatically instantiated.  If no method directly exists, but there is a single-argument `setFoo` whose type has an available builder, the builder is instantiated with the non-closure arguments to the directive, configured with the closure (and a builder delegate), and the method is used.
- If there's an `addFoo`, it is used just as `setFoo`, with one additional rule: if given a single argument which implements `List<X>`, where `X` is the parameter type to `addFoo`, `addFoo` is called multiple times, once with each element of the list. This is how adding the crossfolder as a dataset works, as it produces multiple data sets.
- Otherwise, look for a named builder or task and instantiate it, looking in `META-INF/lenskit-eval/methods` as described above.

Therefore, the JavaDoc for the various builder classes serves as a complete reference to the configuration directives available for any particular class.

[ConfigDelegate]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/script/ConfigDelegate.html 

An alternate delegate can be configured for a builder by annotating the builder class with the [ConfigDelegate][] annotation.

### Locating commands

[BuiltBy]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/script/BuiltBy.html 

If a type is annotated with the [BuiltBy][] annotation, then the configuration engine will attempt to use the builder specified in the annotation to build it when needed (e.g. to fill the argument of a `setFoo` or `addFoo` method).

Builders can also be registered in properties files. The `META-INF/lenskit-eval/builders.properties` file maps class names to builder class names. All files with that path are read from the classpath to locate builders.
