/// Main-screen drawer opened by the top-right hamburger button.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../utils/constants.dart';
import 'app_logo.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const AppLogo(size: 64),
                  const SizedBox(height: 12),
                  Text(
                    l10n.appTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(l10n.menuAccounts),
              onTap: () => _go(context, AppRoutes.accounts),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(l10n.menuSettings),
              onTap: () => _go(context, AppRoutes.settings),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.menuAbout),
              onTap: () => _go(context, AppRoutes.about),
            ),
          ],
        ),
      ),
    );
  }

  static void _go(BuildContext context, String route) {
    final navigator = Navigator.of(context);
    navigator.pop(); // close the drawer
    navigator.pushNamed(route);
  }
}

class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.menu),
    tooltip: AppLocalizations.of(context).menuOpen,
    onPressed: () => Scaffold.of(context).openEndDrawer(),
  );
}
