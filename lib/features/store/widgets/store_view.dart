import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';

import '../../scene3d/bezel_scene_interop.dart';
import '../state/store_controller.dart';
import '../store_interop.dart';

/// Hosts the store set view (web/scene/store) and connects it to [controller].
class StoreView extends StatefulWidget {
  const StoreView({super.key, required this.controller});

  final StoreController controller;

  @override
  State<StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends State<StoreView> {
  bool _disposed = false;

  Future<void> _mount(Object element) async {
    final host = element as JSObject;
    final style = host['style'] as JSObject;
    style['width'] = '100%'.toJS;
    style['height'] = '100%'.toJS;

    if (bezelStoreApi == null) await bezelSceneReady.toDart;
    if (_disposed) return;

    final c = widget.controller;
    void onChange(JSString json) => c.onChange(json.toDart);
    void onState(JSString json) => c.onState(json.toDart);
    void onRequest(JSString kind, JSString id) {
      if (kind.toDart == 'replace') c.replaceScreenshot();
    }

    c.attach(bezelStoreApi!.mount(host, onChange.toJS, onState.toJS, onRequest.toJS));
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView.fromTagName(tagName: 'div', onElementCreated: _mount);
  }
}
