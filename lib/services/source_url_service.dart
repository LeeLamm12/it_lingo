/// Trả về URL HTTPS tuyệt đối có máy chủ, hoặc null nếu không hợp lệ.
Uri? parseSourceUrl(String source) {
  final text = source.trim();
  if (text.isEmpty || RegExp(r'\s').hasMatch(text)) return null;
  try {
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  } on FormatException {
    return null;
  }
}
