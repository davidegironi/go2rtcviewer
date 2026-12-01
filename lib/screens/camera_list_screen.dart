/// Main screen: cameras grouped by account, exact stream names.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/camera.dart';
import '../services/snapshot_service.dart';
import '../state/cameras/cameras_cubit.dart';
import '../state/settings/settings_cubit.dart';
import '../state/viewer/viewer_cubit.dart';
import '../utils/constants.dart';
import '../widgets/account_camera_group.dart';
import '../widgets/app_drawer.dart';
import 'camera_view_screen.dart';

class CameraListScreen extends StatefulWidget {
  const CameraListScreen({super.key});

  static const String routeName = '/cameralist';

  @override
  State<CameraListScreen> createState() => _CameraListScreenState();
}

class _CameraListScreenState extends State<CameraListScreen> {
  final SnapshotService snapshots = GetIt.instance.get<SnapshotService>();
  late final TextEditingController _filterController;
  final FocusNode _filterFocusNode = FocusNode();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _filterController = TextEditingController(
      text: context.read<SettingsCubit>().state.cameraFilter,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_loaded && mounted) {
        _loaded = true;
        context.read<CamerasCubit>().ensureLoaded();
      }
    });
  }

  @override
  void dispose() {
    _filterController.dispose();
    _filterFocusNode.dispose();
    super.dispose();
  }

  Future<void> _open(List<Camera> cameras, int index) async {
    _filterFocusNode.unfocus();
    await Navigator.of(context).pushNamed(
      AppRoutes.cameraView,
      arguments: CameraViewArguments(cameras: cameras, index: index),
    );
    if (mounted) {
      _filterFocusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      endDrawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () => context.read<CamerasCubit>().refresh(),
          ),
          const MenuButton(),
        ],
      ),
      body: SafeArea(
        child: BlocListener<ViewerCubit, ViewerState>(
          // Capture completes before the viewer returns to its initial state.
          listenWhen: (previous, current) =>
              previous != current && current.status == ViewerStatus.initial,
          listener: (context, state) {
            if (state.status == ViewerStatus.initial && _loaded) {
              setState(() {});
            }
          },
          child: BlocConsumer<SettingsCubit, AppSettings>(
            listenWhen: (previous, current) =>
                previous.cameraFilter != current.cameraFilter,
            listener: (context, settings) {
              if (_filterController.text != settings.cameraFilter) {
                _filterController.value = TextEditingValue(
                  text: settings.cameraFilter,
                  selection: TextSelection.collapsed(
                    offset: settings.cameraFilter.length,
                  ),
                );
              }
            },
            builder: (context, settings) => Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: TextField(
                    controller: _filterController,
                    focusNode: _filterFocusNode,
                    decoration: InputDecoration(
                      labelText: l10n.cameraFilter,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onTapOutside: (_) => _filterFocusNode.unfocus(),
                    onChanged: context.read<SettingsCubit>().setCameraFilter,
                  ),
                ),
                Expanded(
                  child: BlocBuilder<CamerasCubit, CamerasState>(
                    builder: (context, state) {
                      if (state.accounts.isEmpty) {
                        return Center(child: Text(l10n.noAccounts));
                      }
                      final filter = settings.cameraFilter.toLowerCase();
                      return RefreshIndicator(
                        onRefresh: context.read<CamerasCubit>().refresh,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(12),
                          itemCount: state.accounts.length,
                          itemBuilder: (context, index) {
                            final account = state.accounts[index];
                            final cameras = context
                                .read<CamerasCubit>()
                                .camerasFor(account.id)
                                .where(
                                  (camera) => camera.name
                                      .toLowerCase()
                                      .contains(filter),
                                )
                                .toList();
                            return AccountCameraGroup(
                              account: account,
                              state: state,
                              cameras: cameras,
                              snapshots: snapshots,
                              viewMode: settings.cameraViewMode,
                              emptyMessage: filter.isEmpty
                                  ? null
                                  : l10n.noMatchingCameras,
                              onOpen: (cameraIndex) =>
                                  _open(cameras, cameraIndex),
                              onRetry: () => context
                                  .read<CamerasCubit>()
                                  .loadAccount(account),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
