import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/image_compress.dart';
import '../../core/theme.dart';
import '../../data/receipt_scanner.dart';
import '../../l10n/app_strings.dart';
import '../../models/expense.dart';
import '../../widgets/photo_thumb.dart';
import '../../widgets/pressable.dart';
import '../expense_form/add_expense_screen.dart';

/// Man Camera (dac ta muc 5.2, FR-10) theo kieu Locket:
/// 1. Chup (hoac chon tu thu vien) trong khung vuong.
/// 2. Xem lai anh, go ghi chu ngay tren anh (muc tieu 1: "chup xong ghi chu luon tren anh").
/// 3. Bam Tiep -> form chi con so tien + danh muc.
/// Hoa don (FR-22): bam "Quet hoa don" truoc hoac sau khi chup, OCR doc tong tien va ngay
/// roi mo thang form da dien san.
/// Tra ve ExpenseSaveResult khi nguoi dung luu xong khoan chi.
class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  String? _error;
  bool _initializing = false;
  bool _busy = false;

  /// Chop trang ngan khi bam chup.
  bool _flash = false;

  /// Anh vua chup / chon dang xem lai. Null la dang o che do chup.
  List<String>? _reviewPaths;

  /// Form Them khoan chi dang mo de len man nay: camera phai dung yen
  /// (ke ca khi app vua quay lai tu nen va camera duoc mo lai).
  bool _formOpen = false;

  /// Che do quet hoa don: chup hoac chon anh xong la doc luon, khong dung lai ghi chu.
  bool _scanMode = false;

  /// Dang doc chu tren anh.
  bool _scanning = false;

  /// So da doc tu anh dang xem lai, giu lai de huy form roi mo lai khong phai quet lai.
  ReceiptScan? _scan;
  final _noteController = TextEditingController();
  final _noteFocus = FocusNode();

  bool get _reviewing => _reviewPaths != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCameras();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _noteController.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Camera
  // -------------------------------------------------------------------------

  /// Tat camera khi app vao nen, mo lai khi quay ve.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final controller = _controller;
      if (controller == null || _initializing) return;
      setState(() => _controller = null);
      controller.dispose();
    } else if (state == AppLifecycleState.resumed &&
        _controller == null &&
        !_initializing &&
        _cameras.isNotEmpty &&
        _error == null) {
      _startCamera();
    }
  }

  Future<void> _initCameras() async {
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = _messageFor(e));
      return;
    }
    if (_cameras.isEmpty) {
      if (mounted) setState(() => _error = tr.noCamera);
      return;
    }
    final back =
        _cameras.indexWhere((c) => c.lensDirection == CameraLensDirection.back);
    _cameraIndex = back < 0 ? 0 : back;
    await _startCamera();
  }

  Future<void> _startCamera() async {
    _initializing = true;
    final old = _controller;
    if (old != null) {
      setState(() => _controller = null);
      await old.dispose();
    }

    final controller = CameraController(
      _cameras[_cameraIndex],
      // Chu tren hoa don nho nen can anh net hon anh khoan chi
      _scanMode ? ResolutionPreset.veryHigh : ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await controller.initialize();
    } on CameraException catch (e) {
      await controller.dispose();
      _initializing = false;
      if (mounted) setState(() => _error = _messageFor(e));
      return;
    }
    _initializing = false;
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _error = null;
    });
    // Dang xem lai anh hoac dang o form thi tam dung khung xem truoc:
    // khong de camera chay ngam (ton pin, den bao camera van sang)
    if (_reviewing || _formOpen) await controller.pausePreview();
  }

  String _messageFor(CameraException e) {
    switch (e.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
      case 'CameraAccessRestricted':
        return tr.cameraDenied;
      default:
        return tr.cameraFailed(e.code);
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _initializing) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startCamera();
  }

  Future<void> _pausePreview() async {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      await controller.pausePreview();
    }
  }

  Future<void> _resumePreview() async {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      await controller.resumePreview();
    }
  }

  // -------------------------------------------------------------------------
  // Quet hoa don (FR-22, BR-08)
  // -------------------------------------------------------------------------

  /// Bat / tat che do quet. Camera mo lai vi hai che do dung do phan giai khac nhau.
  Future<void> _toggleScanMode() async {
    if (kIsWeb) {
      // google_mlkit_text_recognition chi co ban Android va iOS
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(tr.scanPhoneOnly)));
      return;
    }
    if (_initializing || _busy) return;
    setState(() => _scanMode = !_scanMode);
    if (_controller != null) await _startCamera();
  }

  /// Doc tong tien, ngay tren anh dang xem lai roi mo form da dien san.
  /// Doc khong ra thi form van mo, so tien de trong. Khong bao gio tu luu.
  Future<void> _scanReceipt() async {
    final paths = _reviewPaths;
    if (paths == null || _scanning) return;
    _noteFocus.unfocus();
    setState(() => _scanning = true);
    final scan = await scanReceipt(ref.read(photoTextReaderProvider), paths);
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _scan = scan;
    });
    await _openForm();
  }

  // -------------------------------------------------------------------------
  // Chup -> xem lai + ghi chu -> form
  // -------------------------------------------------------------------------

  Future<void> _takePicture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture ||
        _busy) {
      return;
    }
    setState(() {
      _busy = true;
      _flash = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 90), () {
      if (mounted) setState(() => _flash = false);
    });
    try {
      final file = await controller.takePicture();
      await _pausePreview();
      if (!mounted) return;
      _startReview([file.path]);
    } on CameraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr.captureFailed(e.code))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFromGallery() async {
    final List<XFile> files;
    final maxSide = _scanMode ? receiptMaxSide : pickerMaxSide;
    try {
      // maxWidth/maxHeight: may tu doi HEIC sang JPEG va thu nho (xem pickerMaxSide)
      files = await ImagePicker().pickMultiImage(
        limit: maxPhotosPerExpense,
        maxWidth: maxSide,
        maxHeight: maxSide,
      );
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr.galleryFailed)),
        );
      }
      return;
    }
    if (files.isEmpty || !mounted) return;
    await _pausePreview();
    if (!mounted) return;
    _startReview(files.take(maxPhotosPerExpense).map((f) => f.path).toList());
  }

  void _startReview(List<String> paths) {
    setState(() {
      _reviewPaths = paths;
      _scan = null;
    });
    if (_scanMode) {
      _scanReceipt();
    } else {
      // Mo ban phim ngay de go ghi chu, giong Locket
      _noteFocus.requestFocus();
    }
  }

  /// Bo anh vua chup, quay lai che do chup.
  Future<void> _retake() async {
    _noteFocus.unfocus();
    setState(() {
      _reviewPaths = null;
      _scan = null;
      _noteController.clear();
    });
    await _resumePreview();
  }

  /// Mo form so tien + danh muc. Luu xong thi dong man Camera va tra ket qua.
  Future<void> _openForm() async {
    _noteFocus.unfocus();
    final paths = _reviewPaths ?? const <String>[];
    _formOpen = true;
    if (!_reviewing) await _pausePreview();
    if (!mounted) return;

    final result = await Navigator.of(context).push<ExpenseSaveResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddExpenseScreen(
          initialPhotos: paths,
          initialNote: _noteController.text.trim(),
          receiptScan: _scan,
        ),
      ),
    );
    _formOpen = false;
    if (!mounted) return;
    if (result != null) {
      Navigator.of(context).pop(result);
      return;
    }
    // Huy form: dang xem lai anh thi giu nguyen anh + ghi chu;
    // nhap khong anh thi quay lai chup
    if (!_reviewing) await _resumePreview();
  }

  // -------------------------------------------------------------------------
  // Giao dien
  // -------------------------------------------------------------------------

  String get _title {
    if (_scanning || _scanMode && !_reviewing) return tr.scanReceipt;
    return _reviewing ? tr.addNote : tr.captureExpense;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBlack,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  _RoundButton(
                    icon: Icons.close,
                    label: tr.close,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: AppText.bodyStrong
                          .copyWith(color: AppColors.bodyOnDark),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: AspectRatio(
                    // Hoa don dai: khung doc de thay du tu ngay den tong tien
                    aspectRatio: _scanMode ? 3 / 4 : 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg * 2),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(
                            color: AppColors.tile1,
                            child:
                                _reviewing ? _buildReview() : _buildPreview(),
                          ),
                          if (_scanMode && !_reviewing && _error == null)
                            Positioned(
                              left: AppSpacing.md,
                              right: AppSpacing.md,
                              bottom: AppSpacing.md,
                              child: Center(child: _ScanHint(tr.scanHint)),
                            ),
                          IgnorePointer(
                            child: AnimatedOpacity(
                              opacity: _flash ? 0.85 : 0,
                              duration:
                                  Duration(milliseconds: _flash ? 40 : 220),
                              child: const ColoredBox(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_reviewing) _buildReviewControls() else _buildCaptureControls(),
            const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );
  }

  /// Che do chup: Quet hoa don, Thu vien - Chup - Doi camera, Nhap khong anh.
  Widget _buildCaptureControls() {
    return Column(
      children: [
        _ScanPill(on: _scanMode, onTap: _toggleScanMode),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _RoundButton(
              icon: Icons.photo_library_outlined,
              label: tr.fromGallery,
              onTap: _pickFromGallery,
            ),
            _ShutterButton(
              busy: _busy,
              onTap: _controller == null ? null : _takePicture,
            ),
            _RoundButton(
              icon: Icons.cameraswitch_outlined,
              label: tr.switchCamera,
              onTap: _cameras.length > 1 ? _switchCamera : null,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.primaryOnDark),
          onPressed: _openForm,
          child: Text(tr.enterWithoutPhoto),
        ),
      ],
    );
  }

  /// Che do xem lai: Chup lai - Tiep. Dang quet hoa don thi mo di va khong bam duoc.
  Widget _buildReviewControls() {
    return IgnorePointer(
      ignoring: _scanning,
      child: Opacity(
        opacity: _scanning ? 0.4 : 1,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _RoundButton(
                icon: Icons.refresh,
                label: tr.retake,
                onTap: _retake,
              ),
              _NextButton(onTap: _openForm),
              const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }

  /// Anh vua chup + o ghi chu nam tren anh.
  Widget _buildReview() {
    final paths = _reviewPaths!;
    return GestureDetector(
      // Cham ra ngoai o ghi chu thi an ban phim
      onTap: () => _noteFocus.unfocus(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(File(paths.first), fit: BoxFit.cover, cacheWidth: 1080),
          if (paths.length > 1)
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: OverlayChip(label: '+${tr.photoCount(paths.length - 1)}'),
            ),
          if (_scanning)
            const _ScanningOverlay()
          else ...[
            Positioned(
              top: AppSpacing.xxs,
              left: AppSpacing.sm,
              child: _ScanPill(onTap: _scanReceipt),
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: Center(
                  child: _NoteOnPhoto(
                      controller: _noteController, focusNode: _noteFocus)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final error = _error;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.no_photography_outlined,
                color: AppColors.bodyMuted, size: 40),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.bodyMuted),
            ),
          ],
        ),
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    // Cat anh xem truoc thanh hinh vuong. previewSize theo chieu ngang nen dao lai.
    final size = controller.value.previewSize;
    if (size == null) return CameraPreview(controller);
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: size.height,
        height: size.width,
        child: CameraPreview(controller),
      ),
    );
  }
}

/// Nut "Quet hoa don". Dang bat thi nen vang, cung mau voi so doc duoc tren form.
class _ScanPill extends StatelessWidget {
  const _ScanPill({this.on = false, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = on ? AppColors.ink : AppColors.bodyOnDark;
    return Pressable(
      onTap: onTap,
      child: Padding(
        // Vung cham du 48 dp (NFR-07)
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: on ? AppColors.scanned : AppColors.tile1,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(on ? Icons.check : Icons.document_scanner_outlined,
                  color: color, size: 18),
              const SizedBox(width: AppSpacing.xs),
              Text(
                tr.scanReceipt,
                style: AppText.captionStrong.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Loi nhac nam tren khung chup khi quet hoa don.
class _ScanHint extends StatelessWidget {
  const _ScanHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.chipTranslucent,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppText.finePrint.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Phu len anh trong luc OCR dang doc.
class _ScanningOverlay extends StatelessWidget {
  const _ScanningOverlay();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xB3000000), // den 70%: chu noi tren nen giay trang
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.bodyOnDark),
          const SizedBox(height: AppSpacing.md),
          Text(
            tr.scanning,
            style: AppText.bodyStrong.copyWith(color: AppColors.bodyOnDark),
          ),
        ],
      ),
    );
  }
}

/// O ghi chu vien thuoc nam tren anh (kieu Locket).
class _NoteOnPhoto extends StatelessWidget {
  const _NoteOnPhoto({required this.controller, required this.focusNode});

  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.chipTranslucent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLength: 200, // Expenses.Note nvarchar(200)
        maxLines: 1,
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => focusNode.unfocus(),
        style: AppText.bodyStrong,
        cursorColor: AppColors.primary,
        decoration: InputDecoration.collapsed(
          hintText: tr.addNoteHint,
          hintStyle: AppText.body.copyWith(color: AppColors.inkMuted80),
        ).copyWith(counterText: ''),
      ),
    );
  }
}

/// Nut tron 48px tren nen toi.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: label,
      child: Pressable(
        semanticLabel: label,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppColors.tile1,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: enabled ? AppColors.bodyOnDark : AppColors.inkMuted48,
          ),
        ),
      ),
    );
  }
}

/// Nut chup: vong trang ngoai, hinh tron trang ben trong.
class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.busy, this.onTap});

  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      semanticLabel: tr.capture,
      onTap: busy ? null : onTap,
      child: Container(
        width: 78,
        height: 78,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.bodyOnDark, width: 4),
        ),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: busy || onTap == null
                ? AppColors.inkMuted48
                : AppColors.bodyOnDark,
          ),
        ),
      ),
    );
  }
}

/// Nut Tiep (sau khi xem lai anh): tron xanh co mui ten.
class _NextButton extends StatelessWidget {
  const _NextButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      semanticLabel: tr.next,
      onTap: onTap,
      child: Container(
        width: 78,
        height: 78,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_forward, color: Colors.white, size: 32),
      ),
    );
  }
}
