import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../backend/worker.dart';

class ToolboxState {
  final Uint8List? bytes; // Current Image
  final Uint8List? original; // Original Image
  final img.Image? raw; // Current Image Object (for processing)
  final Uint8List? diff; // Difference Map
  final List<int>? hist; // Histogram
  final String msg;
  final bool busy;

  ToolboxState({
    this.bytes,
    this.original,
    this.raw,
    this.diff,
    this.hist,
    this.msg = "Ready",
    this.busy = false,
  });

  ToolboxState copyWith({
    Uint8List? bytes,
    Uint8List? original,
    img.Image? raw,
    Uint8List? diff,
    List<int>? hist,
    String? msg,
    bool? busy,
  }) {
    return ToolboxState(
      bytes: bytes ?? this.bytes,
      original: original ?? this.original,
      raw: raw ?? this.raw,
      diff: diff ?? this.diff,
      hist: hist ?? this.hist,
      msg: msg ?? this.msg,
      busy: busy ?? this.busy,
    );
  }
}

/// History entry for undo/redo
class HistoryEntry {
  final Uint8List bytes;
  final img.Image raw;
  final String operation;

  HistoryEntry(this.bytes, this.raw, this.operation);
}

class ToolboxProvider extends ChangeNotifier {
  ToolboxState state = ToolboxState();
  final _picker = ImagePicker();
  Uint8List? _baseBytes; // Raw original file bytes

  // History Stack
  final List<HistoryEntry> _history = [];
  int _historyIndex = -1;
  static const int _maxHistory = 20;

  // Getters for UI
  bool get canUndo => _historyIndex > 0;
  bool get canRedo => _historyIndex < _history.length - 1;
  int get historyCount => _history.length;
  int get currentStep => _historyIndex + 1;

  Future<void> import() async {
    final f = await _picker.pickImage(source: ImageSource.gallery);
    if (f == null) return;

    state = ToolboxState(busy: true, msg: "Loading...");
    notifyListeners();

    final b = await f.readAsBytes();
    final i = await compute(img.decodeImage, b);

    if (i != null) {
      _baseBytes = b;

      // Clear history and start fresh
      _history.clear();
      _historyIndex = -1;

      // Push initial state to history
      Uint8List encoded = Uint8List.fromList(img.encodeBmp(i));
      _pushHistory(encoded, i, "Loaded");

      state = ToolboxState(
        bytes: encoded,
        original: encoded,
        raw: i,
        msg: "${i.width}x${i.height} Loaded",
      );
    }
    notifyListeners();
  }

  void _pushHistory(Uint8List bytes, img.Image raw, String operation) {
    // Remove any redo states
    if (_historyIndex < _history.length - 1) {
      _history.removeRange(_historyIndex + 1, _history.length);
    }

    // Add new entry
    _history.add(HistoryEntry(bytes, raw, operation));

    // Limit history size
    if (_history.length > _maxHistory) {
      _history.removeAt(0);
    }

    _historyIndex = _history.length - 1;
  }

  void undo() {
    if (!canUndo) return;

    _historyIndex--;
    final entry = _history[_historyIndex];

    state = ToolboxState(
      bytes: entry.bytes,
      original: state.original,
      raw: entry.raw,
      msg: "Undo → ${entry.operation}",
    );
    notifyListeners();
  }

  void redo() {
    if (!canRedo) return;

    _historyIndex++;
    final entry = _history[_historyIndex];

    state = ToolboxState(
      bytes: entry.bytes,
      original: state.original,
      raw: entry.raw,
      msg: "Redo → ${entry.operation}",
    );
    notifyListeners();
  }

  void reset() {
    if (_history.isEmpty) return;

    // Go back to first history entry
    _historyIndex = 0;
    final entry = _history[0];

    state = ToolboxState(
      bytes: entry.bytes,
      original: entry.bytes,
      raw: entry.raw,
      msg: "Reset to Original",
    );
    notifyListeners();
  }

  Future<void> analyze() async {
    if (state.raw == null || _baseBytes == null) return;

    state = state.copyWith(busy: true, msg: "Analyzing...");
    notifyListeners();

    try {
      List<int> h = await compute(
        computeHistogram,
        Task("hist", state.raw!, {}),
      );
      Uint8List d = await compute(
        processImage,
        Task('diff', state.raw!, {'base': _baseBytes!}),
      );

      state = state.copyWith(
        diff: d,
        hist: h,
        busy: false,
        msg: "Analysis Complete",
      );
    } catch (e) {
      state = state.copyWith(busy: false, msg: "Analysis Error");
    }
    notifyListeners();
  }

  Future<void> run(String op, [Map<String, dynamic>? p]) async {
    if (state.raw == null) return;

    if (op == "stat") {
      String res = await compute(processStats, Task(op, state.raw!, {}));
      state = state.copyWith(msg: res);
      notifyListeners();
      return;
    }

    state = state.copyWith(busy: true, msg: "Applying...");
    notifyListeners();

    try {
      // Process using current image (for chaining)
      Uint8List res = await compute(
        processImage,
        Task(op, state.raw!, p ?? {}),
      );

      // Decode result back to raw for chained operations!
      img.Image? newRaw = await compute(img.decodeImage, res);

      if (newRaw != null) {
        // Get operation name for history
        String opName = _getOperationName(op);

        // Push to history
        _pushHistory(res, newRaw, opName);

        state = ToolboxState(
          bytes: res,
          original: state.original,
          raw: newRaw, // Updated raw for chaining!
          msg: "$opName Applied (${currentStep}/${historyCount})",
        );
      } else {
        state = state.copyWith(busy: false, msg: "Decode Error");
      }
    } catch (e) {
      state = state.copyWith(busy: false, msg: "Error: $e");
    }
    notifyListeners();
  }

  String _getOperationName(String op) {
    const names = {
      'move': 'Move',
      'rot': 'Rotate',
      'zoom': 'Zoom',
      'skew': 'Skew',
      'fh': 'Flip H',
      'fv': 'Flip V',
      'fb': 'Flip Both',
      'gray': 'Grayscale',
      'neg': 'Negative',
      'log': 'Log',
      'gam': 'Gamma',
      'bit': 'Bit Plane',
      'slc': 'Slice',
      'heq': 'Hist Eq',
      'box': 'Box',
      'pyr': 'Pyramid',
      'cir': 'Circular',
      'con': 'Cone',
      'med': 'Median',
      'min': 'Min',
      'max': 'Max',
      'lap': 'Laplacian',
      'sob': 'Sobel',
      'ero': 'Erode',
      'dil': 'Dilate',
    };
    return names[op] ?? op.toUpperCase();
  }
}
