import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/utils/helpers.dart';

void main() {
  group('Helpers.normalizeBaseUrl', () {
    test('keeps host, port and path, drops trailing slash', () {
      expect(
        Helpers.normalizeBaseUrl('  HTTP://192.168.1.10:1984/go2rtc/  '),
        'http://192.168.1.10:1984/go2rtc',
      );
    });

    test('accepts https and rejects invalid urls', () {
      expect(
        Helpers.normalizeBaseUrl('https://rtc.example.com'),
        'https://rtc.example.com',
      );
      expect(Helpers.normalizeBaseUrl('rtsp://camera.local'), isNull);
      expect(Helpers.normalizeBaseUrl('http://'), isNull);
      expect(Helpers.normalizeBaseUrl('   '), isNull);
    });
  });

  test('account id is stable, unique and free of padding', () {
    final id = Helpers.makeAccountId('http://a:1984', 'user');
    expect(id, Helpers.makeAccountId('http://a:1984', 'user'));
    expect(id, isNot(Helpers.makeAccountId('http://a:1984', 'other')));
    expect(id, isNot(Helpers.makeAccountId('http://b:1984', 'user')));
    expect(id, isNot(contains('=')));
  });

  test('stream names become safe file names', () {
    expect(Helpers.makeSafeIdentifier('Entrance / Garage'), 'Entrance_Garage');
    expect(Helpers.makeSafeIdentifier('///'), 'stream');
  });

  test('parses top-level stream schema', () {
    const json =
        '{"Entrance":{"producers":[],"consumers":[]},'
        '"cucina":{"producers":[],"consumers":[]}}';
    expect(Helpers.parseStreamNames(json), ['Entrance', 'cucina']);
    expect(Helpers.parseStreamNames('{}'), isEmpty);
    expect(Helpers.parseStreamNames('not json'), isEmpty);
  });

  test('parses raw and JSON wrapped SDP answers', () {
    const sdp = 'v=0\r\na=ice-ufrag:abc\r\n';
    expect(Helpers.parseAnswerSdp(sdp), sdp);
    expect(
      Helpers.parseAnswerSdp(
        jsonEncode(<String, String>{'type': 'answer', 'sdp': sdp}),
      ),
      sdp,
    );
    expect(
      Helpers.parseAnswerSdp(jsonEncode(<String, String>{'value': sdp})),
      sdp,
    );
    expect(
      Helpers.parseAnswerSdp(
        jsonEncode(<String, dynamic>{
          'value': <String, String>{'sdp': sdp},
        }),
      ),
      sdp,
    );
  });

  test('terminates the final SDP line without changing media directions', () {
    const sdp =
        'v=0\r\n'
        'm=video 9 UDP/TLS/RTP/SAVPF 96\r\n'
        'a=sendonly\r\n'
        'm=audio 0 UDP/TLS/RTP/SAVPF 111\r\n'
        'a=inactive';
    expect(Helpers.parseAnswerSdp(sdp), '$sdp\r\n');
    expect(Helpers.parseAnswerSdp('  $sdp\r\n  '), '$sdp\r\n');
    expect(
      Helpers.parseAnswerSdp(jsonEncode(<String, String>{'sdp': sdp})),
      '$sdp\r\n',
    );
  });

  test('empty and malformed SDP responses remain empty', () {
    expect(Helpers.parseAnswerSdp(''), isEmpty);
    expect(Helpers.parseAnswerSdp(' \r\n '), isEmpty);
    expect(Helpers.parseAnswerSdp('{not json}'), isEmpty);
    expect(Helpers.parseAnswerSdp('{}'), isEmpty);
  });

  test('basic auth is a header value, not part of a url', () {
    expect(Helpers.buildBasicAuth('user', 'pass'), 'Basic dXNlcjpwYXNz');
  });
}
