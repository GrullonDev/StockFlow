import 'dart:js_interop';

import 'package:web/web.dart' as web;

void Function() guardUnload(bool Function() dirty) {
  final handler = ((web.BeforeUnloadEvent event) {
    if (dirty()) {
      event.preventDefault();
      event.returnValue = 'true';
    }
  }).toJS;
  web.window.addEventListener('beforeunload', handler);
  return () => web.window.removeEventListener('beforeunload', handler);
}
