LensKit has a concept called *specifications*, embodied in the `SpecHandler` and `Specifiable` interfaces.  This provides a means to configure objects, such as data sources and train-test configurations, using [Typesafe Config](https://github.com/typesafehub/config) (reading configuration from JSON files, properties files, or the human-friendly HOCON format).

## Writing spec handlers

To make it possible to build an object from a specification, create an implementation of the `SpecHandler` interface and annotate the object type with a `@SpecHandlerClass` annotation pointing to the `SpecHandler`.  You have two options here:

-   Create a concrete class implementing the spec handler, that builds an appropriate object.  This is the easiest, but is non-extensible.  In this case, the specification parser will instantiate the handler class and use it to interpret the specification.
-   Create an interface that extends `SpecHandler` to build the root object type (e.g. `DataSource` has `DataSourceSpecHandler`), and multiple implementations of that interface to build different kinds of objects.  Each implementation should be registered with the Java [ServiceLoader](http://docs.oracle.com/javase/8/docs/api/java/util/ServiceLoader.html) as an implementation of the extending interface (**not** `SpecHandler`).  In this case, the specification parser will examine the `type` property of the configuration and find an implementation that claims to handle it via the `handlesType(String)` method.

The `SpecificationContext` is the entry point for parsing object specifications; spec handlers receive the context so they can interpret sub-object specifications.

## Generating specifications

Objects that can be built from specs can implement `Specifiable` to provide a means to convert themselves back into specifications, usuable for round-tripping objects through specifications.  The `toSpecification` method builds up a JSON-like structure (map of strings to numbers, strings, lists, or similarly-structured maps), suitable for  serialization with JSON.simple or parsing with Typesafe's `ConfigFactor.parseMap`.