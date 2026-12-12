import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// {@template repository_provider}
/// Takes a `create` function that is responsible for creating the repository
/// and a `child` which will have access to the repository via
/// `RepositoryProvider.of(context)`.
/// It is used as a dependency injection (DI) widget so that a single instance
/// of a repository can be provided to multiple widgets within a subtree.
///
/// ```dart
/// RepositoryProvider(
///   create: (context) => RepositoryA(),
///   child: ChildA(),
/// );
/// ```
///
/// Lazily creates the repository unless `lazy` is set to `false`.
///
/// ```dart
/// RepositoryProvider(
///   lazy: false,
///   create: (context) => RepositoryA(),
///   child: ChildA(),
/// );
/// ```
///
/// Repositories that manage resources which must be disposed
/// can do so via the `dispose` callback.
///
/// ```dart
/// RepositoryProvider(
///  create: (context) => RepositoryA(),
///  dispose: (repository) => repository.dispose(),
///  child: ChildA(),
///);
/// ```
///
/// Use `BlocProvider` for blocs and cubits. `RepositoryProvider` does not
/// subscribe to the state stream, so a widget using `context.select` can
/// read the initial state and miss subsequent updates.
///
/// For example, share an existing cubit with `BlocProvider.value` so the
/// text updates when the count changes.
///
/// ```dart
/// BlocProvider.value(
///   value: counter,
///   child: Builder(
///     builder: (context) {
///       final count = context.select((CounterCubit cubit) => cubit.state);
///       return Text('$count');
///     },
///   ),
/// );
/// ```
/// {@endtemplate}
class RepositoryProvider<T> extends Provider<T> {
  /// {@macro repository_provider}
  RepositoryProvider({
    required super.create,
    void Function(T value)? dispose,
    super.key,
    super.child,
    super.lazy,
  }) : super(dispose: (_, value) => dispose?.call(value));

  /// Takes a repository and a [child] which will have access to the repository.
  /// A new repository should not be created in `RepositoryProvider.value`.
  /// Repositories should always be created using the default constructor
  /// within the [Create] function.
  RepositoryProvider.value({required super.value, super.key, super.child})
    : super.value();

  /// Method that allows widgets to access a repository instance as long as
  /// their `BuildContext` contains a [RepositoryProvider] instance.
  static T of<T>(BuildContext context, {bool listen = false}) {
    try {
      return Provider.of<T>(context, listen: listen);
    } on ProviderNotFoundException catch (e) {
      if (e.valueType != T) rethrow;
      throw FlutterError(
        '''
        RepositoryProvider.of() called with a context that does not contain a repository of type $T.
        No ancestor could be found starting from the context that was passed to RepositoryProvider.of<$T>().

        This can happen if the context you used comes from a widget above the RepositoryProvider.

        The context used was: $context
        ''',
      );
    }
  }
}
