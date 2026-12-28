import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Trạng thái trả về khi chạy nhận chữ từ ảnh (B6).
enum OcrStatus {
  success,
  cancelled,
  permissionDenied,
  emptyText,
  error,
}

class OcrResult {
  final OcrStatus status;
  final String text;
  final String? message;

  const OcrResult({
    required this.status,
    this.text = '',
    this.message,
  });

  bool get isSuccess => status == OcrStatus.success;
}

/// Dịch vụ chọn/chụp ảnh và nhận chữ Latin bằng Google ML Kit (offline).
/// Luôn gọi `recognizer.close()` trong `finally` để giải phóng bộ nhớ native.
Future<OcrResult> recognizeTextFromImage(ImageSource source) async {
  final picker = ImagePicker();
  TextRecognizer? recognizer;

  try {
    final XFile? file = await picker.pickImage(source: source);
    if (file == null) {
      return const OcrResult(
        status: OcrStatus.cancelled,
        message: 'Đã hủy chọn ảnh.',
      );
    }

    recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFilePath(file.path);
    final RecognizedText recognized = await recognizer.processImage(inputImage);
    final text = recognized.text.trim();

    if (text.isEmpty) {
      return const OcrResult(
        status: OcrStatus.emptyText,
        message: 'Không nhận diện được chữ trong ảnh. Hãy thử ảnh rõ nét hơn.',
      );
    }

    return OcrResult(
      status: OcrStatus.success,
      text: text,
    );
  } on PlatformException catch (e) {
    final code = e.code.toLowerCase();
    if (code.contains('camera_access_denied') ||
        code.contains('permission') ||
        code.contains('access_denied')) {
      return const OcrResult(
        status: OcrStatus.permissionDenied,
        message: 'Ứng dụng chưa được cấp quyền camera. '
            'Hãy cấp quyền trong Cài đặt của máy rồi thử lại.',
      );
    }
    return OcrResult(
      status: OcrStatus.error,
      message: 'Không thể xử lý ảnh: ${e.message ?? e.code}',
    );
  } catch (e) {
    return OcrResult(
      status: OcrStatus.error,
      message: 'Không thể nhận chữ từ ảnh: $e',
    );
  } finally {
    await recognizer?.close();
  }
}
