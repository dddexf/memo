import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/app_l10n.dart';
import 'empty_state_card.dart';
import 'error_state_card.dart';

class AppAsyncCollectionView<T> extends StatelessWidget {
  const AppAsyncCollectionView({
    super.key,
    required this.value,
    required this.builder,
    required this.emptyTitle,
    required this.emptyMessage,
    this.onRetry,
  });

  final AsyncValue<List<T>> value;
  final Widget Function(BuildContext context, List<T> items) builder;
  final String emptyTitle;
  final String emptyMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (items) {
        if (items.isEmpty) {
          return EmptyStateCard(
            title: emptyTitle,
            message: emptyMessage,
          );
        }
        return builder(context, items);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => ErrorStateCard(
        title: context.tr(en: 'Something went wrong', zh: '出了点问题'),
        message: error.toString(),
        onRetry: onRetry,
      ),
    );
  }
}
