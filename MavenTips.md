## Maven tips

This page collects various tips and tricks for Maven usage.

### Running Goals

You can use `mvn plugin:goal`, where `plugin` is the name of the
plugin and `goal` the name of the goal, to run arbitrary Maven
goals. Goals in Maven are the rough equivalent of tasks or targets in
other build systems.

You can also shorten plugin names.  If a plugin is named
`maven-foo-plugin` or `foo-maven-plugin`, you can execute its goal
`bar` with `mvn foo:bar`.

### Configuring Executions

Unfortunately, you cannot run a particular *execution* (specified in
the Maven POM) from the command line.  However, running a goal from
the command line uses the execution ID `default-cli`.  Customizing
this execution in the POM allows you to configure what happens when
the goal is run.
