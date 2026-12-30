import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Rebuilds whenever either [A] or [B] emits a new state, providing both
/// bloc/cubit instances directly to [builder].
class BlocBuilder2<A extends StateStreamable<S1>, S1,
    B extends StateStreamable<S2>, S2> extends StatelessWidget {
  const BlocBuilder2({
    super.key,
    required this.builder,
  });

  final Widget Function(BuildContext context, A first, B second) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<A, S1>(
      builder: (context, _) {
        return BlocBuilder<B, S2>(
          builder: (context, _) {
            return builder(context, context.read<A>(), context.read<B>());
          },
        );
      },
    );
  }
}

/// Rebuilds whenever [A], [B], or [C] emits a new state, providing all three
/// bloc/cubit instances directly to [builder].
class BlocBuilder3<
    A extends StateStreamable<S1>,
    S1,
    B extends StateStreamable<S2>,
    S2,
    C extends StateStreamable<S3>,
    S3> extends StatelessWidget {
  const BlocBuilder3({
    super.key,
    required this.builder,
  });

  final Widget Function(BuildContext context, A first, B second, C third)
      builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<A, S1>(
      builder: (context, _) {
        return BlocBuilder<B, S2>(
          builder: (context, _) {
            return BlocBuilder<C, S3>(
              builder: (context, _) {
                return builder(
                  context,
                  context.read<A>(),
                  context.read<B>(),
                  context.read<C>(),
                );
              },
            );
          },
        );
      },
    );
  }
}
