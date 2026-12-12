import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'store.dart';

class LocalStore implements SnapshotStore {
  static const table = 'snapshots';
  Future<web.IDBDatabase> _open() {
    final opened = Completer<web.IDBDatabase>();
    final request = web.window.indexedDB.open('stockflow-demo', 1);
    request.onupgradeneeded = ((web.Event _) {
      (request.result as web.IDBDatabase).createObjectStore(table);
    }).toJS;
    request.onsuccess = ((web.Event _) {
      opened.complete(request.result as web.IDBDatabase);
    }).toJS;
    request.onerror = ((web.Event _) {
      opened.completeError(StateError('IndexedDB open failed'));
    }).toJS;
    return opened.future;
  }

  // A request can succeed before a quota failure aborts the transaction.
  Future<String?> _transaction([String? value]) async {
    final db = await _open();
    try {
      final tx = db.transaction(
        table.toJS,
        value == null ? 'readonly' : 'readwrite',
      );
      final store = tx.objectStore(table);
      final done = Completer<void>();
      tx.oncomplete = ((web.Event _) {
        done.complete();
      }).toJS;
      tx.onabort = ((web.Event _) {
        done.completeError(StateError('IndexedDB transaction aborted'));
      }).toJS;
      final key = 'catalog'.toJS;
      final request = value == null
          ? store.get(key)
          : store.put(value.toJS, key);
      await done.future;
      return (request.result as JSString?)?.toDart;
    } finally {
      db.close();
    }
  }

  @override
  Future<String?> read() => _transaction();
  @override
  Future<void> write(String value) async {
    await _transaction(value);
  }
}
