// helpers.dart
// Utility logic: server url and account normalization, go2rtc streams JSON
// parsing, webrtc SDP answer parsing, safe snapshot file names.
library;

import 'dart:convert';

class Helpers {
  // basic auth header value for go2rtc (credentials in header, never in url)
  static String buildBasicAuth(String username, String password) {
    return 'Basic ${base64Encode(utf8.encode('$username:$password'))}';
  }

  // normalize a user-entered server url: strip whitespace, ensure http(s),
  // drop trailing slash, lowercase host. returns null if not a usable url
  static String? normalizeBaseUrl(String rawUrl) {
    var url = rawUrl.trim();
    if (url.isEmpty) return null;
    final Uri uri;
    try {
      uri = Uri.parse(url);
    } catch (_) {
      return null;
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    final host = uri.host.toLowerCase();
    if (host.isEmpty) return null;
    final path = uri.path.replaceAll(RegExp(r'/+$'), '');
    final authority = uri.hasPort ? '$host:${uri.port}' : host;
    return '${uri.scheme}://$authority$path';
  }

  // unique normalized identifier: url + username
  static String makeAccountId(String baseUrl, String username) {
    final encoded = base64UrlEncode(utf8.encode('$baseUrl|$username'));
    return encoded.replaceAll('=', '');
  }

  // safe file name from a stream name
  static String makeSafeIdentifier(String name) {
    var safe = name.replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_');
    safe = safe.replaceAll(RegExp(r'_+'), '_');
    safe = safe.replaceAll(RegExp(r'^_+|_+$'), '');
    if (safe.isEmpty) safe = 'stream';
    return safe;
  }

  // parse /api/streams JSON: {name: {...}} -> ordered list of stream names
  static List<String> parseStreamNames(String jsonString) {
    if (jsonString.isEmpty) return <String>[];
    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonString);
    } catch (_) {
      return <String>[];
    }
    if (decoded is! Map) return <String>[];
    return decoded.keys.map((key) => key as String).toList();
  }

  static const List<String> sdpBeginMarkers = <String>[
    'candidate:',
    'mline:',
    'sdp:',
  ];

  // parse the SDP answer out of the webrtc endpoint response body:
  // either raw SDP text or a JSON object carrying it
  static String parseAnswerSdp(String response) {
    final trimmed = response.trimLeft();
    for (final marker in sdpBeginMarkers) {
      if (trimmed.startsWith(marker)) return _terminateSdp(response);
    }
    if (trimmed.startsWith('{')) {
      final dynamic decoded;
      try {
        decoded = jsonDecode(trimmed);
      } catch (_) {
        return '';
      }
      if (decoded is! Map) return '';
      // WHEP style {"type":"...","sdp":"..."} or signaling {"value":{...}}
      final sdp = decoded['sdp'] ?? decoded['value'] ?? '';
      if (sdp is Map) return _terminateSdp((sdp['sdp'] ?? '').toString());
      return _terminateSdp(sdp.toString());
    }
    return _terminateSdp(response);
  }

  static String _terminateSdp(String sdp) {
    final trimmed = sdp.trim();
    // Native WebRTC requires the final SDP line to have a line terminator.
    return trimmed.isEmpty ? '' : '$trimmed\r\n';
  }
}
