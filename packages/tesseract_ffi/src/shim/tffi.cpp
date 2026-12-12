#include "tffi.h"

#include <leptonica/allheaders.h>
#include <tesseract/baseapi.h>
#include <tesseract/ocrclass.h>

#include <cstring>
#include <string>
#include <vector>

namespace {

tesseract::TessBaseAPI* Api(void* handle) {
  return static_cast<tesseract::TessBaseAPI*>(handle);
}

// Tesseract polls this between words, which is our only hook for progress and cancel.
bool OnProgress(tesseract::ETEXT_DESC* monitor, int, int, int, int) {
  auto* control = static_cast<volatile int32_t*>(monitor->cancel_this);
  if (control != nullptr) {
    control[TFFI_CONTROL_PROGRESS] = monitor->progress;
  }
  return true;
}

bool ShouldCancel(void* cancel_this, int) {
  auto* control = static_cast<volatile int32_t*>(cancel_this);
  return control != nullptr && control[TFFI_CONTROL_CANCEL] != 0;
}

}  // namespace

extern "C" {

const char* tffi_version(void) { return tesseract::TessBaseAPI::Version(); }

void* tffi_create(void) {
  // Leptonica logs to stderr; Tesseract's debug helpers trigger harmless "missing codec" noise.
  setMsgSeverity(L_SEVERITY_NONE);
  return new tesseract::TessBaseAPI();
}

void tffi_destroy(void* handle) {
  auto* api = Api(handle);
  if (api == nullptr) return;
  api->End();
  delete api;
}

int tffi_init(void* handle, const char* datapath, const char* languages, int oem,
              const char* const* var_names, const char* const* var_values, int var_count) {
  std::vector<std::string> names;
  std::vector<std::string> values;
  for (int i = 0; i < var_count; ++i) {
    names.emplace_back(var_names[i]);
    values.emplace_back(var_values[i]);
  }
  return Api(handle)->Init(datapath, languages, static_cast<tesseract::OcrEngineMode>(oem),
                           nullptr, 0, &names, &values, false);
}

int tffi_set_variable(void* handle, const char* name, const char* value) {
  return Api(handle)->SetVariable(name, value) ? 1 : 0;
}

void tffi_set_page_seg_mode(void* handle, int mode) {
  Api(handle)->SetPageSegMode(static_cast<tesseract::PageSegMode>(mode));
}

void tffi_set_image(void* handle, const uint8_t* data, int width, int height,
                    int bytes_per_pixel, int bytes_per_line) {
  Api(handle)->SetImage(data, width, height, bytes_per_pixel, bytes_per_line);
}

void tffi_set_source_resolution(void* handle, int ppi) { Api(handle)->SetSourceResolution(ppi); }

int tffi_recognize(void* handle, volatile int32_t* control) {
  tesseract::ETEXT_DESC monitor;
  monitor.cancel = &ShouldCancel;
  monitor.progress_callback2 = &OnProgress;
  monitor.cancel_this = const_cast<int32_t*>(control);
  const int result = Api(handle)->Recognize(&monitor);
  if (control != nullptr && result == 0) control[TFFI_CONTROL_PROGRESS] = 100;
  return result;
}

char* tffi_get_utf8_text(void* handle) { return Api(handle)->GetUTF8Text(); }

char* tffi_get_tsv_text(void* handle) { return Api(handle)->GetTSVText(0); }

char* tffi_get_hocr_text(void* handle) { return Api(handle)->GetHOCRText(0); }

int tffi_mean_text_conf(void* handle) { return Api(handle)->MeanTextConf(); }

void tffi_free_text(char* text) { delete[] text; }

void tffi_clear(void* handle) { Api(handle)->Clear(); }

int tffi_detect_osd(void* handle, int* orient_deg, float* orient_conf, char* script_name,
                    int script_capacity, float* script_conf) {
  const char* script = nullptr;
  const bool ok =
      Api(handle)->DetectOrientationScript(orient_deg, orient_conf, &script, script_conf);
  if (script_name != nullptr && script_capacity > 0) {
    script_name[0] = '\0';
    if (ok && script != nullptr) {
      std::strncpy(script_name, script, script_capacity - 1);
      script_name[script_capacity - 1] = '\0';
    }
  }
  return ok ? 1 : 0;
}

}  // extern "C"
