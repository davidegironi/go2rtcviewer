/// Small status label used in account groups and the accounts page.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/error_messages.dart';

class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus({super.key, required this.status, this.error});

  final AppAccountStatus status;
  final AppErrorCode? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = switch (status) {
      AppAccountStatus.ok => Theme.of(context).colorScheme.primary,
      AppAccountStatus.error ||
      AppAccountStatus.noConnection => Theme.of(context).colorScheme.error,
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };
    final text = status == AppAccountStatus.error && error != null
        ? errorMessage(l10n, error)
        : statusMessage(l10n, status);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          status == AppAccountStatus.loading
              ? Icons.sync
              : status == AppAccountStatus.ok
              ? Icons.check_circle_outline
              : Icons.error_outline,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
