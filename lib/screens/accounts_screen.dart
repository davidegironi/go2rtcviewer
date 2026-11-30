/// Accounts page: select/remove Go2RTC accounts; passwords are never displayed.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/server_account.dart';
import '../state/cameras/cameras_cubit.dart';
import '../state/session/session_cubit.dart';
import '../utils/constants.dart';
import '../utils/error_messages.dart';
import '../widgets/app_drawer.dart';
import '../widgets/connection_status.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  static const String routeName = '/accounts';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      endDrawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(l10n.accountsTitle),
        actions: const <Widget>[MenuButton()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: BlocConsumer<SessionCubit, SessionState>(
          listener: (context, state) {
            if (state.status == SessionStatus.login ||
                state.status == SessionStatus.retry) {
              final navigator = Navigator.of(context);
              if (navigator.canPop()) navigator.pop();
            }
          },
          builder: (context, state) {
            if (state.accounts.isEmpty) {
              return Center(child: Text(l10n.noAccounts));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.accounts.length,
              itemBuilder: (context, index) =>
                  _AccountTile(account: state.accounts[index]),
            );
          },
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account});

  final ServerAccount account;

  Future<void> _remove(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.removeAccount),
        content: Text(l10n.removeAccountConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.removeAccount),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<SessionCubit>().remove(account.id);
    if (context.mounted) context.read<CamerasCubit>().refresh();
  }

  Future<void> _select(BuildContext context) async {
    final navigator = Navigator.of(context);
    final error = await context.read<SessionCubit>().select(account.id);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage(AppLocalizations.of(context), error)),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    context.read<CamerasCubit>().refresh();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<CamerasCubit, CamerasState>(
    builder: (context, camerasState) {
      final loadStatus = camerasState.statuses[account.id];
      return Card(
        child: ListTile(
          title: Text(account.url),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(account.username),
              ConnectionStatus(
                status: loadStatus?.status ?? AppAccountStatus.unknown,
                error: loadStatus?.error,
              ),
            ],
          ),
          isThreeLine: true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              IconButton(
                icon: const Icon(Icons.login),
                tooltip: AppLocalizations.of(context).selectAccount,
                onPressed: () => _select(context),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: AppLocalizations.of(context).removeAccount,
                onPressed: () => _remove(context),
              ),
            ],
          ),
        ),
      );
    },
  );
}
