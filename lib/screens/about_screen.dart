/// About page: name, logo, description, version and disclaimer.
library;

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/app_logo.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  static const String routeName = '/about';

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            const Center(child: AppLogo(size: 128)),
            const SizedBox(height: 16),
            Text(
              l10n.appTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            if (_version.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                l10n.version(_version),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 24),
            Text(l10n.appDescription, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Text(l10n.notOfficial, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l10n.license, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
