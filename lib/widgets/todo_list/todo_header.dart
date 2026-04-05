import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/todo_bloc.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';
import '../../models/user_model.dart';

class TodoHeader extends StatelessWidget {
  final User? user;
  final bool showSearch;
  final TextEditingController searchCtrl;
  final VoidCallback onToggleSearch;
  final VoidCallback onLogout;

  const TodoHeader({
    super.key,
    required this.user,
    required this.showSearch,
    required this.searchCtrl,
    required this.onToggleSearch,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderRow(
              user: user,
              showSearch: showSearch,
              onToggleSearch: onToggleSearch,
              onLogout: onLogout,
            ),
            if (showSearch) _SearchBar(controller: searchCtrl),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Header row
// -----------------------------------------------------------------------------

class _HeaderRow extends StatelessWidget {
  final User? user;
  final bool showSearch;
  final VoidCallback onToggleSearch;
  final VoidCallback onLogout;

  const _HeaderRow({
    required this.user,
    required this.showSearch,
    required this.onToggleSearch,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.paddingLarge,
        AppConstants.paddingMedium,
        AppConstants.paddingMedium,
        AppConstants.paddingSmall,
      ),
      child: Row(
        children: [
          _AppLogo(),
          const SizedBox(width: AppConstants.paddingMedium),
          _AppTitle(username: user?.username),
          IconButton(
            icon: Icon(
              showSearch ? Icons.search_off : Icons.search,
              color: AppColors.textTertiary,
            ),
            onPressed: onToggleSearch,
          ),
          _OverflowMenu(onLogout: onLogout),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// App logo
// -----------------------------------------------------------------------------

class _AppLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppConstants.avatarRadius * 2,
      height: AppConstants.avatarRadius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.accentGradient,
      ),
      child: const Icon(
        Icons.check_circle_rounded,
        color: AppColors.onPrimary,
        size: AppConstants.iconSizeLarge,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// App title + username
// -----------------------------------------------------------------------------

class _AppTitle extends StatelessWidget {
  final String? username;

  const _AppTitle({this.username});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.appName,
            style: GoogleFonts.poppins(
              fontSize: AppConstants.fontSizeAppBar,
              fontWeight: FontWeight.bold,
              color: AppColors.onPrimary,
            ),
          ),
          if (username != null)
            Text(
              '${AppStrings.helloPrefix}$username!',
              style: GoogleFonts.poppins(
                fontSize: AppConstants.fontSizeMedium,
                color: AppColors.textHint,
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Overflow menu
// -----------------------------------------------------------------------------

class _OverflowMenu extends StatelessWidget {
  final VoidCallback onLogout;

  const _OverflowMenu({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: AppColors.textTertiary),
      color: AppColors.primaryLight,
      onSelected: (val) {
        if (val == 'logout') onLogout();
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              const Icon(Icons.logout, color: AppColors.error, size: 18),
              const SizedBox(width: AppConstants.paddingSmall),
              Text(
                AppStrings.logoutButton,
                style: GoogleFonts.poppins(color: AppColors.onPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Search bar
// -----------------------------------------------------------------------------

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;

  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.paddingMedium,
        0,
        AppConstants.paddingMedium,
        AppConstants.paddingSmall,
      ),
      child: TextField(
        controller: controller,
        autofocus: true,
        style: GoogleFonts.poppins(color: AppColors.onPrimary),
        onChanged: (q) =>
            context.read<TodoBloc>().add(SearchTodosEvent(q)),
        decoration: InputDecoration(
          hintText: AppStrings.searchTasks,
          hintStyle: GoogleFonts.poppins(
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: AppColors.textHint.withValues(alpha: 0.5),
                  ),
                  onPressed: () {
                    controller.clear();
                    context.read<TodoBloc>().add(const SearchTodosEvent(''));
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.neutralWithOpacity(0.08),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: AppConstants.paddingMedium,
          ),
        ),
      ),
    );
  }
}
