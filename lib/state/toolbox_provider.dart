import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../backend/worker.dart';

class ToolboxState {
  final Uint8List? bytes;
  final img.Image? raw;
  final String msg;
  final bool busy;
  ToolboxState({this.bytes, this.raw, this.msg="Ready", this.busy=false});
}

class ToolboxProvider extends ChangeNotifier {
  ToolboxState state = ToolboxState();
  final _picker = ImagePicker();
  Uint8List? _undoCache;

  Future<void> import() async {
    final f = await _picker.pickImage(source: ImageSource.gallery);
    if (f == null) return;

    state = ToolboxState(busy: true, msg: "Loading...");
    notifyListeners();

    final b = await f.readAsBytes();
    final i = await compute(img.decodeImage, b);

    if (i != null) {
      _undoCache = b;
      state = ToolboxState(bytes: b, raw: i, msg: "${i.width}x${i.height} Loaded");
    }
    notifyListeners();
  }

  void reset() {
    if (_undoCache != null) {
      state = ToolboxState(bytes: _undoCache, raw: state.raw, msg: "Reset");
      notifyListeners();
    }
  }

  Future<void> run(String op, [Map<String, dynamic>? p]) async {
    if (state.raw == null) return;

    if (op == "stat") {
      String res = await compute(processStats, Task(op, state.raw!, {}));
      state = ToolboxState(bytes: state.bytes, raw: state.raw, msg: res);
      notifyListeners();
      return;
    }

    state = ToolboxState(bytes: state.bytes, raw: state.raw, busy: true, msg: "Working...");
    notifyListeners();

    try {
      Uint8List res = await compute(processImage, Task(op, state.raw!, p ?? {}));
      state = ToolboxState(bytes: res, raw: state.raw, msg: "Done");
    } catch (e) {
      state = ToolboxState(bytes: state.bytes, raw: state.raw, msg: "Error: $e");
    }
    notifyListeners();
  }
}