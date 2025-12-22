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
                pixels[i+3] = 255; // Ensure Alpha
            }
        }
    }
}

extern "C" {
EXPORT void tb_gray(uint8_t* px, int w, int h) {
    for (int i = 0; i < w * h * 4; i += 4) {
        uint8_t g = (uint8_t)(0.299 * px[i] + 0.587 * px[i+1] + 0.114 * px[i+2]);
        px[i] = px[i+1] = px[i+2] = g;
        px[i+3] = 255;
    }
}
EXPORT void tb_invert(uint8_t* px, int w, int h) {
    for (int i = 0; i < w * h * 4; i += 4) {
        px[i]=255-px[i]; px[i+1]=255-px[i+1]; px[i+2]=255-px[i+2];
        px[i+3] = 255;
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
        px[i+3] = 255;
    }
}
EXPORT void tb_gamma(uint8_t* px, int w, int h, float g) {
    for (int i=0; i<w*h*4; i+=4) {
        for (int k=0; k<3; k++) {
            double n = px[i+k] / 255.0;
            px[i+k] = (uint8_t)(pow(n, g) * 255.0);
        }
        px[i+3] = 255;
    }
}
EXPORT void tb_bits(uint8_t* px, int w, int h, int b) {
    int m = 1 << b;
    for (int i=0; i<w*h*4; i+=4) {
        for (int k=0; k<3; k++) px[i+k] = (px[i+k] & m) ? 255 : 0;
        px[i+3] = 255;
    }
}
EXPORT void tb_slice(uint8_t* px, int w, int h, int min, int max) {
    for (int i=0; i<w*h*4; i+=4) {
        for (int k=0; k<3; k++) {
            if (px[i+k] > min && px[i+k] < max) px[i+k] = 255;
        }
        px[i+3] = 255;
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

// --- NEW ANALYSIS FUNCTIONS ---

EXPORT void tb_calc_hist(uint8_t* px, int w, int h, int32_t* bins) {
    memset(bins, 0, 256 * sizeof(int32_t));
    for (int i = 0; i < w * h * 4; i += 4) {
        // Luminance
        uint8_t l = (uint8_t)(0.299 * px[i] + 0.587 * px[i+1] + 0.114 * px[i+2]);
        bins[l]++;
    }
}

EXPORT void tb_calc_diff(uint8_t* px, uint8_t* orig, int w, int h) {
    for (int i = 0; i < w * h * 4; i++) {
        if ((i + 1) % 4 == 0) {
            px[i] = 255; // Alpha Opaque
        } else {
            int d = std::abs(px[i] - orig[i]);
            px[i] = (uint8_t)d;
        }
    }
}

// ============== NEW FUNCTIONS FROM LABS ==============

// Lab 5: Histogram Equalization
EXPORT void tb_histeq(uint8_t* px, int w, int h) {
    // Calculate histogram
    int hist[256] = {0};
    int total = w * h;
    
    for (int i = 0; i < total * 4; i += 4) {
        uint8_t gray = (uint8_t)(0.299 * px[i] + 0.587 * px[i+1] + 0.114 * px[i+2]);
        hist[gray]++;
    }
    
    // Calculate CDF
    int cdf[256] = {0};
    cdf[0] = hist[0];
    for (int i = 1; i < 256; i++) {
        cdf[i] = cdf[i-1] + hist[i];
    }
    
    // Find min CDF
    int cdfMin = 0;
    for (int i = 0; i < 256; i++) {
        if (cdf[i] > 0) { cdfMin = cdf[i]; break; }
    }
    
    // Create lookup table
    uint8_t lut[256];
    for (int i = 0; i < 256; i++) {
        lut[i] = (uint8_t)(((float)(cdf[i] - cdfMin) / (total - cdfMin)) * 255.0f);
    }
    
    // Apply equalization
    for (int i = 0; i < total * 4; i += 4) {
        uint8_t gray = (uint8_t)(0.299 * px[i] + 0.587 * px[i+1] + 0.114 * px[i+2]);
        uint8_t eq = lut[gray];
        px[i] = px[i+1] = px[i+2] = eq;
        px[i+3] = 255;
    }
}

// Lab 8: Laplacian Edge Detection
EXPORT void tb_laplacian(uint8_t* px, int w, int h) {
    float kernel[] = {1, 1, 1, 1, -8, 1, 1, 1, 1};
    run_conv(px, w, h, kernel, 3, 1.0f, 1);
}

// Lab 8: Sobel Edge Detection
EXPORT void tb_sobel(uint8_t* px, int w, int h) {
    std::vector<uint8_t> src(px, px + (w * h * 4));
    
    // Sobel kernels
    float kH[] = {-1, -2, -1, 0, 0, 0, 1, 2, 1};  // Horizontal
    float kV[] = {-1, 0, 1, -2, 0, 2, -1, 0, 1};  // Vertical
    
    std::vector<uint8_t> gxImg(w * h * 4);
    std::vector<uint8_t> gyImg(w * h * 4);
    
    memcpy(gxImg.data(), src.data(), w * h * 4);
    memcpy(gyImg.data(), src.data(), w * h * 4);
    
    run_conv(gxImg.data(), w, h, kH, 3, 1.0f, 1);
    run_conv(gyImg.data(), w, h, kV, 3, 1.0f, 1);
    
    // Combine: magnitude = sqrt(gx^2 + gy^2)
    for (int i = 0; i < w * h * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            float gx = gxImg[i + k];
            float gy = gyImg[i + k];
            float mag = sqrt(gx * gx + gy * gy);
            px[i + k] = (uint8_t)clamp_val(mag, 0.0f, 255.0f);
        }
        px[i + 3] = 255;
    }
}

// Lab 10: Order Statistics Filters (Median, Min, Max)
void order_stat_filter(uint8_t* px, int w, int h, int mode) {
    // mode: 0=min, 1=max, 2=median
    int kSize = 3;
    int offset = kSize / 2;
    std::vector<uint8_t> src(px, px + (w * h * 4));
    
    for (int y = offset; y < h - offset; y++) {
        for (int x = offset; x < w - offset; x++) {
            std::vector<uint8_t> rVals, gVals, bVals;
            rVals.reserve(9); gVals.reserve(9); bVals.reserve(9);
            
            for (int ky = -offset; ky <= offset; ky++) {
                for (int kx = -offset; kx <= offset; kx++) {
                    int idx = ((y + ky) * w + (x + kx)) * 4;
                    rVals.push_back(src[idx]);
                    gVals.push_back(src[idx + 1]);
                    bVals.push_back(src[idx + 2]);
                }
            }
            
            std::sort(rVals.begin(), rVals.end());
            std::sort(gVals.begin(), gVals.end());
            std::sort(bVals.begin(), bVals.end());
            
            int i = (y * w + x) * 4;
            if (mode == 0) { // Min
                px[i] = rVals.front();
                px[i+1] = gVals.front();
                px[i+2] = bVals.front();
            } else if (mode == 1) { // Max
                px[i] = rVals.back();
                px[i+1] = gVals.back();
                px[i+2] = bVals.back();
            } else { // Median
                px[i] = rVals[4];
                px[i+1] = gVals[4];
                px[i+2] = bVals[4];
            }
            px[i+3] = 255;
        }
    }
}

EXPORT void tb_median(uint8_t* px, int w, int h) {
    order_stat_filter(px, w, h, 2);
}

EXPORT void tb_min(uint8_t* px, int w, int h) {
    order_stat_filter(px, w, h, 0);
}

EXPORT void tb_max(uint8_t* px, int w, int h) {
    order_stat_filter(px, w, h, 1);
}

// Lab 10: Morphological Operations
EXPORT void tb_erode(uint8_t* px, int w, int h) {
    // 3x3 structuring element (all ones)
    int kSize = 3;
    int offset = kSize / 2;
    std::vector<uint8_t> src(px, px + (w * h * 4));
    
    for (int y = offset; y < h - offset; y++) {
        for (int x = offset; x < w - offset; x++) {
            uint8_t minR = 255, minG = 255, minB = 255;
            
            for (int ky = -offset; ky <= offset; ky++) {
                for (int kx = -offset; kx <= offset; kx++) {
                    int idx = ((y + ky) * w + (x + kx)) * 4;
                    if (src[idx] < minR) minR = src[idx];
                    if (src[idx+1] < minG) minG = src[idx+1];
                    if (src[idx+2] < minB) minB = src[idx+2];
                }
            }
            
            int i = (y * w + x) * 4;
            px[i] = minR; px[i+1] = minG; px[i+2] = minB; px[i+3] = 255;
        }
    }
}

EXPORT void tb_dilate(uint8_t* px, int w, int h) {
    int kSize = 3;
    int offset = kSize / 2;
    std::vector<uint8_t> src(px, px + (w * h * 4));
    
    for (int y = offset; y < h - offset; y++) {
        for (int x = offset; x < w - offset; x++) {
            uint8_t maxR = 0, maxG = 0, maxB = 0;
            
            for (int ky = -offset; ky <= offset; ky++) {
                for (int kx = -offset; kx <= offset; kx++) {
                    int idx = ((y + ky) * w + (x + kx)) * 4;
                    if (src[idx] > maxR) maxR = src[idx];
                    if (src[idx+1] > maxG) maxG = src[idx+1];
                    if (src[idx+2] > maxB) maxB = src[idx+2];
                }
            }
            
            int i = (y * w + x) * 4;
            px[i] = maxR; px[i+1] = maxG; px[i+2] = maxB; px[i+3] = 255;
        }
    }
}

// ==================== NEW LAB FEATURES ====================

// Add Salt and Pepper Noise
EXPORT void tb_add_noise(uint8_t* px, int w, int h, int amount) {
    int numPixels = w * h;
    int noisePixels = (numPixels * amount) / 100;
    
    for (int n = 0; n < noisePixels; n++) {
        int x = rand() % w;
        int y = rand() % h;
        int idx = (y * w + x) * 4;
        uint8_t val = (rand() % 2) ? 255 : 0;
        px[idx] = px[idx+1] = px[idx+2] = val;
        px[idx+3] = 255;
    }
}

// Opening: Erosion followed by Dilation
EXPORT void tb_opening(uint8_t* px, int w, int h) {
    tb_erode(px, w, h);
    tb_dilate(px, w, h);
}

// Closing: Dilation followed by Erosion
EXPORT void tb_closing(uint8_t* px, int w, int h) {
    tb_dilate(px, w, h);
    tb_erode(px, w, h);
}

// Contrast Stretching
EXPORT void tb_contrast_stretch(uint8_t* px, int w, int h) {
    uint8_t minVal = 255, maxVal = 0;
    
    for (int i = 0; i < w * h * 4; i += 4) {
        uint8_t gray = (uint8_t)(0.299 * px[i] + 0.587 * px[i+1] + 0.114 * px[i+2]);
        if (gray < minVal) minVal = gray;
        if (gray > maxVal) maxVal = gray;
    }
    
    float scale = (maxVal > minVal) ? 255.0f / (maxVal - minVal) : 1.0f;
    for (int i = 0; i < w * h * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            int stretched = (int)((px[i+k] - minVal) * scale);
            px[i+k] = (uint8_t)clamp_val(stretched, 0, 255);
        }
        px[i+3] = 255;
    }
}

// Sobel Horizontal Only
EXPORT void tb_sobel_h(uint8_t* px, int w, int h) {
    float kernel[] = {-1, -2, -1, 0, 0, 0, 1, 2, 1};
    run_conv(px, w, h, kernel, 3, 1.0f, 1);
}

// Sobel Vertical Only
EXPORT void tb_sobel_v(uint8_t* px, int w, int h) {
    float kernel[] = {-1, 0, 1, -2, 0, 2, -1, 0, 1};
    run_conv(px, w, h, kernel, 3, 1.0f, 1);
}

// Threshold Segmentation
EXPORT void tb_threshold(uint8_t* px, int w, int h, int thresh) {
    for (int i = 0; i < w * h * 4; i += 4) {
        uint8_t gray = (uint8_t)(0.299 * px[i] + 0.587 * px[i+1] + 0.114 * px[i+2]);
        uint8_t val = (gray > thresh) ? 255 : 0;
        px[i] = px[i+1] = px[i+2] = val;
        px[i+3] = 255;
    }
}

// Laplacian of Gaussian (LoG) Edge Detection
EXPORT void tb_log_edge(uint8_t* px, int w, int h) {
    // 5x5 LoG approximation kernel
    float kernel[] = {
        0, 0, -1, 0, 0,
        0, -1, -2, -1, 0,
        -1, -2, 16, -2, -1,
        0, -1, -2, -1, 0,
        0, 0, -1, 0, 0
    };
    run_conv(px, w, h, kernel, 5, 1.0f, 1);
}

// Calculate PSNR (returns value * 100 as int for FFI)
EXPORT int tb_calc_psnr(uint8_t* px, uint8_t* orig, int w, int h) {
    double mse = 0.0;
    int total = w * h;
    
    for (int i = 0; i < total * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            double diff = (double)px[i+k] - (double)orig[i+k];
            mse += diff * diff;
        }
    }
    mse /= (total * 3);
    
    if (mse == 0) return 10000; // 100.0 dB (perfect match)
    double psnr = 10.0 * log10((255.0 * 255.0) / mse);
    return (int)(psnr * 100);
}

// Calculate RMSE (returns value * 100 as int for FFI)
EXPORT int tb_calc_rmse(uint8_t* px, uint8_t* orig, int w, int h) {
    double mse = 0.0;
    int total = w * h;
    
    for (int i = 0; i < total * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            double diff = (double)px[i+k] - (double)orig[i+k];
            mse += diff * diff;
        }
    }
    mse /= (total * 3);
    return (int)(sqrt(mse) * 100);
}

}