import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';

class AsyncStateView extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final bool isEmpty;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final VoidCallback? onRetry;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final Widget child;

  const AsyncStateView({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.isEmpty,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.child,
    this.onRetry,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        key: Key('async_loading'),
        child: CircularProgressIndicator(color: Colors.black),
      );
    }
    if (errorMessage != null) {
      return _centeredState(
        icon: Icons.error_outline,
        title: 'Something went wrong',
        message: errorMessage!,
        buttonLabel: onRetry != null ? 'Retry' : null,
        onButtonPressed: onRetry,
      );
    }
    if (isEmpty) {
      return _centeredState(
        icon: emptyIcon,
        title: emptyTitle,
        message: emptyMessage,
        buttonLabel: emptyActionLabel,
        onButtonPressed: onEmptyAction,
      );
    }
    return child;
  }

  Widget _centeredState({
    required IconData icon,
    required String title,
    required String message,
    String? buttonLabel,
    VoidCallback? onButtonPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(icon: icon, title: title, message: message),
          if (buttonLabel != null && onButtonPressed != null) ...[
            const SizedBox(height: 20),
            AppButton(label: buttonLabel, onPressed: onButtonPressed),
          ],
        ],
      ),
    );
  }
}