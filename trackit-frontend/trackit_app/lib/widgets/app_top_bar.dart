// lib/widgets/app_top_bar.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_client.dart';
import '../themes/theme_switcher.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final double? netBalance;

  const AppTopBar({super.key, this.netBalance});

  @override
  Size get preferredSize => const Size.fromHeight(65);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;

    final bool isMobile = width < 650;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      height: 65,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF181818) : Colors.white,
        border: Border(
          bottom: BorderSide(
            width: 0.4,
            color: isDark ? Colors.white24 : Colors.black12,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ----------------------------------------------------------
          // LOGO + BRAND TITLE
          // ----------------------------------------------------------
          InkWell(
            onTap: () => context.go("/home"),
            child: Row(
              children: [
                Icon(
                  Icons.all_inclusive,
                  size: 28,
                  color: isDark ? Colors.greenAccent : Colors.green,
                ),
                const SizedBox(width: 10),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "TRACK",
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      TextSpan(
                        text: " • ",
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          color: Colors.greenAccent.shade400,
                        ),
                      ),
                      TextSpan(
                        text: "IT",
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ----------------------------------------------------------
          // RIGHT SIDE MENU
          // Desktop → full menu 
          // Mobile → collapse into hamburger
          // ----------------------------------------------------------
          isMobile ? _mobileMenu(context, isDark) : _desktopMenu(context, isDark),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // DESKTOP MENU (Full layout)
  // ---------------------------------------------------------
  Widget _desktopMenu(BuildContext context, bool isDark) {
    return Row(
      children: [
        TextButton(
          onPressed: (netBalance != null && netBalance! < 0)
              ? () => context.go("/repayment")
              : null,
          child: Text(
            "Repayment",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: (netBalance != null && netBalance! < 0)
                  ? (isDark ? Colors.white : Colors.black)
                  : Colors.grey,
            ),
          ),
        ),

        const SizedBox(width: 8),

        TextButton(
          onPressed: () => context.go("/dashboard"),
          child: Text(
            "Dashboard",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),

        const SizedBox(width: 8),

        TextButton(
          onPressed: () {
            ApiClient.clearToken();
            context.go("/login");
          },
          child: Text(
            "Logout",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),

        const SizedBox(width: 8),

        IconButton(
          onPressed: () => ThemeSwitcher.of(context)!.toggleTheme(),
          icon: Icon(
            isDark ? Icons.light_mode : Icons.dark_mode,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // MOBILE MENU (Hamburger icon → Bottom sheet)
  // ---------------------------------------------------------
  Widget _mobileMenu(BuildContext context, bool isDark) {
    return Row(
      children: [
        IconButton(
          onPressed: () => ThemeSwitcher.of(context)!.toggleTheme(),
          icon: Icon(
            isDark ? Icons.light_mode : Icons.dark_mode,
            size: 22,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),

        // Hamburger icon
        IconButton(
          icon: Icon(Icons.menu, color: isDark ? Colors.white : Colors.black),
          onPressed: () {
            showModalBottomSheet(
              context: context,
              backgroundColor:
                  isDark ? const Color(0xFF202020) : Colors.white,
              builder: (_) {
                return SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        title: const Text("Dashboard"),
                        onTap: () => context.go("/dashboard"),
                      ),
                      ListTile(
                        title: const Text("Repayment"),
                        enabled: netBalance != null && netBalance! < 0,
                        onTap: (netBalance != null && netBalance! < 0)
                            ? () => context.go("/repayment")
                            : null,
                      ),
                      ListTile(
                        title: const Text(
                          "Logout",
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () {
                          ApiClient.clearToken();
                          context.go("/login");
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
