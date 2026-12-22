import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/router/app_router.dart';
import '../../core/router/route_paths.dart';
import '../../features/auth/presentation/session_provider.dart';
import 'app_side_drawer.dart';
import 'public_navigation.dart';
import 'top_toast.dart';

export 'app_side_drawer.dart' show myMenusProvider;

/// Kerangka navigasi sebuah halaman.
enum ShellChrome {
  /// Header publik + bar bawah + menu samping publik (landing dan paket web).
  public,

  /// Header publik saja. Sementara untuk halaman yang di web punya header sendiri
  /// (login, daftar, photobooth tamu, hasil) sampai headernya dibuat di tahap B/C.
  publicHeader,

  /// Header 48 px + drawer menu dari `GET /menus/me` (area login web).
  auth,
}

/// Web memasang bar bawah hanya di landing dan paket, untuk guest maupun user login.
const _bottomBarRoutes = {RoutePaths.home, RoutePaths.packages};

/// Kerangka untuk [location] menurut status login.
ShellChrome chromeFor(String location, {required bool loggedIn}) {
  if (_bottomBarRoutes.contains(location)) return ShellChrome.public;
  if (!loggedIn || location == RoutePaths.about) return ShellChrome.publicHeader;
  return ShellChrome.auth;
}

/// Kerangka halaman: header dan navigasi sesuai area, meniru layout web mobile.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  // Isi halaman tidak dibangun ulang saat kerangka berganti (misal sesi berakhir).
  final _bodyKey = GlobalKey();
  String? _toast;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    _listenSessionExpired();

    final chrome = chromeFor(widget.location, loggedIn: session.isLoggedIn);
    final body = Expanded(
      child: KeyedSubtree(
        key: _bodyKey,
        // Header dan bar bawah shell sudah memakai area status bar dan navigasi sistem.
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: chrome == ShellChrome.public,
          child: widget.child,
        ),
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: switch (chrome) {
              ShellChrome.public => [
                  PublicTopBar(location: widget.location),
                  body,
                  PublicBottomBar(location: widget.location),
                ],
              ShellChrome.publicHeader => [PublicTopBar(location: widget.location), body],
              ShellChrome.auth => [AuthTopBar(location: widget.location), body],
            },
          ),
          if (_toast != null)
            TopToast(message: _toast!, onClose: () => setState(() => _toast = null)),
        ],
      ),
    );
  }

  // Di halaman wajib login, guard router yang memindahkan ke login dengan pesan.
  // Di halaman publik (misal photobooth), user tetap di tempat supaya pekerjaannya
  // tidak hilang, cukup diberi tahu lewat pesan di atas layar.
  void _listenSessionExpired() {
    ref.listen(sessionProvider, (previous, next) {
      if (!next.expired || accessFor(widget.location).requiresAuth) return;
      setState(() => _toast = ApiException.sessionExpiredMessage);
      unawaited(Future.microtask(() => ref.read(sessionProvider.notifier).acknowledgeExpired()));
    });
  }
}
