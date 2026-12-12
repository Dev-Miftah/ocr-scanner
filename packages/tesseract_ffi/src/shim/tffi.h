// Minimal C surface over Tesseract's C++ API, shaped for Dart FFI.
#ifndef TESSERACT_FFI_H_
#define TESSERACT_FFI_H_

#include <stdint.h>

#if defined(_WIN32)
#define TFFI_EXPORT __declspec(dllexport)
#else
#define TFFI_EXPORT __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

// control[0]: set to non-zero by the caller to cancel recognition.
// control[1]: written by the engine, recognition progress 0..100.
enum { TFFI_CONTROL_CANCEL = 0, TFFI_CONTROL_PROGRESS = 1, TFFI_CONTROL_LENGTH = 2 };

TFFI_EXPORT const char* tffi_version(void);
TFFI_EXPORT void* tffi_create(void);
TFFI_EXPORT void tffi_destroy(void* handle);

TFFI_EXPORT int tffi_init(void* handle, const char* datapath, const char* languages, int oem,
                          const char* const* var_names, const char* const* var_values,
                          int var_count);
TFFI_EXPORT int tffi_set_variable(void* handle, const char* name, const char* value);
TFFI_EXPORT void tffi_set_page_seg_mode(void* handle, int mode);
TFFI_EXPORT void tffi_set_image(void* handle, const uint8_t* data, int width, int height,
                                int bytes_per_pixel, int bytes_per_line);
TFFI_EXPORT void tffi_set_source_resolution(void* handle, int ppi);

TFFI_EXPORT int tffi_recognize(void* handle, volatile int32_t* control);
TFFI_EXPORT char* tffi_get_utf8_text(void* handle);
TFFI_EXPORT char* tffi_get_tsv_text(void* handle);
TFFI_EXPORT char* tffi_get_hocr_text(void* handle);
TFFI_EXPORT int tffi_mean_text_conf(void* handle);
TFFI_EXPORT void tffi_free_text(char* text);
TFFI_EXPORT void tffi_clear(void* handle);

// Returns 1 on success. script_name receives a NUL-terminated copy (truncated to capacity).
TFFI_EXPORT int tffi_detect_osd(void* handle, int* orient_deg, float* orient_conf,
                                char* script_name, int script_capacity, float* script_conf);

#ifdef __cplusplus
}
#endif

#endif  // TESSERACT_FFI_H_
