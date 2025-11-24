import 'dart:ffi';
import 'dart:io';

typedef VFn = Void Function(Pointer<Uint8>, Int32, Int32);
typedef DVoid = void Function(Pointer<Uint8>, int, int);
typedef PFn = Void Function(Pointer<Uint8>, Int32, Int32, Int32, Int32);
typedef DParam = void Function(Pointer<Uint8>, int, int, int, int);
typedef FFn = Void Function(Pointer<Uint8>, Int32, Int32, Float);
typedef DFloat = void Function(Pointer<Uint8>, int, int, double);
typedef IFn = Void Function(Pointer<Uint8>, Int32, Int32, Int32);
typedef DInt = void Function(Pointer<Uint8>, int, int, int);
typedef SFn = Int32 Function(Pointer<Uint8>, Int32, Int32);
typedef DStat = int Function(Pointer<Uint8>, int, int);

class NativeProxy {
  late DynamicLibrary _lib;

  NativeProxy() {
    if (Platform.isWindows) {
      // IMPORTANT: Must match CMakeLists.txt OUTPUT_NAME
      _lib = DynamicLibrary.open('toolbox_plugin.dll');
    } else { throw UnimplementedError('Windows Only'); }
  }

  void gray(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<VFn, DVoid>('tb_gray')(p, w, h);
  void inv(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<VFn, DVoid>('tb_invert')(p, w, h);
  void flip(Pointer<Uint8> p, int w, int h, int m) => _lib.lookupFunction<IFn, DInt>('tb_flip')(p, w, h, m);
  void move(Pointer<Uint8> p, int w, int h, int x, int y) => _lib.lookupFunction<PFn, DParam>('tb_move')(p, w, h, x, y);
  void zoom(Pointer<Uint8> p, int w, int h, double f) => _lib.lookupFunction<FFn, DFloat>('tb_zoom')(p, w, h, f);
  void rot(Pointer<Uint8> p, int w, int h, int d) => _lib.lookupFunction<IFn, DInt>('tb_rotate')(p, w, h, d);
  void shear(Pointer<Uint8> p, int w, int h, double v) => _lib.lookupFunction<FFn, DFloat>('tb_shear')(p, w, h, v);
  void logOp(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<VFn, DVoid>('tb_log')(p, w, h);
  void gamma(Pointer<Uint8> p, int w, int h, double g) => _lib.lookupFunction<FFn, DFloat>('tb_gamma')(p, w, h, g);
  void bits(Pointer<Uint8> p, int w, int h, int b) => _lib.lookupFunction<IFn, DInt>('tb_bits')(p, w, h, b);
  void slice(Pointer<Uint8> p, int w, int h, int l, int hi) => _lib.lookupFunction<PFn, DParam>('tb_slice')(p, w, h, l, hi);
  void fBox(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<VFn, DVoid>('tb_box')(p, w, h);
  void fPyr(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<VFn, DVoid>('tb_pyr')(p, w, h);
  void fCirc(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<VFn, DVoid>('tb_circ')(p, w, h);
  void fCone(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<VFn, DVoid>('tb_cone')(p, w, h);

  List<int> stats(Pointer<Uint8> p, int w, int h) {
    int res = _lib.lookupFunction<SFn, DStat>('tb_stats')(p, w, h);
    return [(res >> 16) & 0xFF, res & 0xFF];
  }
}