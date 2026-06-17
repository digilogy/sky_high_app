import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/responsive/responsive_typography.dart';
import 'loading_state_view.dart';
import 'error_state_view.dart';
import 'empty_state_view.dart';

/// A unified screen template providing a standardized Scaffold with configurable AppBars,
/// background gradients, SafeAreas, keyboard auto-dismissal, pull-to-refresh,
/// and built-in handlers for Loading, Error, and Empty states.
class BaseScreen extends StatelessWidget {
  /// The main page layout body shown in normal state.
  final Widget body;

  /// Optional prebuilt AppBar. If provided, [title], [actions], and [showBackButton] are ignored.
  final PreferredSizeWidget? appBar;

  /// Page title displayed in the standard fallback AppBar.
  final String? title;

  /// Action buttons rendered in the standard fallback AppBar.
  final List<Widget>? actions;

  /// Whether to display a leading back navigation icon in the standard fallback AppBar.
  final bool showBackButton;

  /// Controls the Loading state switch.
  final bool isLoading;

  /// Message displayed under the progress loader.
  final String? loadingMessage;

  /// Controls whether loading overlays the content dynamically rather than replacing it.
  final bool overlayLoading;

  /// Controls the Error state switch.
  final bool hasError;

  /// The header title of the error state display (defaults to 'Something went wrong').
  final String? errorTitle;

  /// Detailed error explanation message.
  final String? errorMessage;

  /// Callback executing when tapping the Retry button in the error view.
  final VoidCallback? onRetry;

  /// Controls the Empty state switch.
  final bool isEmpty;

  /// The title of the empty state display (defaults to 'No items found').
  final String? emptyTitle;

  /// Text explaining the empty state instructions.
  final String? emptyMessage;

  /// Empty icon displayed above text labels.
  final IconData? emptyIcon;

  /// Callback executed when the action button of the empty view is tapped.
  final VoidCallback? onEmptyAction;

  /// Label text for the action button on the empty view.
  final String? emptyActionText;

  /// Optional pull-to-refresh callback.
  final Future<void> Function()? onRefresh;

  /// Floating Action Button.
  final Widget? floatingActionButton;

  /// Location of the Floating Action Button.
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// Bottom Navigation Bar.
  final Widget? bottomNavigationBar;

  /// Drawer menu.
  final Widget? drawer;

  /// Whether the keyboard should push content up (defaults to true).
  final bool resizeToAvoidBottomInset;

  /// Custom screen background color.
  final Color? backgroundColor;

  /// Custom screen background gradient (defaults to AppColors.backgroundGradient).
  final Gradient? backgroundGradient;

  /// Tap outside text fields to dismiss active keyboard focus.
  final bool tapOutsideToDismissKeyboard;

  /// SafeArea top inset padding (defaults to true).
  final bool safeAreaTop;

  /// SafeArea bottom inset padding (defaults to true).
  final bool safeAreaBottom;

  /// SafeArea left inset padding (defaults to true).
  final bool safeAreaLeft;

  /// SafeArea right inset padding (defaults to true).
  final bool safeAreaRight;

  const BaseScreen({
    super.key,
    required this.body,
    this.appBar,
    this.title,
    this.actions,
    this.showBackButton = true,
    this.isLoading = false,
    this.loadingMessage,
    this.overlayLoading = false,
    this.hasError = false,
    this.errorTitle,
    this.errorMessage,
    this.onRetry,
    this.isEmpty = false,
    this.emptyTitle,
    this.emptyMessage,
    this.emptyIcon,
    this.onEmptyAction,
    this.emptyActionText,
    this.onRefresh,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.drawer,
    this.resizeToAvoidBottomInset = true,
    this.backgroundColor,
    this.backgroundGradient,
    this.tapOutsideToDismissKeyboard = true,
    this.safeAreaTop = true,
    this.safeAreaBottom = true,
    this.safeAreaLeft = true,
    this.safeAreaRight = true,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Resolve body state view hierarchy
    Widget resolvedBody = _buildStateContent(context);

    // 2. Wrap body with Pull-to-refresh if a callback exists
    if (onRefresh != null) {
      resolvedBody = RefreshIndicator(
        onRefresh: onRefresh!,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: resolvedBody,
            ),
          ],
        ),
      );
    }

    // 3. Apply SafeArea constraints
    resolvedBody = SafeArea(
      top: safeAreaTop,
      bottom: safeAreaBottom,
      left: safeAreaLeft,
      right: safeAreaRight,
      child: resolvedBody,
    );

    // 4. Overlay loader if in overlay mode
    if (isLoading && overlayLoading) {
      resolvedBody = Stack(
        children: [
          resolvedBody,
          Container(
            color: Colors.black.withOpacity(0.35),
            child: LoadingStateView(
              message: loadingMessage,
              spinnerColor: Colors.white,
            ),
          ),
        ],
      );
    }

    // 5. Wrap background styling
    final screenBackground = Container(
      decoration: backgroundGradient != null
          ? BoxDecoration(gradient: backgroundGradient)
          : (backgroundColor != null
              ? BoxDecoration(color: backgroundColor)
              : const BoxDecoration(gradient: AppColors.backgroundGradient)),
      child: resolvedBody,
    );

    // 6. Build default custom AppBar if none is explicitly passed
    final resolvedAppBar = appBar ?? _buildDefaultAppBar(context);

    // 7. Auto dismiss keyboard wrapper
    Widget rootContent = Scaffold(
      appBar: resolvedAppBar,
      body: screenBackground,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      backgroundColor: Colors.transparent, // background is styled via container
    );

    if (tapOutsideToDismissKeyboard) {
      rootContent = GestureDetector(
        onTap: () {
          final currentFocus = FocusScope.of(context);
          if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
        },
        child: rootContent,
      );
    }

    return rootContent;
  }

  Widget _buildStateContent(BuildContext context) {
    if (isLoading && !overlayLoading) {
      return LoadingStateView(message: loadingMessage);
    }
    if (hasError) {
      return ErrorStateView(
        title: errorTitle ?? 'Something went wrong',
        message: errorMessage ?? 'An unexpected error occurred. Please try again.',
        onRetry: onRetry,
      );
    }
    if (isEmpty) {
      return EmptyStateView(
        title: emptyTitle ?? 'No items found',
        message: emptyMessage ?? 'This section is currently empty.',
        icon: emptyIcon ?? Icons.folder_open_rounded,
        onAction: onEmptyAction,
        actionText: emptyActionText,
      );
    }
    return body;
  }

  PreferredSizeWidget? _buildDefaultAppBar(BuildContext context) {
    if (title == null) return null;

    return AppBar(
      title: Text(
        title!,
        style: ResponsiveTypography.h3(context, color: Colors.white),
      ),
      leading: showBackButton && Navigator.of(context).canPop()
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            )
          : null,
      actions: actions,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
      ),
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.transparent,
    );
  }
}
