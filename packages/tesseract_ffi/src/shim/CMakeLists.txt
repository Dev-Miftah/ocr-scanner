cmake_minimum_required(VERSION 3.22)
project(tesseract_ffi LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_VISIBILITY_INLINES_HIDDEN ON)

if(ANDROID)
  # Tesseract's exported target links CpuFeatures::ndk_compat on Android.
  find_package(CpuFeaturesNdkCompat CONFIG REQUIRED PATHS ${TFFI_DEPS_PREFIX} NO_DEFAULT_PATH)
endif()
find_package(Tesseract CONFIG REQUIRED PATHS ${TFFI_DEPS_PREFIX} NO_DEFAULT_PATH)

add_library(tesseract_ffi SHARED tffi.cpp)
target_compile_definitions(tesseract_ffi PRIVATE TFFI_BUILDING)
target_include_directories(tesseract_ffi PRIVATE ${TFFI_DEPS_PREFIX}/include)
target_link_libraries(tesseract_ffi PRIVATE Tesseract::libtesseract)

if(ANDROID)
  # 16 KB page alignment is required for Android 15+ devices.
  target_link_options(tesseract_ffi PRIVATE "-Wl,-z,max-page-size=16384" "-Wl,--exclude-libs,ALL")
  target_link_libraries(tesseract_ffi PRIVATE log)
elseif(UNIX AND NOT APPLE)
  target_link_options(tesseract_ffi PRIVATE "-Wl,--exclude-libs,ALL")
endif()

if(APPLE)
  set_target_properties(tesseract_ffi PROPERTIES INSTALL_NAME_DIR "@rpath")
  target_link_options(tesseract_ffi PRIVATE "-Wl,-exported_symbol,_tffi_*" "-Wl,-dead_strip")
endif()

install(TARGETS tesseract_ffi
  LIBRARY DESTINATION lib
  ARCHIVE DESTINATION lib
  RUNTIME DESTINATION bin)
