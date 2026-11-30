/// Navigation drawer opened by the hamburger button in the top-right corner.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../utils/constants.dart';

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
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: Text(l10n.menuCameras),
              selected:
                  ModalRoute.of(context)?.settings.name == AppRoutes.cameraList,
              onTap: () => _go(context, AppRoutes.cameraList),
            ),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(l10n.menuAccounts),
              selected:
                  ModalRoute.of(context)?.settings.name == AppRoutes.accounts,
              onTap: () => _go(context, AppRoutes.accounts),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(l10n.menuSettings),
              selected:
                  ModalRoute.of(context)?.settings.name == AppRoutes.settings,
              onTap: () => _go(context, AppRoutes.settings),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.menuAbout),
              selected:
                  ModalRoute.of(context)?.settings.name == AppRoutes.about,
              onTap: () => _go(context, AppRoutes.about),
            ),
          ],
        ),
      ),
    );
  }

  static void _go(BuildContext context, String route) {
    final navigator = Navigator.of(context);
    final current = ModalRoute.of(context)?.settings.name;
    navigator.pop(); // close the drawer

    if (route == AppRoutes.cameraList) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }
    if (current == route) return;
    if (current == AppRoutes.cameraView) {
      // Popping the video route releases the WebRTC connection via PopScope.
      navigator.popAndPushNamed(route);
    } else {
      navigator.pushNamed(route);
    }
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
