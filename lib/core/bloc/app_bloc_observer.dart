import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Global [BlocObserver] for debugging state lifecycle, transitions, and errors.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      debugPrint('[BLOC-ERROR] ${bloc.runtimeType}: $error\n$stackTrace');
    }
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      debugPrint(
        '[BLOC-CHANGE] ${bloc.runtimeType} '
        '(${change.currentState.runtimeType} -> ${change.nextState.runtimeType})',
      );
    }
  }
}
