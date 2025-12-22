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

// NEW TYPEDEFS
typedef HistFn = Void Function(Pointer<Uint8>, Int32, Int32, Pointer<Int32>);
typedef DHist = void Function(Pointer<Uint8>, int, int, Pointer<Int32>);
typedef DiffFn = Void Function(Pointer<Uint8>, Pointer<Uint8>, Int32, Int32);
typedef DDiff = void Function(Pointer<Uint8>, Pointer<Uint8>, int, int);
typedef MetricFn = Int32 Function(Pointer<Uint8>, Pointer<Uint8>, Int32, Int32);
typedef DMetric = int Function(Pointer<Uint8>, Pointer<Uint8>, int, int);

/// Optimized NativeProxy with cached function lookups for better performance.
/// Function pointers are resolved once at construction time instead of on every call.
class NativeProxy {
  late final DynamicLibrary _lib;

  // Cached function pointers - resolved once for maximum performance
  late final DVoid _gray;
  late final DVoid _inv;
  late final DInt _flip;
  late final DParam _move;
  late final DFloat _zoom;
  late final DInt _rot;
  late final DFloat _shear;
  late final DVoid _log;
  late final DFloat _gamma;
  late final DInt _bits;
  late final DParam _slice;
  late final DVoid _box;
  late final DVoid _pyr;
  late final DVoid _circ;
  late final DVoid _cone;
  late final DStat _stats;
  late final DHist _histogram;
  late final DDiff _difference;
  late final DVoid _histEq;
  late final DVoid _laplacian;
  late final DVoid _sobel;
  late final DVoid _median;
  late final DVoid _minFilter;
  late final DVoid _maxFilter;
  late final DVoid _erode;
  late final DVoid _dilate;
  // NEW function pointers
  late final DInt _addNoise;
  late final DVoid _opening;
  late final DVoid _closing;
  late final DVoid _contrastStretch;
  late final DVoid _sobelH;
  late final DVoid _sobelV;
  late final DInt _threshold;
  late final DVoid _logEdge;
  late final DMetric _calcPsnr;
  late final DMetric _calcRmse;

  NativeProxy() {
    if (Platform.isWindows) {
      _lib = DynamicLibrary.open('toolbox_plugin.dll');
    } else {
      throw UnimplementedError('Windows Only');
    }

    // Cache all function lookups at construction time
    _gray = _lib.lookupFunction<VFn, DVoid>('tb_gray');
    _inv = _lib.lookupFunction<VFn, DVoid>('tb_invert');
    _flip = _lib.lookupFunction<IFn, DInt>('tb_flip');
    _move = _lib.lookupFunction<PFn, DParam>('tb_move');
    _zoom = _lib.lookupFunction<FFn, DFloat>('tb_zoom');
    _rot = _lib.lookupFunction<IFn, DInt>('tb_rotate');
    _shear = _lib.lookupFunction<FFn, DFloat>('tb_shear');
    _log = _lib.lookupFunction<VFn, DVoid>('tb_log');
    _gamma = _lib.lookupFunction<FFn, DFloat>('tb_gamma');
    _bits = _lib.lookupFunction<IFn, DInt>('tb_bits');
    _slice = _lib.lookupFunction<PFn, DParam>('tb_slice');
    _box = _lib.lookupFunction<VFn, DVoid>('tb_box');
    _pyr = _lib.lookupFunction<VFn, DVoid>('tb_pyr');
    _circ = _lib.lookupFunction<VFn, DVoid>('tb_circ');
    _cone = _lib.lookupFunction<VFn, DVoid>('tb_cone');
    _stats = _lib.lookupFunction<SFn, DStat>('tb_stats');
    _histogram = _lib.lookupFunction<HistFn, DHist>('tb_calc_hist');
    _difference = _lib.lookupFunction<DiffFn, DDiff>('tb_calc_diff');
    _histEq = _lib.lookupFunction<VFn, DVoid>('tb_histeq');
    _laplacian = _lib.lookupFunction<VFn, DVoid>('tb_laplacian');
    _sobel = _lib.lookupFunction<VFn, DVoid>('tb_sobel');
    _median = _lib.lookupFunction<VFn, DVoid>('tb_median');
    _minFilter = _lib.lookupFunction<VFn, DVoid>('tb_min');
    _maxFilter = _lib.lookupFunction<VFn, DVoid>('tb_max');
    _erode = _lib.lookupFunction<VFn, DVoid>('tb_erode');
    _dilate = _lib.lookupFunction<VFn, DVoid>('tb_dilate');
    // NEW function lookups
    _addNoise = _lib.lookupFunction<IFn, DInt>('tb_add_noise');
    _opening = _lib.lookupFunction<VFn, DVoid>('tb_opening');
    _closing = _lib.lookupFunction<VFn, DVoid>('tb_closing');
    _contrastStretch = _lib.lookupFunction<VFn, DVoid>('tb_contrast_stretch');
    _sobelH = _lib.lookupFunction<VFn, DVoid>('tb_sobel_h');
    _sobelV = _lib.lookupFunction<VFn, DVoid>('tb_sobel_v');
    _threshold = _lib.lookupFunction<IFn, DInt>('tb_threshold');
    _logEdge = _lib.lookupFunction<VFn, DVoid>('tb_log_edge');
    _calcPsnr = _lib.lookupFunction<MetricFn, DMetric>('tb_calc_psnr');
    _calcRmse = _lib.lookupFunction<MetricFn, DMetric>('tb_calc_rmse');
  }

  // Use cached function pointers for calls
  void gray(Pointer<Uint8> p, int w, int h) => _gray(p, w, h);
  void inv(Pointer<Uint8> p, int w, int h) => _inv(p, w, h);
  void flip(Pointer<Uint8> p, int w, int h, int m) => _flip(p, w, h, m);
  void move(Pointer<Uint8> p, int w, int h, int x, int y) =>
      _move(p, w, h, x, y);
  void zoom(Pointer<Uint8> p, int w, int h, double f) => _zoom(p, w, h, f);
  void rot(Pointer<Uint8> p, int w, int h, int d) => _rot(p, w, h, d);
  void shear(Pointer<Uint8> p, int w, int h, double v) => _shear(p, w, h, v);
  void logOp(Pointer<Uint8> p, int w, int h) => _log(p, w, h);
  void gamma(Pointer<Uint8> p, int w, int h, double g) => _gamma(p, w, h, g);
  void bits(Pointer<Uint8> p, int w, int h, int b) => _bits(p, w, h, b);
  void slice(Pointer<Uint8> p, int w, int h, int l, int hi) =>
      _slice(p, w, h, l, hi);
  void fBox(Pointer<Uint8> p, int w, int h) => _box(p, w, h);
  void fPyr(Pointer<Uint8> p, int w, int h) => _pyr(p, w, h);
  void fCirc(Pointer<Uint8> p, int w, int h) => _circ(p, w, h);
  void fCone(Pointer<Uint8> p, int w, int h) => _cone(p, w, h);

  List<int> stats(Pointer<Uint8> p, int w, int h) {
    int res = _stats(p, w, h);
    return [(res >> 16) & 0xFF, res & 0xFF];
  }

  void histogram(Pointer<Uint8> p, int w, int h, Pointer<Int32> bins) =>
      _histogram(p, w, h, bins);

  void difference(Pointer<Uint8> curr, Pointer<Uint8> orig, int w, int h) =>
      _difference(curr, orig, w, h);

  void histEq(Pointer<Uint8> p, int w, int h) => _histEq(p, w, h);
  void laplacian(Pointer<Uint8> p, int w, int h) => _laplacian(p, w, h);
  void sobel(Pointer<Uint8> p, int w, int h) => _sobel(p, w, h);
  void median(Pointer<Uint8> p, int w, int h) => _median(p, w, h);
  void minFilter(Pointer<Uint8> p, int w, int h) => _minFilter(p, w, h);
  void maxFilter(Pointer<Uint8> p, int w, int h) => _maxFilter(p, w, h);
  void erode(Pointer<Uint8> p, int w, int h) => _erode(p, w, h);
  void dilate(Pointer<Uint8> p, int w, int h) => _dilate(p, w, h);

  // NEW methods
  void addNoise(Pointer<Uint8> p, int w, int h, int amount) =>
      _addNoise(p, w, h, amount);
  void opening(Pointer<Uint8> p, int w, int h) => _opening(p, w, h);
  void closing(Pointer<Uint8> p, int w, int h) => _closing(p, w, h);
  void contrastStretch(Pointer<Uint8> p, int w, int h) =>
      _contrastStretch(p, w, h);
  void sobelH(Pointer<Uint8> p, int w, int h) => _sobelH(p, w, h);
  void sobelV(Pointer<Uint8> p, int w, int h) => _sobelV(p, w, h);
  void threshold(Pointer<Uint8> p, int w, int h, int thresh) =>
      _threshold(p, w, h, thresh);
  void logEdge(Pointer<Uint8> p, int w, int h) => _logEdge(p, w, h);

  double calcPsnr(Pointer<Uint8> curr, Pointer<Uint8> orig, int w, int h) {
    int res = _calcPsnr(curr, orig, w, h);
    return res / 100.0;
  }

  double calcRmse(Pointer<Uint8> curr, Pointer<Uint8> orig, int w, int h) {
    int res = _calcRmse(curr, orig, w, h);
    return res / 100.0;
  }
}
