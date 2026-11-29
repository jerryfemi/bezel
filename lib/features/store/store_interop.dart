// Dart bindings for window.BezelStore (web/scene/store/store_scene.js).
import 'dart:js_interop';

@JS('BezelStore')
external StoreApi? get bezelStoreApi;

extension type StoreApi._(JSObject _) implements JSObject {
  external StoreHandle mount(
      JSObject host, JSFunction onChange, JSFunction onState, JSFunction onRequest);

  /// Opens the file picker for several files at once.
  external JSPromise<JSArray<StoreFile>> pickFiles(String accept);
}

extension type StoreHandle._(JSObject _) implements JSObject {
  external void load(String json);
  external void addAsset(String id, String url);
  external void update(String id, String patchJson);
  external void command(String name, [String? arg]);
  external void setCutLines(bool on);
  external JSPromise<JSString> exportSet(String name);
  external JSPromise<JSBoolean> copyScreen();
  external String? snapshot();
  external void dispose();
}

extension type StoreFile._(JSObject _) implements JSObject {
  external String get name;
  external String get type;
  external JSUint8Array get bytes;
}
