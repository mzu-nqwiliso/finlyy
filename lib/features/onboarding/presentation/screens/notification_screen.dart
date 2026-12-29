import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/services/notification_permission_service.dart';
import 'package:finly/core/widgets/app_scaffold.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../controllers/notification_controller.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  late final NotificationController _controller;

  bool _isRefreshingProfile = false;

  bool get _isBusy => _controller.isProcessing || _isRefreshingProfile;

  @override
  void initState() {
    super.initState();

    _controller = NotificationController(
      permissionService: NotificationPermissionService(),
      profileRepository: ref.read(profileRepositoryProvider),
    );
  }

  void _onBackPressed() {
    if (_isBusy) return;

    context.goNamed(
      RouteNames.currencyScreen,
      queryParameters: {'edit': 'true'},
    );
  }

  Future<void> _onLaterPressed() {
    return _handleCompletion(requestNotifications: false);
  }

  Future<void> _onGetNotifiedPressed() {
    return _handleCompletion(requestNotifications: true);
  }

  Future<void> _handleCompletion({required bool requestNotifications}) async {
    if (_isBusy) return;

    final completed = requestNotifications
        ? await _controller.enableNotifications()
        : await _controller.skipNotifications();

    if (!mounted) return;

    if (!completed) {
      final message = _controller.errorMessage;

      if (message != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }

      return;
    }

    setState(() {
      _isRefreshingProfile = true;
    });

    try {
      await ref.read(authSessionControllerProvider).refreshProfile();
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshingProfile = false;
        });
      }
    }
  }

  Widget _buildNotificationItem({required String icon, required String label}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          icon,
          width: 24,
          height: 24,
          colorFilter: ColorFilter.mode(colors.onSurface, BlendMode.srcIn),
        ),
        const SizedBox(width: AppDimensions.spacing12),
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationCard() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacing16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radius4),
      ),
      child: Column(
        children: [
          _buildNotificationItem(
            icon: AppAssets.walletIcon,
            label: 'A new transaction is detected',
          ),

          const SizedBox(height: AppDimensions.spacing24),

          _buildNotificationItem(
            icon: AppAssets.chartPieSliceIcon,
            label: "You're approaching your budget limit",
          ),

          const SizedBox(height: AppDimensions.spacing24),

          _buildNotificationItem(
            icon: AppAssets.calendarIcon,
            label: 'An upcoming payment is due',
          ),

          const SizedBox(height: AppDimensions.spacing24),

          _buildNotificationItem(
            icon: AppAssets.receiptIcon,
            label: 'Your spending summary is ready',
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You can change these settings later.',
          style: textTheme.bodySmall,
        ),

        const SizedBox(height: AppDimensions.spacing12),

        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Later',
                variant: AppButtonVariant.secondary,
                enabled: !_isBusy,
                onPressed: _onLaterPressed,
              ),
            ),

            const SizedBox(width: AppDimensions.spacing12),

            Expanded(
              child: AppButton(
                label: 'Get notified',
                enabled: !_isBusy,
                onPressed: _onGetNotifiedPressed,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppDimensions.spacing16),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && !_isBusy) {
              _onBackPressed();
            }
          },
          child: AppScaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: _isBusy ? null : _onBackPressed,
                    icon: const Icon(Icons.arrow_back),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),

                  Expanded(
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(
                        context,
                      ).copyWith(scrollbars: false),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: AppDimensions.spacing24,
                          bottom: AppDimensions.spacing24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Get notified about what matters',
                              style: textTheme.headlineMedium,
                            ),

                            const SizedBox(height: AppDimensions.spacing24),

                            Text(
                              "We'll notify you when",
                              style: textTheme.titleLarge,
                            ),

                            const SizedBox(height: AppDimensions.spacing12),

                            _buildNotificationCard(),
                          ],
                        ),
                      ),
                    ),
                  ),

                  _buildFooter(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
