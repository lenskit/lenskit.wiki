## Getting Started with LensKit

Most people who want to work with LensKit will want to use the LensKit libraries to create their own projects, with their own recommenders.  The LensKit libraries make it easier to develop your recommenders and to compare them with world-class implementations of the best-known previously created recommenders, which are already built into LensKit.  This document is focused on getting started building your own LensKit project.

Since LensKit is open source, you can always download the source code and work from there.  However, most users of LensKit will be able to start from the version of LensKit installed in the Maven repository.  With that version you can create your own recommenders and test them against the recommenders built in to LensKit.  You can read about starting with the source code elsewhere in this manual. Here we'll discuss how to use LensKit without having to download the sources.

Most people will initially use LensKit to compare the performance of several different recommender algorithms, to choose the algorithm that will be best for their purposes.  After choosing an algorithm some users will want to deploy it on a web site.  You can read about how to do that on [[LensKit for Web Sites]].  In the current document we focus on getting started with running experiments.

Hint: Many setup problems with LensKit arise from not having a Java Development Kit (JDK) installed, or from not having the JAVA_HOME environment variable set correctly.  Please remember that a JDK is different from a Java Runtime Engine (JRE).

## Creating a Project

The best way to get started with LensKit is to use Maven3 [[http://maven.apache.org|Apache Maven]] (or a [[MavenCompatibleTool|Maven compatible tool]] to automatically figure out and download all of the Java jars your project will need. 

To get started, create a new Maven project in a convenient directory, using Eclipse, NetBeans, or the Maven command-line. (Eclipse instructions are below.)  Start by using an archetype to generate a populated project.  We have created two archetypes: `lenskit-archetype-simple-analysis` for simple one-directory projects, such as a student class project, and `lenskit-archetype-fancy-analysis` to create more sophisticated projects that use the Maven `src` and `target` directory structures appropriately, and that can scale to multiple evaluation and analysis scripts.  

    '''Note''': if you want to use a development version of LensKit, rather than a released version, you will need to clone the [[https://bitbucket.org/grouplens/lenskit|Mercurial repository]] and run `mvn install` on that prior to creating your project. Any `-SNAPSHOT` version requires this.

    '''Note 2''': While LensKit 1.0.2 contains a simple archetype, it isn't particularly well-debugged. We recommend using the development versions of the archetypes until LensKit 1.1 is released.

### From the command-line

To create the project from the command-line use:

{{{
    mvn archetype:generate \
      -DarchetypeGroupId=org.grouplens.lenskit \
      -DarchetypeArtifactId=lenskit-archetype-simple-analysis \
      -DarchetypeVersion=1.1-SNAPSHOT \
      -DinteractiveMode=no \
      -DgroupId=org.your-org \
      -DartifactId=your-directory-name \
      -Dversion=0.1
}}}

The first three definitions are the specification of the archetype you
wish to use to create the new project.  They should all be exactly as
typed above, except possibly for archetypeArtificatId, which should be the simple or fancy archetype, as you prefer, and archetypeVersion, which should be the
current version of the archetype.  (Hint: this is the same as your
current LensKit version.)

The last three definitions are the specification of the new project
you are creating.  In general they can be anything you want.

For cut-and-paste convenience, here's an unformatted version of the same command-line:
{{{
mvn archetype:generate -DarchetypeGroupId=org.grouplens.lenskit -DarchetypeArtifactId=lenskit-archetype-simple-analysis -DarchetypeVersion=1.1-SNAPSHOT -DinteractiveMode=no -DgroupId=org.your-org -DartifactId=your-directory-name -Dversion=0.1
}}}

Maven will run for a while, after which your new-directory-name will
exist, already populated with your new project!

This command will create a new Maven project in `your-directory-name`. 

### From Eclipse

`File / New / Project ...`  In the resulting dialog make sure `Create a simple project` is *unchecked*, so you can choose an archetype.  On the next dialog click the box `Include snapshot archetypes` if you want the latest lenskit archetypes, and filter for `lenskit`.  Choose the lenskit archetype you want to use to create your project.

## Using the Evaluation Plugin

The phases of recommendation, and
the actions that are associated with them in this archetype are:

* lenskit-pre-eval: usually retrieve a dataset.  `get-file.xml` is an ant script that fetches the MovieLens 100K dataset.  Compile any Java files in the source tree.
* lenskit-eval: Run the eval.groovy script to create cross-validation samples, and run the algorithms on 
  the dataset, producing evaluation summaries in csv files. 
* lenskit-post-eval: no default actions; you can do whatever you want to
  do before analysis here.
* lenskit-analysis: run R scripts against the results of the evaluation, 
  producing statistical analyses or graphics files.  Note that part of the analysis requires that the [[http://www.r-project.org/|R statistics package]] be installed, and that ggplot2 be installed inside of R.  LensKit works fine without R: either just run through the `lenskit-eval` stage, or remove the section of the `pom.xml` file generated by the archetype that runs `Rscript`.  You can then process the `.csv` files using Excel, SAS, SPSS, or your favorite analysis tool.  You will need to make sure R is added to your path correctly.  Most Unix users know how do do this; look [[http://www.computerhope.com/issues/ch000549.htm|here for Windows instructions]].  You should restart Eclipse after adding R to your path.

### From the command-line

You can run a crossfolding train-test evaluation of the configured recommenders on the MovieLens 100K data set by changing into the directory you created it in and typing:

    mvn lenskit-analyze -Dgrouplens-mldata-acknowledge=yes

This runs the mvn process through the `analysis` stage of the
lifecycle, which comes after the three evaluation stages of the
project.

If you prefer, you can run the stages independently:

    mvn lenskit-pre-eval -Dgrouplens-mldata-acknowledge-yes

will fetch the dataset,

    mvn lenskit-eval -Dgrouplens-mldata-acknowledge-yes

will fetch the dataset and run the eval script,

    mvn lenskit-post-eval -Dgrouplens-mldata-acknowledge-yes

will fetch the dataset, run the eval script, and do any post eval
operations you wish.

(Needing the acknowledgement every time can be annoying.  See [[ML100K|this page]] for a way to avoid the need.)

### From Eclipse

Select the project you created using the archetype in Package Explorer view.  Right click on it and select Run Configurations ...   Create a new Maven run configuration, and set the directory to the directory of the project, and the goal to `lenskit-analyze`.  Then Run your new configuration.  You can view the PDFs from the `target` directory, though you will have to refresh the directory to see the new files.

## Using the Fancy Archetype

This archetype is to build more sophisticated projects for doing
analysis of recommender algorithms.  The key locations are:

* src/eval: The key scripts that will be run as part of the evaluation.
* target/data: the location of the MovieLens data files, and the crossfolds.
* target/analysis: the location of the data files output by the evaluation, and the `.pdf` charts generated by the R script.

This archetype is for projects that do all three phases, and that
organize the input and output according to maven best practices.  All
of the scripts for the eval are in the src/eval directory.  Each
script takes in some input data, and produces some output data.  The
archetype is intended to be used with the following structure:

* lenskit-pre-eval: gets data into the target/data directory.  The 
  ant script in src/eval/get-data.xml is used to fetch the data.
* lenskit-eval: takes data from the target/data directory and creates
  a set of crossfold datasets also in target/data.  Runs an evaluation
  script in src/eval/eval.groovy, which operates on the crossfold data
  in target/data, and produces output in target/analysis.
* lenskit-analysis: runs an R script, producing more output in target/analysis.

The key user files that you are likely to want to edit are:
* pom.xml: to change the value of grouplens.mldata.acknowledgement, 
  or to change the dataset that is downloaded.
* src/eval/get-data.xml: to change the dataset that is downloaded.  
  May require changes in pom.xml as well.
* src/eval/eval.groovy: to change the lenskit evaluation that is run, 
  perhaps by configuring different recommenders.
* src/eval/chart.R: to change the analysis of the output data in target/analysis,  
  perhaps including the charts that are generated.

This structure fits the Maven model: all input files are in the src
tree, and all generated files are in the target tree, where they may
be cleaned by the clean target.

You can run the fancy archetype the same way as the simple archetype (above) -- though the result files will be put in slightly different places.

### Visualizing Configurations

The eval demo comes with one other interesting feature: it shows you how to generate configuration graphs for your algorithms.  This graph shows how the various
components were plugged together by the dependency injector (grapht)
to create a working recommender.
The configuration graphs are produced as .dot files in the target/analysis directory.  If you install the open source graphviz software you can generate viewable forms of these graphs.  For instance: 
     dot -Tpdf SlopeOne.dot > SlopeOne.pdf
will create a pdf for the SlopeOne configuration.  graphviz is very
powerful, and has many other ways you can view the graphs.

## Configuring and Creating the Recommender

The recommender implementations in LensKit are highly modular to allow their behavior to be customized and to allow individual pieces to be individually replaced. The LensKit recommender engine factory allows the various components of the desired recommender to be configured. The good news is that despite the flexibility, implementing a simple recommender is simple.  The core configuration point is to specify implementations of the necessary RatingPredictor and/or ItemRecommender interfaces. Other parameters and components have reasonable defaults that can be reconfigured via the factory if needed.

After configuring a builder, you also need to configure your data source. The recommendation framework depends on having access to data sources via the RatingDataAccessObject interface.

{{{
#!java
LenskitRecommenderEngineFactory factory = new LenskitRecommenderEngineFactory();
factory.setDAOFactory(new SimpleFileRatingDAO.Factory(fileName));
factory.bind(RatingPredictor.class).to(ItemItemRatingPredictor.class);

/* configure a normalizer and baseline predictor */
factory.bind(UserVectorNormalizer.class, VectorNormalizer.class)
       .to(BaselineSubtractingNormalizer.class);
factory.bind(BaselinePredictor.class)
       .to(ItemUserMeanPredictor.class);

RecommenderEngine engine = factory.create();

/* get the and use the recommender */
Recommender rec = engine.open();
try {
  ItemRecommender irec = rec.getItemRecommender();
  /* get recommendations from irec, or use e.g. getRatingPredictor() */
} finally {
   rec.close();
}
}}}

Once the recommender engine is created, it can be shared across threads, each of which is free to open its own recommender and interact with the system.

[[Manual/Configuration|Configuring LensKit]] has further documentation on how to configure recommenders.

## Further Topics

### API Docs

The [[http://lenskit.grouplens.org/apidocs/|API documentation]] and the [[/browser|sources]] provide more information about how LensKit works and how to use it.

### Configuring Recommenders

There are many parameters provided by the various LensKit recommenders. Consult their JavaDoc for information on their configurable components, and parameters are typically documented in .params packages.

### Maven reference materials

Maven has a fair amount of documentation at its home page. Sonatype has also provided free online access to some books on it:

* [[http://www.sonatype.com/books/mvnex-book/reference/public-book.html|Maven by Example]]
* [[http://www.sonatype.com/books/mvnref-book/reference/public-book.html|Maven: The Complete Reference]]
* [[http://www.sonatype.com/developing-with-eclipse-and-maven-book.html|Developing with Eclipse and Maven]]

### Maven Dependencies

If you prefer to create your maven projects a different way, the necessary dependencies to get started are:

{{{
#!xml
    <dependency>
      <groupId>org.grouplens.lenskit</groupId>
      <artifactId>lenskit-core</artifactId>
      <version>1.0</version>
    </dependency>
    <dependency>
      <!-- to get the k-NN recommenders -->
      <groupId>org.grouplens.lenskit</groupId>
      <artifactId>lenskit-knn</artifactId>
      <version>1.0</version>
    </dependency>
}}}
