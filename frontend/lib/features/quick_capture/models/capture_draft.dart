import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/features/quick_capture/models/shared_payload.dart';

/// The quick-capture sheet's starting values, worked out from what was
/// shared. Apps share in different shapes: Chrome sends the page title as
/// the subject and the bare URL as the text, YouTube and many others send
/// "Some title https://…" as one string, and notes apps send plain text.
class CaptureDraft {
  const CaptureDraft({
    this.title = '',
    this.description,
    this.url,
    this.files = const [],
  });

  factory CaptureDraft.fromPayload(SharedPayload payload) {
    final text = payload.text?.trim() ?? '';
    final url = _firstUrl(text);
    final rest = _withoutUrl(text, url);
    final subject = _tidy(payload.subject ?? '');

    final lines = rest
        .split('\n')
        .map(_tidy)
        .where((line) => line.isNotEmpty)
        .toList();

    final String title;
    final List<String> descriptionLines;
    if (subject.isNotEmpty && subject != url) {
      title = subject;
      descriptionLines = lines;
    } else if (lines.isNotEmpty) {
      title = lines.first;
      descriptionLines = lines.skip(1).toList();
    } else {
      title = url == null ? '' : _labelFor(url);
      descriptionLines = const [];
    }

    return CaptureDraft(
      title: _clip(title),
      description: descriptionLines.isEmpty
          ? null
          : descriptionLines.join('\n'),
      url: url,
      files: payload.files,
    );
  }

  /// The server's limit (`WorkItem.TitleMaxLength`). A pasted paragraph
  /// longer than this is clipped rather than refused on save.
  static const int titleMaxLength = 500;

  final String title;
  final String? description;
  final String? url;
  final List<SharedFile> files;

  static final RegExp _url = RegExp(
    r'https?://[^\s<>"]+',
    caseSensitive: false,
  );

  // Separators left dangling once the URL is cut out of "Title - https://…"
  // or "Title: https://…".
  static final RegExp _danglingSeparators = RegExp(
    r'^[\s\-–—|:•]+|[\s\-–—|:•]+$',
  );

  static String? _firstUrl(String text) {
    final match = _url.firstMatch(text);
    return match == null ? null : _trimTrailingPunctuation(match.group(0)!);
  }

  /// Sentence punctuation after a URL belongs to the sentence. A closing
  /// bracket stays only when the URL opened it, as Wikipedia links do.
  static String _trimTrailingPunctuation(String url) {
    var trimmed = url;
    while (trimmed.isNotEmpty) {
      final last = trimmed[trimmed.length - 1];
      final isUnbalancedClose =
          last == ')' &&
          '('.allMatches(trimmed).length < ')'.allMatches(trimmed).length;
      if (!'.,;:!?\'"'.contains(last) && !isUnbalancedClose) break;
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static String _withoutUrl(String text, String? url) =>
      url == null ? text : text.replaceFirst(url, '');

  static String _tidy(String line) => line
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(_danglingSeparators, '')
      .trim();

  /// "example.com/recipes/soup" for a link shared with no words at all.
  static String _labelFor(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return url;
    final host = uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;
    final path = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    return '$host$path';
  }

  static String _clip(String title) => title.length <= titleMaxLength
      ? title
      : title.substring(0, titleMaxLength).trimRight();
}
