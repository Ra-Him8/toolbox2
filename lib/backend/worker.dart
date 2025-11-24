import 'dart:ffi';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'package:image/image.dart' as img;
import 'native_proxy.dart';

class Task {
  final String action;
  final img.Image source;
  final Map<String, dynamic> params;
  Task(this.action, this.source, this.params);
}

Uint8List processImage(Task task) {
  final api = NativeProxy();

  // 1. Standardize Image to RGBA (4 Channels)
  img.Image work = img.Image.from(task.source);

  // Force convert to RGBA if it isn't already
  if (work.numChannels != 4) {
    final rgbaImage = img.Image(
      width: work.width,
      height: work.height,
      numChannels: 4,
    );
    img.compositeImage(rgbaImage, work);
    work = rgbaImage;
  }

  // 2. Calculate Total Bytes (CRITICAL FIX)
  // Previous error was using work.length (pixels) instead of byte length
  int byteSize = work.width * work.height * 4;

  // 3. Allocate Native Memory
  Pointer<Uint8> ptr = malloc.allocate<Uint8>(byteSize);

  try {
    // 4. Copy Pixel Data safely
    // We use 'byteSize' here to ensure the list is the correct size
    ptr.asTypedList(byteSize).setAll(0, work.toUint8List());

    var p = task.params;

    // 5. Execute C++ Logic
    switch (task.action) {
      case 'move': api.move(ptr, work.width, work.height, p['x']??0, p['y']??0); break;
      case 'rot': api.rot(ptr, work.width, work.height, p['a']??0); break;
      case 'zoom': api.zoom(ptr, work.width, work.height, p['f']??1.0); break;
      case 'skew': api.shear(ptr, work.width, work.height, p['s']??0.0); break;

      case 'fh': api.flip(ptr, work.width, work.height, 1); break;
      case 'fv': api.flip(ptr, work.width, work.height, 0); break;
      case 'fb': api.flip(ptr, work.width, work.height, 2); break;

      case 'gray': api.gray(ptr, work.width, work.height); break;
      case 'neg': api.inv(ptr, work.width, work.height); break;
      case 'log': api.logOp(ptr, work.width, work.height); break;
      case 'gam': api.gamma(ptr, work.width, work.height, p['g']??1.0); break;
      case 'bit': api.bits(ptr, work.width, work.height, p['b']??7); break;
      case 'slc': api.slice(ptr, work.width, work.height, p['min']??100, p['max']??200); break;

      case 'box': api.fBox(ptr, work.width, work.height); break;
      case 'pyr': api.fPyr(ptr, work.width, work.height); break;
      case 'cir': api.fCirc(ptr, work.width, work.height); break;
      case 'con': api.fCone(ptr, work.width, work.height); break;
    }

    // 6. Retrieve Result
    Uint8List raw = ptr.asTypedList(byteSize);

    // 7. Reconstruct Image
    img.Image out = img.Image.fromBytes(
        width: work.width,
        height: work.height,
        bytes: raw.buffer,
        order: img.ChannelOrder.rgba,
        numChannels: 4
    );

    // Encode as BMP for speed
    return Uint8List.fromList(img.encodeBmp(out));

  } finally {
    malloc.free(ptr);
  }
}

String processStats(Task task) {
  final api = NativeProxy();

  // Ensure 4-channel setup for stats too
  img.Image work = img.Image.from(task.source);
  if (work.numChannels != 4) {
    final rgbaImage = img.Image(width: work.width, height: work.height, numChannels: 4);
    img.compositeImage(rgbaImage, work);
    work = rgbaImage;
  }

  // Correct Size Calculation
  int byteSize = work.width * work.height * 4;

  Pointer<Uint8> ptr = malloc.allocate<Uint8>(byteSize);
  try {
    ptr.asTypedList(byteSize).setAll(0, work.toUint8List());
    var s = api.stats(ptr, work.width, work.height);
    return "Intensity Range: ${s[0]} (Min) - ${s[1]} (Max)";
  } finally {
    malloc.free(ptr);
  }
}