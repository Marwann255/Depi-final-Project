import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/theme/cubit/theme_cubit.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/hero_card.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.userName, this.onExploreTap});

  final String userName;
  final VoidCallback? onExploreTap;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  void _toggleTheme(BuildContext context) {
    try {
      context.read<ThemeCubit>().toggleTheme();
    } catch (_) {
      // ThemeCubit not provided in isolated widget tests.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final iconStyle = IconButton.styleFrom(
      backgroundColor: colors.accentChip,
      foregroundColor: colors.primary,
      fixedSize: const Size(40, 34),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

    return SizedBox(
      height: 290,
      child: Stack(
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.headerGradientStart, colors.headerGradientEnd],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${_greeting()}\n$userName',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'BodoniModa',
                        color: colors.overlayText,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _toggleTheme(context),
                    style: iconStyle,
                    icon: Icon(
                      context.isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 0,
            child: HeroCard(onTap: onExploreTap),
          ),
        ],
      ),
    );
  }
}
