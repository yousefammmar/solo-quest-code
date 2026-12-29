import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

/// Demo builds only; the real app opens SQLite in drift_worker.js.
QueryExecutor memoryDatabase() => LazyDatabase(() async {
  final s = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'), loader: _Loader());
  s.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
  return WasmDatabase.inMemory(s);
});

/// ponytail: web/sqlite3.wasm is the copy inside drift, one build away from
/// this sqlite3 package, and asks for two callbacks the package names differently.
/// A `:memory:` database never calls them. Drop this with a matching release file.
// ignore: experimental_member_use
base class _Loader extends WasmModuleLoader {
  @override
  JSObject createImportObject() {
    final o = super.createImportObject();
    final dart = o['dart']! as JSObject, stub = ((JSAny? _, JSAny? _) => 1.toJS).toJS;
    for (final name in ['xFileSize64', 'dispatch_trace']) {
      dart[name] = stub;
    }
    return o;
  }
}
