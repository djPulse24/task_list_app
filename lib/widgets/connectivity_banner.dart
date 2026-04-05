import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/todo_bloc.dart';
import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../config/app_strings.dart';
import '../services/log_service.dart';

class ConnectivityBanner extends StatelessWidget {
  static const String _tag = AppStrings.tagConnectivityBanner;

  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      // Only rebuild when online status actually changes
      buildWhen: (prev, curr) => prev.isOnline != curr.isOnline,
      builder: (context, state) {
        LogService.debug(
          'Connectivity: ${state.isOnline ? AppStrings.online : AppStrings.offline}',
          tag: _tag,
        );
        return _OfflineBanner(visible: !state.isOnline);
      },
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  final bool visible;

  const _OfflineBanner({required this.visible});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppConstants.animationDuration,
      height: visible ? AppConstants.connectedBannerHeight : 0,
      color: AppColors.warning,
      child: visible ? const _BannerContent() : null,
    );
  }
}

class _BannerContent extends StatelessWidget {
  const _BannerContent();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.wifi_off_rounded,
          color: AppColors.onPrimary,
          size: AppConstants.iconSizeStandard,
        ),
        const SizedBox(width: AppConstants.paddingSmall),
        Text(
          AppStrings.offlineMessage,
          style: GoogleFonts.poppins(
            fontSize: AppConstants.fontSizeSmall,
            color: AppColors.onPrimary,
          ),
        ),
      ],
    );
  }
}
