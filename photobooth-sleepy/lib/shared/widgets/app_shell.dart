import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/router/app_router.dart';
import '../../core/router/route_paths.dart';
import '../../features/auth/presentation/session_provider.dart';
import '../../features/photobooth/presentation/capture_session_provider.dart';
import 'app_side_drawer.dart';
import 'floating_bottom_nav.dart';
import 'top_toast.dart';

export 'app_side_drawer.dart' show myMenusProvider;

const _navTabRoutes = {
  RoutePaths.home,
  RoutePaths.templates,
  RoutePaths.photobooth,
  RoutePaths.gallery,
};

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _bodyKey = GlobalKey();
  String? _toast;

  @override
  Widget build(BuildContext context) {
    _listenSessionExpired();

    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final inCameraCapture = widget.location == RoutePaths.photobooth && ref.watch(captureSessionProvider) != null;
    final showFloatingNav = _navTabRoutes.contains(widget.location) && !inCameraCapture && !keyboardOpen;

    return Scaffold(
      body: Stack(
        children: [
          KeyedSubtree(
            key: _bodyKey,
            child: widget.child,
          ),
          if (showFloatingNav)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingBottomNav(location: widget.location),
            ),
          if (_toast != null)
            TopToast(message: _toast!, onClose: () => setState(() => _toast = null)),
        ],
      ),
    );
  }

  void _listenSessionExpired() {
    ref.listen(sessionProvider, (previous, next) {
      if (!next.expired || accessFor(widget.location).requiresAuth) return;
      setState(() => _toast = ApiException.sessionExpiredMessage);
      unawaited(Future.microtask(() => ref.read(sessionProvider.notifier).acknowledgeExpired()));
    });
  }
}
