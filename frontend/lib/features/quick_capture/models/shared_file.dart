/// A file another app shared, read into memory by the Android side because
/// a `content://` URI is only readable while the share intent is alive.
class SharedFile {
  const SharedFile({
    required this.fileName,
    required this.bytes,
    required this.contentType,
  });

  final String fileName;
  final List<int> bytes;
  final String contentType;
}
