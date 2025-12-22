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

// NEW: Compute Histogram
List<int> computeHistogram(Task task) {
  final api = NativeProxy();
  img.Image work = img.Image.from(task.source);
  if (work.numChannels != 4) {
    final rgba = img.Image(
      width: work.width,
      height: work.height,
      numChannels: 4,
    );
    img.compositeImage(rgba, work);
    work = rgba;
  }
  int byteSize = work.width * work.height * 4;
  Pointer<Uint8> ptr = malloc.allocate<Uint8>(byteSize);
  Pointer<Int32> bins = malloc.allocate<Int32>(256 * 4);

  try {
    ptr.asTypedList(byteSize).setAll(0, work.toUint8List());
    api.histogram(ptr, work.width, work.height, bins);
    return bins.asTypedList(256).toList();
  } finally {
    malloc.free(ptr);
    malloc.free(bins);
  }
}

Uint8List processImage(Task task) {
  final api = NativeProxy();

  img.Image work = img.Image.from(task.source);
  if (work.numChannels != 4) {
    final rgbaImage = img.Image(
      width: work.width,
      height: work.height,
      numChannels: 4,
    );
    img.compositeImage(rgbaImage, work);
    work = rgbaImage;
  }

  int byteSize = work.width * work.height * 4;
  Pointer<Uint8> ptr = malloc.allocate<Uint8>(byteSize);

  try {
    ptr.asTypedList(byteSize).setAll(0, work.toUint8List());
    var p = task.params;

    switch (task.action) {
      case 'move':
        api.move(ptr, work.width, work.height, p['x'] ?? 0, p['y'] ?? 0);
        break;
      case 'rot':
        api.rot(ptr, work.width, work.height, p['a'] ?? 0);
        break;
      case 'zoom':
        api.zoom(ptr, work.width, work.height, p['f'] ?? 1.0);
        break;
      case 'skew':
        api.shear(ptr, work.width, work.height, p['s'] ?? 0.0);
        break;

      case 'fh':
        api.flip(ptr, work.width, work.height, 1);
        break;
      case 'fv':
        api.flip(ptr, work.width, work.height, 0);
        break;
      case 'fb':
        api.flip(ptr, work.width, work.height, 2);
        break;

      case 'gray':
        api.gray(ptr, work.width, work.height);
        break;
      case 'neg':
        api.inv(ptr, work.width, work.height);
        break;
      case 'log':
        api.logOp(ptr, work.width, work.height);
        break;
      case 'gam':
        api.gamma(ptr, work.width, work.height, p['g'] ?? 1.0);
        break;
      case 'bit':
        api.bits(ptr, work.width, work.height, p['b'] ?? 7);
        break;
      case 'slc':
        api.slice(
          ptr,
          work.width,
          work.height,
          p['min'] ?? 100,
          p['max'] ?? 200,
        );
        break;

      case 'box':
        api.fBox(ptr, work.width, work.height);
        break;
      case 'pyr':
        api.fPyr(ptr, work.width, work.height);
        break;
      case 'cir':
        api.fCirc(ptr, work.width, work.height);
        break;
      case 'con':
        api.fCone(ptr, work.width, work.height);
        break;

      // NEW: Lab Functions
      case 'heq':
        api.histEq(ptr, work.width, work.height);
        break;
      case 'lap':
        api.laplacian(ptr, work.width, work.height);
        break;
      case 'sob':
        api.sobel(ptr, work.width, work.height);
        break;
      case 'med':
        api.median(ptr, work.width, work.height);
        break;
      case 'min':
        api.minFilter(ptr, work.width, work.height);
        break;
      case 'max':
        api.maxFilter(ptr, work.width, work.height);
        break;
      case 'ero':
        api.erode(ptr, work.width, work.height);
        break;
      case 'dil':
        api.dilate(ptr, work.width, work.height);
        break;

      // NEW: Additional Lab Features
      case 'noise':
        api.addNoise(ptr, work.width, work.height, p['amount'] ?? 5);
        break;
      case 'open':
        api.opening(ptr, work.width, work.height);
        break;
      case 'close':
        api.closing(ptr, work.width, work.height);
        break;
      case 'cstr':
        api.contrastStretch(ptr, work.width, work.height);
        break;
      case 'sobh':
        api.sobelH(ptr, work.width, work.height);
        break;
      case 'sobv':
        api.sobelV(ptr, work.width, work.height);
        break;
      case 'thresh':
        api.threshold(ptr, work.width, work.height, p['t'] ?? 128);
        break;
      case 'logedge':
        api.logEdge(ptr, work.width, work.height);
        break;

      // NEW: Diff Operation
      case 'diff':
        Uint8List baseBytes = p['base'];
        img.Image? baseImg = img.decodeImage(baseBytes);
        if (baseImg != null) {
          // Safety: resize to match
          if (baseImg.width != work.width || baseImg.height != work.height) {
            baseImg = img.copyResize(
              baseImg,
              width: work.width,
              height: work.height,
            );
          }
          if (baseImg.numChannels != 4) {
            final bRgba = img.Image(
              width: baseImg.width,
              height: baseImg.height,
              numChannels: 4,
            );
            img.compositeImage(bRgba, baseImg);
            baseImg = bRgba;
          }
          Pointer<Uint8> basePtr = malloc.allocate<Uint8>(byteSize);
          basePtr.asTypedList(byteSize).setAll(0, baseImg.toUint8List());
          api.difference(ptr, basePtr, work.width, work.height);
          malloc.free(basePtr);
        }
        break;
    }

    Uint8List raw = ptr.asTypedList(byteSize);
    img.Image out = img.Image.fromBytes(
      width: work.width,
      height: work.height,
      bytes: raw.buffer,
      order: img.ChannelOrder.rgba,
      numChannels: 4,
    );

    return Uint8List.fromList(img.encodeBmp(out));
  } finally {
    malloc.free(ptr);
  }
}

String processStats(Task task) {
  final api = NativeProxy();
  img.Image work = img.Image.from(task.source);
  if (work.numChannels != 4) {
    final rgbaImage = img.Image(
      width: work.width,
      height: work.height,
      numChannels: 4,
    );
    img.compositeImage(rgbaImage, work);
    work = rgbaImage;
  }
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
