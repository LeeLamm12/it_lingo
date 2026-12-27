import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../config/const.dart';

/// Màn hình thử tạm cho mốc 29/12: kiểm tra OCR, tạo QR và quét QR trên máy thật.
/// Sau khi kiểm tra APK release xong sẽ thay bằng PasteScreen ở tab Công cụ.
class DeviceTestScreen extends StatefulWidget {
  const DeviceTestScreen({super.key});

  @override
  State<DeviceTestScreen> createState() => _DeviceTestScreenState();
}

class _DeviceTestScreenState extends State<DeviceTestScreen> {
  static const String _sampleQrData = '{"v":1,"ids":["sec_01","net_01","prog_01"]}';

  final ImagePicker _picker = ImagePicker();
  bool _isScanningOcr = false;
  String _ocrText = '';
  String? _ocrError;
  String? _scannedQr;

  Future<void> _pickImageAndRunOcr() async {
    setState(() {
      _isScanningOcr = true;
      _ocrError = null;
    });

    TextRecognizer? recognizer;
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      if (!mounted) return;
      if (file == null) {
        setState(() {
          _isScanningOcr = false;
        });
        return;
      }

      recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final inputImage = InputImage.fromFilePath(file.path);
      final RecognizedText result = await recognizer.processImage(inputImage);
      if (!mounted) return;

      setState(() {
        _ocrText = result.text;
        _isScanningOcr = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ocrError = 'Lỗi OCR: $e';
        _isScanningOcr = false;
      });
    } finally {
      await recognizer?.close();
    }
  }

  Future<void> _openQrScanner() async {
    final String? result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const _TestQrScannerPage(),
      ),
    );
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _scannedQr = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Công cụ (Thử nghiệm)')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1. Thử chọn ảnh & OCR',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ElevatedButton.icon(
                    onPressed: _isScanningOcr ? null : _pickImageAndRunOcr,
                    icon: const Icon(Icons.image_search),
                    label: const Text('Chọn ảnh từ thư viện'),
                  ),
                  if (_isScanningOcr) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const LinearProgressIndicator(),
                  ],
                  if (_ocrError != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _ocrError!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],
                  if (_ocrText.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Kết quả nhận chữ:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(_ocrText),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '2. Thử tạo mã QR',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text('Nội dung mẫu: $_sampleQrData'),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: QrImageView(
                        data: _sampleQrData,
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '3. Thử quét mã QR',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ElevatedButton.icon(
                    onPressed: _openQrScanner,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Mở camera quét QR'),
                  ),
                  if (_scannedQr != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Kết quả quét:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(_scannedQr!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestQrScannerPage extends StatefulWidget {
  const _TestQrScannerPage();

  @override
  State<_TestQrScannerPage> createState() => _TestQrScannerPageState();
}

class _TestQrScannerPageState extends State<_TestQrScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        _handled = true;
        Navigator.pop(context, value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quét mã QR (Thử nghiệm)')),
      body: MobileScanner(
        controller: _controller,
        onDetect: _onDetect,
        errorBuilder: (context, error) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Không mở được camera: ${error.errorCode.name}\n'
                'Hãy cấp quyền camera trong cài đặt ứng dụng.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
      ),
    );
  }
}
