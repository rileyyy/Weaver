import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/quick_capture/models/capture_draft.dart';
import 'package:weaver/features/quick_capture/models/capture_origin.dart';
import 'package:weaver/features/quick_capture/models/shared_payload.dart';

CaptureDraft _draft({String? text, String? subject}) =>
    CaptureDraft.fromPayload(
      SharedPayload(origin: CaptureOrigin.share, text: text, subject: subject),
    );

void main() {
  test('plain text becomes the title', () {
    final draft = _draft(text: 'Buy more coffee filters');

    expect(draft.title, 'Buy more coffee filters');
    expect(draft.description, isNull);
    expect(draft.url, isNull);
  });

  test('the first line is the title and the rest the description', () {
    final draft = _draft(
      text: 'Fix the gate\n\nHinge is loose\nNeeds 2 screws',
    );

    expect(draft.title, 'Fix the gate');
    expect(draft.description, 'Hinge is loose\nNeeds 2 screws');
  });

  test("a browser's subject is the title and its URL the link", () {
    final draft = _draft(
      subject: 'Best tomato soup',
      text: 'https://example.com/recipes/soup',
    );

    expect(draft.title, 'Best tomato soup');
    expect(draft.url, 'https://example.com/recipes/soup');
    expect(draft.description, isNull);
  });

  test('"Title https://…" in one string splits into title and link', () {
    final draft = _draft(text: 'Watch this - https://youtu.be/abc123');

    expect(draft.title, 'Watch this');
    expect(draft.url, 'https://youtu.be/abc123');
  });

  test('a bare URL is titled by its host and path', () {
    final draft = _draft(text: 'https://www.example.com/recipes/soup/');

    expect(draft.title, 'example.com/recipes/soup');
    expect(draft.url, 'https://www.example.com/recipes/soup/');
  });

  test('sentence punctuation after a URL is not part of it', () {
    expect(
      _draft(text: 'See https://example.com/a.').url,
      'https://example.com/a',
    );
    expect(
      _draft(text: '(from https://example.com/b)').url,
      'https://example.com/b',
    );
  });

  test("a URL's own brackets are kept", () {
    expect(
      _draft(text: 'https://en.wikipedia.org/wiki/Fork_(software)').url,
      'https://en.wikipedia.org/wiki/Fork_(software)',
    );
  });

  test('only the first URL becomes the link; others stay in the text', () {
    final draft = _draft(
      text: 'Compare https://a.example/one\nwith https://b.example/two',
    );

    expect(draft.url, 'https://a.example/one');
    expect(draft.title, 'Compare');
    expect(draft.description, 'with https://b.example/two');
  });

  test('a subject that is just the URL is not used as the title', () {
    final draft = _draft(
      subject: 'https://example.com/x',
      text: 'https://example.com/x',
    );

    expect(draft.title, 'example.com/x');
  });

  test("a title longer than the server's limit is clipped", () {
    final draft = _draft(text: 'a' * 600);

    expect(draft.title.length, CaptureDraft.titleMaxLength);
  });

  test('nothing shared gives an empty draft', () {
    final draft = _draft();

    expect(draft.title, isEmpty);
    expect(draft.description, isNull);
    expect(draft.url, isNull);
  });
}
