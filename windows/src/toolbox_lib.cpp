#include <cstdint>
#include <algorithm>
#include <cmath>
#include <cstring>
#include <vector>

#define EXPORT __declspec(dllexport)
#define PI 3.14159265358979323846

template <typename T>
T clamp_val(T value, T low, T high) {
    if (value < low) return low;
    if (value > high) return high;
    return value;
}

void run_conv(uint8_t* pixels, int w, int h, const float* kernel, int kSize, float divisor, int iterations) {
    int offset = kSize / 2;
    for (int iter = 0; iter < iterations; iter++) {
        std::vector<uint8_t> src(pixels, pixels + (w * h * 4));
#ifdef _OPENMP
#pragma omp parallel for
#endif
        for (int y = 0; y < h; y++) {
            for (int x = 0; x < w; x++) {
                float r = 0, g = 0, b = 0;
                for (int ky = -offset; ky <= offset; ky++) {
                    for (int kx = -offset; kx <= offset; kx++) {
                        int py = clamp_val(y + ky, 0, h - 1);
                        int px = clamp_val(x + kx, 0, w - 1);
                        int idx = (py * w + px) * 4;
                        int kIdx = (ky + offset) * kSize + (kx + offset);
                        r += src[idx] * kernel[kIdx];
                        g += src[idx+1] * kernel[kIdx];
                        b += src[idx+2] * kernel[kIdx];
                    }
                }
                int i = (y * w + x) * 4;
                pixels[i]   = (uint8_t)clamp_val(r / divisor, 0.0f, 255.0f);
                pixels[i+1] = (uint8_t)clamp_val(g / divisor, 0.0f, 255.0f);
                pixels[i+2] = (uint8_t)clamp_val(b / divisor, 0.0f, 255.0f);
            }
        }
    }
}

extern "C" {
EXPORT void tb_gray(uint8_t* px, int w, int h) {
    for (int i = 0; i < w * h * 4; i += 4) {
        uint8_t g = (uint8_t)(0.299 * px[i] + 0.587 * px[i+1] + 0.114 * px[i+2]);
        px[i] = px[i+1] = px[i+2] = g;
    }
}
EXPORT void tb_invert(uint8_t* px, int w, int h) {
    for (int i = 0; i < w * h * 4; i += 4) {
        px[i]=255-px[i]; px[i+1]=255-px[i+1]; px[i+2]=255-px[i+2];
    }
}
EXPORT void tb_flip(uint8_t* px, int w, int h, int m) {
    std::vector<uint8_t> tmp(px, px + (w * h * 4));
    for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
            int sx = x, sy = y;
            if (m == 1) sx = w - 1 - x;
            else if (m == 0) sy = h - 1 - y;
            else { sx = w - 1 - x; sy = h - 1 - y; }
            memcpy(&px[(y*w+x)*4], &tmp[(sy*w+sx)*4], 4);
        }
    }
}
EXPORT void tb_move(uint8_t* px, int w, int h, int tx, int ty) {
    std::vector<uint8_t> tmp(px, px + (w * h * 4));
    memset(px, 0, w * h * 4);
    for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
            int sx = x - tx; int sy = y - ty;
            if (sx >= 0 && sx < w && sy >= 0 && sy < h) {
                memcpy(&px[(y*w+x)*4], &tmp[(sy*w+sx)*4], 4);
            }
        }
    }
}
EXPORT void tb_zoom(uint8_t* px, int w, int h, float f) {
    if (f <= 0) return;
    std::vector<uint8_t> tmp(px, px + (w * h * 4));
    int cx = w/2, cy = h/2;
    for (int y=0; y<h; y++) {
        for (int x=0; x<w; x++) {
            float sx = (x - cx)/f + cx; float sy = (y - cy)/f + cy;
            int isx = (int)sx; int isy = (int)sy;
            if (isx >= 0 && isx < w && isy >= 0 && isy < h) {
                memcpy(&px[(y*w+x)*4], &tmp[(isy*w+isx)*4], 4);
            } else { memset(&px[(y*w+x)*4], 0, 3); px[(y*w+x)*4+3]=255; }
        }
    }
}
EXPORT void tb_rotate(uint8_t* px, int w, int h, int d) {
    std::vector<uint8_t> tmp(px, px + (w * h * 4));
    memset(px, 0, w * h * 4);
    float r = (float)(d * PI / 180.0f);
    float c = cos(r), s = sin(r);
    int cx = w/2, cy = h/2;
    for (int y=0; y<h; y++) {
        for (int x=0; x<w; x++) {
            float dx = (float)(x - cx); float dy = (float)(y - cy);
            int sx = (int)((dx * c + dy * s) + cx);
            int sy = (int)((-dx * s + dy * c) + cy);
            if (sx >= 0 && sx < w && sy >= 0 && sy < h) {
                memcpy(&px[(y*w+x)*4], &tmp[(sy*w+sx)*4], 4);
            } else { px[(y*w+x)*4+3] = 255; }
        }
    }
}
EXPORT void tb_shear(uint8_t* px, int w, int h, float v) {
    std::vector<uint8_t> tmp(px, px + (w * h * 4));
    memset(px, 0, w * h * 4);
    int cy = h/2;
    for (int y=0; y<h; y++) {
        for (int x=0; x<w; x++) {
            int sx = (int)(x - v * (y - cy));
            if (sx >= 0 && sx < w) { memcpy(&px[(y*w+x)*4], &tmp[(y*w+sx)*4], 4); }
            else { px[(y*w+x)*4+3] = 255; }
        }
    }
}
EXPORT void tb_log(uint8_t* px, int w, int h) {
    double c = 255.0 / log(256.0);
    for (int i=0; i<w*h*4; i+=4) {
        for (int k=0; k<3; k++) px[i+k] = (uint8_t)(c * log(1.0 + px[i+k]));
    }
}
EXPORT void tb_gamma(uint8_t* px, int w, int h, float g) {
    for (int i=0; i<w*h*4; i+=4) {
        for (int k=0; k<3; k++) {
            double n = px[i+k] / 255.0;
            px[i+k] = (uint8_t)(pow(n, g) * 255.0);
        }
    }
}
EXPORT void tb_bits(uint8_t* px, int w, int h, int b) {
    int m = 1 << b;
    for (int i=0; i<w*h*4; i+=4) {
        for (int k=0; k<3; k++) px[i+k] = (px[i+k] & m) ? 255 : 0;
    }
}
EXPORT void tb_slice(uint8_t* px, int w, int h, int min, int max) {
    for (int i=0; i<w*h*4; i+=4) {
        for (int k=0; k<3; k++) {
            if (px[i+k] > min && px[i+k] < max) px[i+k] = 255;
        }
    }
}
EXPORT int tb_stats(uint8_t* px, int w, int h) {
    uint8_t mn = 255, mx = 0;
    for (int i=0; i<w*h*4; i+=4) {
        uint8_t l = (uint8_t)(0.299*px[i] + 0.587*px[i+1] + 0.114*px[i+2]);
        if (l < mn) mn = l; if (l > mx) mx = l;
    }
    return (mn << 16) | mx;
}
EXPORT void tb_box(uint8_t* px, int w, int h) {
    float k[] = {1,1,1, 1,1,1, 1,1,1};
    run_conv(px, w, h, k, 3, 9.0f, 20);
}
EXPORT void tb_pyr(uint8_t* px, int w, int h) {
    float k[] = {1,2,3,2,1, 2,4,6,4,2, 3,6,9,6,3, 2,4,6,4,2, 1,2,3,2,1};
    run_conv(px, w, h, k, 5, 81.0f, 10);
}
EXPORT void tb_circ(uint8_t* px, int w, int h) {
    float k[] = {0,1,1,1,0, 1,1,1,1,1, 1,1,1,1,1, 1,1,1,1,1, 0,1,1,1,0};
    run_conv(px, w, h, k, 5, 21.0f, 10);
}
EXPORT void tb_cone(uint8_t* px, int w, int h) {
    float k[] = {0,0,1,0,0, 0,2,2,2,0, 1,2,5,2,1, 0,2,2,2,0, 0,0,1,0,0};
    run_conv(px, w, h, k, 5, 25.0f, 20);
}
}