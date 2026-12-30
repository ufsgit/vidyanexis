import 'package:flutter_test/flutter_test.dart';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'package:vidyanexis/core/di/app_blocs.dart';
import 'package:vidyanexis/core/network/app_session_context.dart';

class _TestControllerCubit extends BaseControllerCubit {
  int value = 0;

  void increment() {
    value++;
    notifyListeners();
  }
}

void main() {
  group('BLoC Foundation Tests', () {
    test('BaseControllerCubit increments revision on notifyListeners', () {
      final cubit = _TestControllerCubit();
      expect(cubit.state, 0);

      cubit.increment();
      expect(cubit.value, 1);
      expect(cubit.state, 1);

      cubit.increment();
      expect(cubit.value, 2);
      expect(cubit.state, 2);

      cubit.close();
    });

    test('BaseControllerCubit safeEmit prevents errors after close', () async {
      final cubit = _TestControllerCubit();
      await cubit.close();

      expect(cubit.isClosed, isTrue);
      expect(() => cubit.increment(), returnsNormally);
      expect(cubit.state, 0);
    });

    test('AppSessionContext tracks activeMenuId without BuildContext', () {
      AppSessionContext.setActiveMenuId(12);
      expect(AppSessionContext.activeMenuId, 12);

      AppSessionContext.setActiveMenuId(3);
      expect(AppSessionContext.activeMenuId, 3);
    });

    test('AppBlocs.providers registers all 86 cubit providers', () {
      expect(AppBlocs.providers.length, 86);
    });
  });
}
