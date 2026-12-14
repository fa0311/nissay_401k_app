import 'dart:convert';

import 'package:charset/charset.dart';
import 'package:html/dom.dart';
import 'package:nissay_client/nissay_client.dart';
import 'package:nissay_client/src/parsing/html_element_parser.dart';
import 'package:test/test.dart';

void main() {
  group('NissayTextParsing', () {
    test('parseSignedInt understands the site notation', () {
      expect('1,234,567'.parseSignedInt(), 1234567);
      expect('＋1,234'.parseSignedInt(), 1234);
      expect('▲1,234'.parseSignedInt(), -1234);
      expect('0'.parseSignedInt(), 0);
      expect(() => '―'.parseSignedInt(), throwsFormatException);
    });

    test('parseSignedDouble understands the site notation', () {
      expect('12.34'.parseSignedDouble(), 12.34);
      expect('＋1,234.5'.parseSignedDouble(), 1234.5);
      expect('▲0.5'.parseSignedDouble(), -0.5);
      expect(() => ''.parseSignedDouble(), throwsFormatException);
    });
  });

  group('HtmlElementParser', () {
    final parser = HtmlElementParser.fromDocument(
      Document.html('<body><p class="a">one</p><p class="a">two</p></body>'),
    );

    test('finds elements', () {
      expect(parser.querySelector('.a').text, 'one');
      expect(parser.querySelectorAll('.a').map((e) => e.text), ['one', 'two']);
      expect(parser.querySelectorAll('.a', length: 2), hasLength(2));
    });

    test('reports which selector is missing instead of a null error', () {
      expect(
        () => parser.querySelector('.missing'),
        throwsA(isA<NissayException>().having((e) => e.message, 'message', contains('.missing'))),
      );
      expect(
        () => parser.querySelectorAll('.a', length: 3),
        throwsA(isA<NissayException>().having((e) => e.message, 'message', contains('found 2'))),
      );
    });
  });

  group('safeParseDocument', () {
    const text = '確定拠出年金';
    const html = '<html><head></head><body><p>$text</p></body></html>';

    test('uses the charset of the Content-Type header', () {
      final document = safeParseDocument(shiftJis.encode(html), {
        'content-type': ['text/html; charset=Shift_JIS'],
      });
      expect(document.querySelector('p')!.text, text);
    });

    test('uses the charset of a meta http-equiv tag when the header has none', () {
      const meta = '<meta http-equiv="Content-Type" content="text/html; charset=Shift_JIS">';
      const withMeta = '<html><head>$meta</head><body><p>$text</p></body></html>';
      final document = safeParseDocument(shiftJis.encode(withMeta), {
        'content-type': ['text/html'],
      });
      expect(document.querySelector('p')!.text, text);
    });

    test('uses the charset of a meta charset tag when there is no header', () {
      const withMeta = '<html><head><meta charset="euc-jp"></head><body><p>$text</p></body></html>';
      final document = safeParseDocument(eucJp.encode(withMeta), null);
      expect(document.querySelector('p')!.text, text);
    });

    test('falls back to UTF-8 and tolerates broken bytes', () {
      final document = safeParseDocument([...utf8.encode(html), 0xff], null);
      expect(document.querySelector('p')!.text, text);
    });

    test('an empty body gives an empty document', () {
      expect(safeParseDocument(null, null).body!.text, isEmpty);
    });
  });
}
