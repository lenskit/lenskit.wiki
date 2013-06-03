## Using the LensKit Evaluator

LensKit provides a flexible framework for conducting offline evaluations of recommenders. Currently, train-test evaluation of recommender prediction accuracy is supported; in the future, additional evaluation methods will be added.

Evaluation is configured via Groovy scripts. A simple configuration looks a lot like a sectioned key-value configuration file. For more sophisticated evaluation needs, the full power of Groovy is available.

[Command]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/Command.html

Unfortunately, this guide does not yet fully describe all the evaluator's capabilities.  The commands available are all subclasses of [Command][]; you can explore those for more commands and directives.

## Intro & Example

To get started, here is an example configuration that evaluates item-item recommendation on the MovieLens 1M data set:

```groovy
import org.grouplens.lenskit.RatingPredictor
import org.grouplens.lenskit.eval.data.crossfold.RandomOrder

import org.grouplens.lenskit.knn.item.ItemItemRatingPredictor
import org.grouplens.lenskit.knn.item.ItemSimilarity
import org.grouplens.lenskit.knn.params.NeighborhoodSize
import org.grouplens.lenskit.knn.user.UserSimilarity
import org.grouplens.lenskit.knn.user.UserUserRatingPredictor

import org.grouplens.lenskit.transform.normalize.BaselineSubtractingUserVectorNormalizer
import org.grouplens.lenskit.transform.normalize.MeanVarianceNormalizer
import org.grouplens.lenskit.transform.normalize.UserVectorNormalizer
import org.grouplens.lenskit.transform.normalize.VectorNormalizer

import org.grouplens.lenskit.params.Damping
import org.grouplens.lenskit.baseline.*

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
      bind RatingPredictor to ItemItemRatingPredictor
      bind BaselinePredictor to ItemUserMeanPredictor
      bind VectorNormalizer to MeanVarianceNormalizer
      bind UserVectorNormalizer to BaselineSubtractingUserVectorNormalizer
      within ItemSimilarity set Damping to 100.0d
      set NeighborhoodSize to 30
   }
}
```

The `lenskit-eval` and `lenskit-eval-demo` modules contain further examples of evaluator configuration in their integration tests.

If this is saved in `eval.groovy`, it can be run by running `lenskit-eval` from the binary distribution, or the `org.grouplens.lenskit.eval.cli.EvalCLI` class.

## General Structure

[EvalTask]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/EvalTask.html

LensKit evaluations operate by running a set of ''tasks'' (the [EvalTask][] interface). In the example above, two tasks are defined; a `crossfold` task and a `trainTest` task.  The `def` assigns the crossfold task to a variable so it can be depended on. The last block in the configuration is returned from the Groovy script, and is the task to run. In this example, it is a `trainTest` block, indicating that a train-test evaluation is to be run.

Other Groovy code is permitted inside and before the evaluator block. So a script can import classes and parameters, define variables, query the environment, set up prerequisite tasks, etc., until it finally set up a task to run.

## Running Evaluations

Evaluations can be run from the command line using the `org.grouplens.lenskit.eval.cli.EvalCLI` class. The `lenskit-package` project, responsible for building the binary distribution, creates a `lenskit-eval` script which runs this class with all of LensKit and its dependencies on the classpath.

The command line runner operates much like a traditional build tool such as Ant or Make: it looks for a configuration file (either `eval.groovy` in the current directory, or the file specified by the `-f` command line option) and reads it to get the tasks. If the config script returns a task (which it will do if the last block in your script is a task definition), that is the default task; if no other options are specified, that task will be run.

To specify specific task(s) to run, just specify them as command line arguments. All non-option arguments are interpreted as task names. Specifying no tasks tells the evaluator to run the default task; in most scripts, this is the last task in the file. Specifically, it is the object returned by running the script, if it is a task; Groovy scripts return the result of their last statement or expression, so placing your default task last will achieve this effect.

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
- `holdout f`: hold out a fraction ''f'' of each user's items.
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

[EvalConfigScript]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/config/EvalConfigScript.html 
Evaluation scripts are Groovy scripts, compiled as subclasses of [EvalConfigScript][]. Using Groovy's meta-programming support for creating domain-specific languages along with builder objects, they are high-level scripts that can rather easily rune valuations.

[Command]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/config/Command.html 
At the top level, [Command][] classes provide the entry point to configuring a recommender. Commands are registered by name in `META-INF/lenskit-eval/methods/<method>.properties` files on the classpath. For example, the train-test evaluator is registered with the following content in `META-INF/lenskit-eval/methods/trainTest.properties`:

```
builder=org.grouplens.lenskit.eval.traintest.TrainTestEvalCommand
```

[TrainTestEvalCommand]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/traintest/TrainTestEvalCommand.html 
This tells the configurator that, when looking for a method called `trainTest`, instantiate the builder [TrainTestEvalCommand][], configure it using an appropriate constructor, invoke its `call()` method, and return the output. If the last argument to the method is a closure, it invoked to configure the builder prior to calling `call()`.

### Configuring commands

[ConfigDelegate]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/config/ConfigDelegate.html 
When a command is configured with a closure, the closure is invoked with appropriate bridge object as its ''delegate''. This delegate is responsible for handing individual directives. The default delegate is [ConfigDelegate][], which resolves directives against the methods of the command using reflection. For a directive `foo`:

- If there exists a `setFoo` method, it is used. Arguments are converted using Groovy's standard conversions; in addition, `String`s are allowed to be converted to `File`s and classes with public no-arg constructors instantiated. If no method directly exists, but there is a single-argument `setFoo` whose type has an available builder, the builder is instantiated with the non-closure arguments to the directive, configured with the closure (and a builder delegate), and the method is used.
- If there's an `addFoo`, it is used just as `setFoo`, with one additional rule: if given a single argument which implements `Supplier<List<X>>`, where `X` is the parameter type to `addFoo`, `addFoo` is called multiple times, once with each element of the list. This is how adding the crossfolder as a dataset works, as it produces multiple data sets.
- Otherwise, look for a named builder and instantiate it, looking in `META-INF/lenskit-eval/methods` as described above.

Therefore, the JavaDoc for the various builder classes serves as a complete reference to the configuration directives available for any particular class.
[ConfigDelegate]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/config/ConfigDelegate.html 
An alternate delegate can be configured for a builder by annotating the builder class with the [ConfigDelegate][] annotation.

### Locating commands

[DefaultBuilder]: http://lenskit.grouplens.org/apidocs/org/grouplens/lenskit/eval/config/DefaultBuilder.html 
If a type is annotated with the [DefaultBuilder][] annotation, then the configuration engine will attempt to use the builder specified in the annotation to build it when needed (e.g. to fill the argument of a `setFoo` or `addFoo` method).

Builders can also be registered in properties files. The `META-INF/lenskit-eval/builders.properties` file maps class names to builder class names. All files with that path are read from the classpath to locate builders.
