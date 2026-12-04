import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

bool get webShareAvailable =>
    (web.window.navigator as JSObject).has('canShare');
