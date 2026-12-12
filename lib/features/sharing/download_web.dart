import 'dart:typed_data';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

void download(Uint8List data) {
  final url = web.URL.createObjectURL(
    web.Blob([data.toJS].toJS, web.BlobPropertyBag(type: 'image/png')),
  );
  web.HTMLAnchorElement()
    ..href = url
    ..download = 'stockflow.png'
    ..click();
  Future.delayed(
    const Duration(seconds: 30),
    () => web.URL.revokeObjectURL(url),
  );
}
