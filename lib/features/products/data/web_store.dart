import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'store.dart';

class LocalStore implements SnapshotStore {
  String? _lastRead;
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
      final request = store.get(key);
      // Compare and replace inside the same transaction to prevent a stale tab
      // from erasing a newer product or stock change.
      var stale = false;
      if (value != null) {
        request.onsuccess = ((web.Event _) {
          if ((request.result as JSString?)?.toDart != _lastRead) {
            stale = true;
            return;
          }
          store.put(value.toJS, key);
        }).toJS;
      }
      await done.future;
      if (stale) throw const StaleCatalog();
      _lastRead = value ?? (request.result as JSString?)?.toDart;
      return _lastRead;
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
