import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../widgets/profile_avatar.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(AppStrings.profile, style: AppTypography.heading3)),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is! AuthAuthenticated) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = state.user;
          return SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Column(children: [
              ProfileAvatar(
                  imageUrl: user.photoUrl,
                  name: user.displayName,
                  radius: 50),
              SizedBox(height: 16.h),
              Text(user.displayName, style: AppTypography.heading3),
              SizedBox(height: 4.h),
              Text(user.email,
                  style: AppTypography.body2
                      .copyWith(color: AppColors.textSecondaryLight)),
              SizedBox(height: 32.h),
              ListTile(
                leading: const Icon(Icons.person_outline,
                    color: AppColors.primary),
                title: Text(AppStrings.editProfile,
                    style: AppTypography.body1),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined,
                    color: AppColors.primary),
                title: Text(AppStrings.notifications,
                    style: AppTypography.body1),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.info_outline,
                    color: AppColors.primary),
                title:
                    Text(AppStrings.about, style: AppTypography.body1),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              SizedBox(height: 32.h),
              OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text(AppStrings.signOut),
                      content: const Text(
                          'Are you sure you want to sign out?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text(AppStrings.cancel)),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context
                                .read<AuthBloc>()
                                .add(AuthSignOutRequested());
                          },
                          child: Text(AppStrings.signOut,
                              style:
                                  TextStyle(color: AppColors.error)),
                        ),
                      ],
                    ),
                  );
                },
                icon: Icon(Icons.logout, color: AppColors.error),
                label: Text(AppStrings.signOut,
                    style: AppTypography.button
                        .copyWith(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.error)),
              ),
            ]),
          );
        },
      ),
    );
  }
}