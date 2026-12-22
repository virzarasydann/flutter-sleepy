import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_settings.dart';
import '../../../shared/widgets/status_view.dart';
import '../../templates/domain/template.dart';
import '../../templates/presentation/template_picker_sheet.dart';
import '../../templates/presentation/templates_provider.dart';
import '../data/photo_camera.dart';
import '../domain/capture_session.dart';
import 'capture_session_provider.dart';
import 'widgets/camera_preview.dart';
import 'widgets/countdown_overlay.dart';
import 'widgets/slot_strip.dart';

/// Pilihan timer dalam detik; 0 berarti langsung jepret.
const timerOptions = [0, 3, 5, 10];
const defaultTimerSeconds = 3;

/// Layar photobooth untuk guest dan member: pilih template, lalu foto per slot.
///
/// [templateId] dari query `?template=` berarti user baru saja memilih template itu.
/// Tanpa query, sesi yang sedang berjalan (bila ada) dilanjutkan apa adanya.
class PhotoboothScreen extends ConsumerWidget {
  const PhotoboothScreen({super.key, this.templateId});

  final String? templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(captureSessionProvider);
    final wanted = templateId;

    if (wanted != null && session?.template.id != wanted) {
      return _StartFromTemplateId(templateId: wanted);
    }
    if (session == null) return const _ChooseTemplateView();
    return _CaptureView(key: ValueKey(session.template.id));
  }
}

class _ChooseTemplateView extends StatelessWidget {
  const _ChooseTemplateView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Photobooth')),
      body: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TemplatePickerSheet(
          onSelected: (template) => context.go(RoutePaths.photoboothWithTemplate(template.id)),
        ),
      ),
    );
  }
}

/// Mencari template dari katalog lalu memulai sesi baru untuknya.
class _StartFromTemplateId extends ConsumerStatefulWidget {
  const _StartFromTemplateId({required this.templateId});

  final String templateId;

  @override
  ConsumerState<_StartFromTemplateId> createState() => _StartFromTemplateIdState();
}

class _StartFromTemplateIdState extends ConsumerState<_StartFromTemplateId> {
  bool _starting = false;

  @override
  Widget build(BuildContext context) {
    final templates = ref.watch(templatesProvider);

    Widget body = const Center(child: CircularProgressIndicator());
    templates.when(
      loading: () {},
      error: (error, _) {
        body = StatusView.error(error, onRetry: () => ref.invalidate(templatesProvider));
      },
      data: (items) {
        PhotoboothTemplate? found;
        for (final item in items) {
          if (item.id == widget.templateId) found = item;
        }
        if (found == null || !found.hasSlots) {
          body = StatusView(
            icon: Icons.collections_outlined,
            title: found == null ? 'Template tidak tersedia' : 'Template belum punya slot foto',
            message: found == null ? 'Template ini tidak ada atau tidak boleh dipakai akun ini.' : null,
            actionLabel: 'Pilih Template Lain',
            onAction: () => context.go(RoutePaths.photobooth),
          );
        } else if (!_starting) {
          // Sesi baru dimulai setelah frame ini; mengubah provider saat build tidak diizinkan.
          _starting = true;
          final template = found;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) ref.read(captureSessionProvider.notifier).start(template);
          });
        }
      },
    );

    return Scaffold(appBar: AppBar(title: const Text('Photobooth')), body: body);
  }
}

class _CaptureView extends ConsumerStatefulWidget {
  const _CaptureView({super.key});

  @override
  ConsumerState<_CaptureView> createState() => _CaptureViewState();
}

class _CaptureViewState extends ConsumerState<_CaptureView> with WidgetsBindingObserver {
  late final PhotoCamera _camera;
  CameraViewState _cameraState = CameraViewState.opening;
  String? _failureMessage;
  List<CameraLens> _lenses = const [];
  CameraLens _lens = CameraLens.front;
  int _timerSeconds = defaultTimerSeconds;
  int? _countdown;
  Timer? _countdownTimer;
  bool _shooting = false;

  // Menandai pembukaan kamera terbaru; hasil pembukaan lama diabaikan.
  int _openGeneration = 0;

  // True setelah aplikasi benar-benar ditinggalkan (misal ke pengaturan),
  // bukan sekadar dialog izin yang membuatnya inactive sebentar.
  bool _leftApp = false;

  bool get _counting => _countdown != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Alur photobooth dikunci tegak supaya slot, pratinjau, dan hasil konsisten.
    unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
    _camera = ref.read(photoCameraFactoryProvider)();
    unawaited(_openCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _openGeneration++;
    _countdownTimer?.cancel();
    unawaited(_camera.close());
    unawaited(SystemChrome.setPreferredOrientations(const []));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (state != AppLifecycleState.inactive) _leftApp = true;
        // Kamera dilepas saat aplikasi tidak terlihat, foto yang sudah diambil tetap di provider.
        if (_cameraState == CameraViewState.ready) {
          _cancelCountdown();
          _openGeneration++;
          unawaited(_camera.close());
          setState(() => _cameraState = CameraViewState.closed);
        }
      case AppLifecycleState.resumed:
        final reopen = _cameraState == CameraViewState.closed ||
            (_cameraState == CameraViewState.permissionDenied && _leftApp);
        _leftApp = false;
        if (reopen) unawaited(_openCamera());
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _openCamera() async {
    final generation = ++_openGeneration;
    if (mounted) {
      setState(() {
        _cameraState = CameraViewState.opening;
        _failureMessage = null;
      });
    }
    try {
      final lenses = await _camera.availableLenses();
      if (lenses.isEmpty) {
        throw const CameraFailure(CameraFailureKind.noCamera, 'Kamera tidak ditemukan di perangkat ini.');
      }
      final lens = lenses.contains(_lens) ? _lens : lenses.first;
      await _camera.open(lens);
      if (!mounted || generation != _openGeneration) return;
      setState(() {
        _lenses = lenses;
        _lens = lens;
        _cameraState = CameraViewState.ready;
      });
    } on CameraFailure catch (failure) {
      if (!mounted || generation != _openGeneration) return;
      setState(() {
        _cameraState = failure.kind == CameraFailureKind.permissionDenied
            ? CameraViewState.permissionDenied
            : CameraViewState.failed;
        _failureMessage = failure.message;
      });
    } catch (error) {
      // Error tak terduga dari plugin tetap ditampilkan, bukan membuat layar macet.
      if (!mounted || generation != _openGeneration) return;
      setState(() {
        _cameraState = CameraViewState.failed;
        _failureMessage = 'Kamera tidak dapat dibuka.';
      });
    }
  }

  void _switchLens() {
    if (_lenses.length < 2 || _counting || _shooting) return;
    _lens = _lens == CameraLens.front ? CameraLens.back : CameraLens.front;
    unawaited(_openCamera());
  }

  void _cycleTimer() {
    final next = (timerOptions.indexOf(_timerSeconds) + 1) % timerOptions.length;
    setState(() => _timerSeconds = timerOptions[next]);
  }

  void _shutter() {
    final session = ref.read(captureSessionProvider);
    if (_cameraState != CameraViewState.ready || _counting || _shooting || session?.activeSlot == null) return;
    if (_timerSeconds == 0) {
      unawaited(_takePhoto());
      return;
    }
    setState(() => _countdown = _timerSeconds);
    unawaited(HapticFeedback.selectionClick());
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = (_countdown ?? 1) - 1;
      if (left > 0) {
        unawaited(HapticFeedback.selectionClick());
        setState(() => _countdown = left);
        return;
      }
      _cancelCountdown();
      unawaited(_takePhoto());
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    if (mounted && _countdown != null) setState(() => _countdown = null);
  }

  Future<void> _takePhoto() async {
    setState(() => _shooting = true);
    // Bunyi dan getar pengganti suara shutter, tanpa package audio tambahan.
    unawaited(SystemSound.play(SystemSoundType.click));
    unawaited(HapticFeedback.mediumImpact());
    try {
      final bytes = await _camera.takePicture();
      if (!mounted) return;
      ref.read(captureSessionProvider.notifier).capture(bytes);
    } on CameraFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengambil foto. ${failure.message}')));
      }
    } finally {
      if (mounted) setState(() => _shooting = false);
    }
  }

  void _retake(int slotIndex) {
    if (_counting || _shooting) return;
    ref.read(captureSessionProvider.notifier).retake(slotIndex);
  }

  Future<void> _changeTemplate(CaptureSession session) async {
    if (session.filledCount > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ganti template?'),
          content: const Text('Foto yang sudah diambil akan dihapus.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Ganti')),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    _cancelCountdown();
    ref.read(captureSessionProvider.notifier).clear();
    context.go(RoutePaths.photobooth);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(captureSessionProvider);
    // Sesi dikosongkan dari tempat lain; layar induk akan berganti ke pemilih template.
    if (session == null) return const SizedBox.shrink();

    final active = session.activeSlot;
    final position = active == null ? null : session.slots.indexOf(active) + 1;
    final slotForPreview = active ?? session.slots.last;
    final busy = _counting || _shooting;

    final status = session.isRetaking
        ? 'Foto ulang slot $position'
        : position == null
            ? 'Semua slot terisi'
            : 'Slot $position dari ${session.requiredCount}';

    return Scaffold(
      appBar: AppBar(
        title: Text(session.template.name),
        actions: [
          IconButton(
            tooltip: 'Ganti Template',
            onPressed: busy ? null : () => _changeTemplate(session),
            icon: const Icon(Icons.swap_horiz),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(status, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Text('${session.filledCount} / ${session.requiredCount} terisi',
                      style: const TextStyle(color: AppColors.muted)),
                  if (session.isRetaking)
                    TextButton(
                      onPressed: busy ? null : () => ref.read(captureSessionProvider.notifier).cancelRetake(),
                      child: const Text('Batal'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: SlotCameraPreview(
                    camera: _camera,
                    state: _cameraState,
                    slotAspectRatio: slotForPreview.width / slotForPreview.height,
                    failureMessage: _failureMessage,
                    onRetry: _openCamera,
                    onOpenSettings: () => ref.read(appSettingsOpenerProvider)(),
                    overlay: _countdown == null ? null : CountdownOverlay(secondsLeft: _countdown!),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Controls(
              timerSeconds: _timerSeconds,
              canSwitch: _lenses.length > 1,
              canShoot: _cameraState == CameraViewState.ready && active != null && !busy,
              complete: session.isComplete && !session.isRetaking,
              busy: busy,
              onTimer: _cycleTimer,
              onShutter: _shutter,
              onSwitch: _switchLens,
              onFinish: () => context.go(RoutePaths.photoboothResult),
            ),
            const SizedBox(height: 12),
            SlotStrip(session: session, onRetake: _retake, enabled: !busy),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.timerSeconds,
    required this.canSwitch,
    required this.canShoot,
    required this.complete,
    required this.busy,
    required this.onTimer,
    required this.onShutter,
    required this.onSwitch,
    required this.onFinish,
  });

  final int timerSeconds;
  final bool canSwitch;
  final bool canShoot;
  final bool complete;
  final bool busy;
  final VoidCallback onTimer;
  final VoidCallback onShutter;
  final VoidCallback onSwitch;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: busy ? null : onTimer,
                icon: const Icon(Icons.timer_outlined),
                label: Text(timerSeconds == 0 ? 'Timer mati' : 'Timer $timerSeconds dtk'),
              ),
            ),
          ),
          if (complete)
            FilledButton.icon(
              onPressed: onFinish,
              icon: const Icon(Icons.check),
              label: const Text('Lanjut ke Hasil'),
            )
          else
            Semantics(
              button: true,
              label: 'Ambil foto',
              child: GestureDetector(
                key: const Key('shutter-button'),
                onTap: canShoot ? onShutter : null,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: canShoot ? AppColors.sun : AppColors.line,
                    border: Border.all(color: AppColors.forest, width: 4),
                  ),
                  child: const Icon(Icons.photo_camera, color: AppColors.forest, size: 30),
                ),
              ),
            ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Ganti kamera',
                onPressed: canSwitch && !busy ? onSwitch : null,
                icon: const Icon(Icons.cameraswitch_outlined),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
