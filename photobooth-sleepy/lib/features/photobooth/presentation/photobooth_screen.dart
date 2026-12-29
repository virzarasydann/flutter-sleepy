import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_settings.dart';
import '../../../shared/widgets/status_view.dart';
import '../../templates/domain/slot_config.dart';
import '../../templates/domain/template.dart';
import '../../templates/presentation/template_picker_sheet.dart';
import '../../templates/presentation/templates_provider.dart';
import '../data/photo_camera.dart';
import '../domain/capture_session.dart';
import 'capture_session_provider.dart';
import 'sound_setting_provider.dart';
import 'widgets/camera_preview.dart';
import 'widgets/countdown_overlay.dart';
import 'widgets/slot_strip.dart';

const timerOptions = [0, 3, 5, 10];
const defaultTimerSeconds = 3;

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
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final bottomSpace = (isLandscape ? 82.0 : 104.0) + MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: isLandscape ? null : AppBar(title: const Text('Photobooth')),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(top: isLandscape ? 8 : 6),
          child: TemplatePickerSheet(
            bottomPadding: bottomSpace,
            onSelected: (template) => context.go(RoutePaths.photoboothWithTemplate(template.id)),
          ),
        ),
      ),
    );
  }
}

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
          _starting = true;
          final template = found;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) ref.read(captureSessionProvider.notifier).start(template);
          });
        }
      },
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(title: const Text('Photobooth')),
      body: body,
    );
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
  bool _showFlash = false;

  int _openGeneration = 0;
  bool _leftApp = false;

  bool get _counting => _countdown != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _camera = ref.read(photoCameraFactoryProvider)();
    unawaited(_openCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _openGeneration++;
    _countdownTimer?.cancel();
    unawaited(_camera.close());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (state != AppLifecycleState.inactive) _leftApp = true;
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
    setState(() {
      _shooting = true;
      _showFlash = true;
    });
    Future.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _showFlash = false);
    });

    if (ref.read(soundEnabledProvider)) {
      unawaited(SystemSound.play(SystemSoundType.click));
    }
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
    if (session == null) return const SizedBox.shrink();

    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final soundOn = ref.watch(soundEnabledProvider);
    final active = session.activeSlot;
    final position = active == null ? null : session.slots.indexOf(active) + 1;
    final slotForPreview = active ?? session.slots.last;
    final busy = _counting || _shooting;

    final status = session.isRetaking
        ? 'Foto ulang slot $position'
        : position == null
            ? 'Semua slot terisi'
            : 'Slot $position dari ${session.requiredCount}';

    final preview = SlotCameraPreview(
      camera: _camera,
      state: _cameraState,
      slotAspectRatio: slotForPreview.width / slotForPreview.height,
      isCircleSlot: slotForPreview.shape == SlotShape.circle,
      isOverlayTemplate: session.template.isOverlay,
      isRetaking: session.isRetaking,
      showFlash: _showFlash,
      failureMessage: _failureMessage,
      onRetry: _openCamera,
      onOpenSettings: () => ref.read(appSettingsOpenerProvider)(),
      overlay: _countdown == null
          ? null
          : CountdownOverlay(secondsLeft: _countdown!, totalSeconds: _timerSeconds),
    );

    final controls = _Controls(
      timerSeconds: _timerSeconds,
      canSwitch: _lenses.length > 1,
      canShoot: _cameraState == CameraViewState.ready && active != null && !busy,
      counting: _counting,
      shooting: _shooting,
      complete: session.isComplete && !session.isRetaking,
      busy: busy,
      onTimer: _cycleTimer,
      onShutter: _shutter,
      onCancelCountdown: _cancelCountdown,
      onSwitch: _switchLens,
      onFinish: () => context.go(RoutePaths.photoboothResult),
    );

    if (isLandscape) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Center(child: preview),
                ),
              ),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
                  child: Column(
                    children: [
                      _StudioHeader(
                        templateName: session.template.name,
                        status: status,
                        filledCount: session.filledCount,
                        requiredCount: session.requiredCount,
                        isRetaking: session.isRetaking,
                        soundOn: soundOn,
                        busy: busy,
                        onChangeTemplate: () => _changeTemplate(session),
                        onToggleSound: () => ref.read(soundEnabledProvider.notifier).toggle(),
                      ),
                      const SizedBox(height: 8),
                      _ProgressDots(session: session),
                      if (session.isRetaking) ...[
                        const SizedBox(height: 8),
                        _RetakeInlineBanner(
                          status: status,
                          busy: busy,
                          onCancel: () => ref.read(captureSessionProvider.notifier).cancelRetake(),
                        ),
                      ],
                      const Spacer(),
                      SlotStrip(session: session, onRetake: _retake, enabled: !busy, compact: true),
                      const Spacer(),
                      controls,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
                  child: _StudioHeader(
                    templateName: session.template.name,
                    status: status,
                    filledCount: session.filledCount,
                    requiredCount: session.requiredCount,
                    isRetaking: session.isRetaking,
                    soundOn: soundOn,
                    busy: busy,
                    onChangeTemplate: () => _changeTemplate(session),
                    onToggleSound: () => ref.read(soundEnabledProvider.notifier).toggle(),
                  ),
                ),
                _ProgressDots(session: session),
                const SizedBox(height: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Center(child: preview),
                  ),
                ),
                if (session.isRetaking)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: _RetakeInlineBanner(
                      status: status,
                      busy: busy,
                      onCancel: () => ref.read(captureSessionProvider.notifier).cancelRetake(),
                    ),
                  ),
                const SizedBox(height: 10),
                controls,
                const SizedBox(height: 12),
                SlotStrip(session: session, onRetake: _retake, enabled: !busy),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioHeader extends StatelessWidget {
  const _StudioHeader({
    required this.templateName,
    required this.status,
    required this.filledCount,
    required this.requiredCount,
    required this.isRetaking,
    required this.soundOn,
    required this.busy,
    required this.onChangeTemplate,
    required this.onToggleSound,
  });

  final String templateName;
  final String status;
  final int filledCount;
  final int requiredCount;
  final bool isRetaking;
  final bool soundOn;
  final bool busy;
  final VoidCallback onChangeTemplate;
  final VoidCallback onToggleSound;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Tooltip(
          message: 'Ganti Template',
          child: Material(
            color: AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: busy ? null : onChangeTemplate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.swap_horiz_rounded, size: 17, color: AppColors.moss),
                    SizedBox(width: 4),
                    Text(
                      'Template',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              Text(
                templateName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                children: [
                  if (!isRetaking)
                    Text(
                      status,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.moss),
                    ),
                  Text(
                    '$filledCount / $requiredCount terisi',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          key: const Key('sound-toggle'),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceSoft,
            side: const BorderSide(color: AppColors.line),
            minimumSize: const Size(42, 42),
          ),
          tooltip: soundOn ? 'Matikan Suara' : 'Aktifkan Suara',
          onPressed: onToggleSound,
          icon: Icon(
            soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            size: 20,
            color: soundOn ? AppColors.moss : AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.session});

  final CaptureSession session;

  @override
  Widget build(BuildContext context) {
    final active = session.activeSlot?.slotIndex;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final slot in session.slots)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 6,
            width: slot.slotIndex == active ? 22 : 10,
            decoration: BoxDecoration(
              color: slot.slotIndex == active
                  ? (session.isRetaking ? AppColors.terracotta : AppColors.sun)
                  : session.photoFor(slot.slotIndex) != null
                      ? AppColors.moss
                      : AppColors.line,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }
}

class _RetakeInlineBanner extends StatelessWidget {
  const _RetakeInlineBanner({required this.status, required this.busy, required this.onCancel});

  final String status;
  final bool busy;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.terracotta),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: busy ? null : onCancel,
            child: const Text(
              'Batal',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.timerSeconds,
    required this.canSwitch,
    required this.canShoot,
    required this.counting,
    required this.shooting,
    required this.complete,
    required this.busy,
    required this.onTimer,
    required this.onShutter,
    required this.onCancelCountdown,
    required this.onSwitch,
    required this.onFinish,
  });

  final int timerSeconds;
  final bool canSwitch;
  final bool canShoot;
  final bool counting;
  final bool shooting;
  final bool complete;
  final bool busy;
  final VoidCallback onTimer;
  final VoidCallback onShutter;
  final VoidCallback onCancelCountdown;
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
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    backgroundColor: AppColors.surfaceSoft,
                    side: const BorderSide(color: AppColors.line),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  onPressed: busy ? null : onTimer,
                  icon: const Icon(Icons.timer_outlined, size: 17, color: AppColors.moss),
                  label: Text(
                    timerSeconds == 0 ? 'Timer mati' : 'Timer $timerSeconds dtk',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (complete)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.moss,
                foregroundColor: AppColors.white,
                iconColor: AppColors.white,
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: const StadiumBorder(),
              ),
              onPressed: onFinish,
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Lanjut ke Hasil'),
            )
          else if (counting)
            Semantics(
              button: true,
              label: 'Batalkan hitung mundur',
              child: GestureDetector(
                key: const Key('cancel-countdown-button'),
                onTap: onCancelCountdown,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.terracotta,
                    border: Border.all(color: AppColors.white, width: 3),
                    boxShadow: AppShadows.softCard,
                  ),
                  child: const Icon(Icons.close_rounded, color: AppColors.white, size: 30),
                ),
              ),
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
                    border: Border.all(color: AppColors.moss, width: 4),
                    boxShadow: AppShadows.softCard,
                  ),
                  child: shooting
                      ? const Center(
                          child: SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.ink),
                          ),
                        )
                      : const Icon(Icons.photo_camera_rounded, color: AppColors.ink, size: 30),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceSoft,
                  side: const BorderSide(color: AppColors.line),
                  foregroundColor: AppColors.moss,
                  minimumSize: const Size(44, 44),
                ),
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
