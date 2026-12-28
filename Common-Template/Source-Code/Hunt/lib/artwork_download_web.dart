import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<void> downloadArtworkPng(Uint8List bytes, String fileName) async {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'image/png'),
  );
  final objectUrl = web.URL.createObjectURL(blob);
  try {
    final link = web.HTMLAnchorElement()
      ..href = objectUrl
      ..download = fileName;
    web.document.body?.append(link);
    link.click();
    link.remove();
  } finally {
    await Future<void>.delayed(const Duration(seconds: 1));
    web.URL.revokeObjectURL(objectUrl);
  }
}
