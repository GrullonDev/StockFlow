import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'store.dart';

class LocalStore implements SnapshotStore {
  LocalStore({this.directory = getApplicationSupportDirectory});
  final Future<Directory> Function() directory;
  Future<File> get _file async =>
      File('${(await directory()).path}/stockflow-demo.json');
  @override
  Future<String?> read() async {
    final file = await _file;
    try {
      return await file.readAsString();
    } on PathNotFoundException {
      return null;
    }
  }

  @override
  Future<void> write(String value) async {
    final file = await _file;
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(value, flush: true);
    await tmp.rename(file.path);
  }
}
