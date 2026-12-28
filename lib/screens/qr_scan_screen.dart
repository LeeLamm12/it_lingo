import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../services/qr_service.dart';
import '../widgets/term_tile.dart';
import 'term_detail_screen.dart';

/// Màn hình quét mã QR nhận danh sách thuật ngữ hệ thống (B7).
/// Tái sử dụng [resolveTermsFromQr] từ `qr_service.dart`.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    autoStart: false,
  );

  bool _hasScanned = false;
  bool _isViewingDetail = false;
  bool _permissionDenied = false;
  bool _starting = false;
  bool _wasPaused = false;
  bool _resumeAllowed = false;
  bool _disposed = false;
  Future<void> _cameraOperations = Future<void>.value();
  QrDecodeResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startScannerSafely();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !_wasPaused) {
      _wasPaused = true;
      // Hộp thoại quyền có thể đổi lifecycle trong lúc start đang chạy.
      _resumeAllowed = !_starting;
      unawaited(_stopScannerSafely(onlyIfPaused: true));
    }
    if (state == AppLifecycleState.resumed) {
      final shouldResume =
          _wasPaused &&
          (_resumeAllowed ||
              (!_starting &&
                  !_permissionDenied &&
                  _controller.value.isInitialized));
      _wasPaused = false;
      _resumeAllowed = false;
      if (shouldResume && !_hasScanned && !_isViewingDetail) {
        unawaited(_startScannerSafely(retry: true));
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_queueCameraOperation(_controller.dispose));
    super.dispose();
  }

  Future<void> _queueCameraOperation(Future<void> Function() operation) {
    final next = _cameraOperations.then((_) => operation());
    _cameraOperations = next.catchError((Object _) {});
    return _cameraOperations;
  }

  Future<void> _startScannerSafely({bool retry = false}) async {
    if (_disposed ||
        !mounted ||
        _starting ||
        _hasScanned ||
        _isViewingDetail ||
        _wasPaused ||
        (_permissionDenied && !retry)) {
      return;
    }
    _starting = true;
    await _queueCameraOperation(() async {
      try {
        if (_disposed ||
            _wasPaused ||
            _hasScanned ||
            _isViewingDetail ||
            _controller.value.isRunning) {
          return;
        }
        await _controller.start();
        if (_disposed || !mounted) return;
        setState(() {
          _permissionDenied =
              _controller.value.error?.errorCode ==
              MobileScannerErrorCode.permissionDenied;
        });
      } on MobileScannerException catch (error) {
        if (!_disposed && mounted) {
          setState(() {
            _permissionDenied =
                error.errorCode == MobileScannerErrorCode.permissionDenied;
          });
        }
      } finally {
        _starting = false;
      }
    });
  }

  Future<void> _stopScannerSafely({bool onlyIfPaused = false}) {
    return _queueCameraOperation(() async {
      if (_disposed || (onlyIfPaused && !_wasPaused)) return;
      if (_controller.value.isRunning || _controller.value.isStarting) {
        await _controller.stop();
      }
    });
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_hasScanned || _isViewingDetail || !mounted) return;

    String? rawValue;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        rawValue = value;
        break;
      }
    }
    if (rawValue == null) return;

    _hasScanned = true;
    await _stopScannerSafely();
    if (!mounted) return;

    final localTerms = context.read<TermProvider>().terms;
    try {
      final decoded = resolveTermsFromQr(rawValue, localTerms);
      setState(() {
        _result = decoded;
        _errorMessage = null;
      });
    } on FormatException catch (e) {
      setState(() {
        _result = null;
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _result = null;
        _errorMessage = 'Không đọc được mã QR: $e';
      });
    }
  }

  void _scanAgain() {
    setState(() {
      _hasScanned = false;
      _result = null;
      _errorMessage = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startScannerSafely();
    });
  }

  Future<void> _openDetail(Term term) async {
    _isViewingDetail = true;
    await _stopScannerSafely();
    if (!mounted) {
      _isViewingDetail = false;
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TermDetailScreen(term: term)),
    );
    _isViewingDetail = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quét mã QR')),
      body: _hasScanned
          ? _buildResultView(context)
          : _buildScannerView(context),
    );
  }

  Widget _buildScannerView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Expanded(
          child: MobileScanner(
            controller: _controller,
            useAppLifecycleState: false,
            onDetect: _onDetect,
            errorBuilder: (context, error) {
              final isPermissionDenied =
                  error.errorCode == MobileScannerErrorCode.permissionDenied;
              final title = isPermissionDenied
                  ? 'Chưa có quyền truy cập camera'
                  : 'Không mở được camera';
              final detail = isPermissionDenied
                  ? 'Bật quyền tại Cài đặt > Ứng dụng > ITLingo > Quyền > '
                        'Máy ảnh, rồi quay lại ứng dụng.'
                  : 'Mã lỗi: ${error.errorCode.name}. '
                        'Vui lòng thử lại hoặc kiểm tra thiết bị.';

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPermissionDenied
                                ? Icons.no_photography_rounded
                                : Icons.error_outline_rounded,
                            size: 48,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            detail,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.78,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            onPressed: () => _startScannerSafely(retry: true),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              'Hướng camera vào mã QR được tạo từ ITLingo.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_errorMessage != null) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppSpacing.lg * 2).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.qr_code_2_rounded,
                        size: 56,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Mã QR không hợp lệ',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: _scanAgain,
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        label: const Text('Quét lại'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final result = _result;
    final found = result?.foundTerms ?? const <Term>[];
    final missingCount = result?.missingCount ?? 0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tìm thấy ${found.length} thuật ngữ trên máy',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  if (missingCount > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Có $missingCount mục không có trên máy này.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: found.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - AppSpacing.lg * 2)
                            .clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              AppAssets.owlSearch,
                              height: 128,
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Không có thuật ngữ nào trong mã QR tồn tại trên máy.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  itemCount: found.length,
                  itemBuilder: (context, index) {
                    final term = found[index];
                    return TermTile(term: term, onTap: () => _openDetail(term));
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _scanAgain,
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Quét lại'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
