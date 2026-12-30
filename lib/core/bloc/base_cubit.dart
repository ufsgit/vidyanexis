import 'package:flutter_bloc/flutter_bloc.dart';

/// Base [Cubit] that guards against emitting states after the cubit is closed.
abstract class BaseCubit<S> extends Cubit<S> {
  BaseCubit(super.initialState);

  /// Safely emits [state] only if the cubit is still open.
  void safeEmit(S state) {
    if (!isClosed) {
      emit(state);
    }
  }
}

/// Base [Cubit] for controllers migrated from `ChangeNotifier`.
///
/// Tracks state revisions as an `int` so `BlocBuilder`, `BlocSelector`,
/// `context.watch`, and `AppBlocObserver` work seamlessly while preserving
/// existing getters, methods, and controllers.
abstract class BaseControllerCubit extends BaseCubit<int> {
  BaseControllerCubit() : super(0);

  /// Safely triggers a state emission when controller data changes.
  void notifyListeners() => safeEmit(state + 1);
}
