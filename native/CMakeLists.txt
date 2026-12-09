# SPDX-License-Identifier: Apache-2.0
cmake_minimum_required(VERSION 3.15)
project(taiyin_dart_callbacks LANGUAGES C CXX)

set(DART_SDK "" CACHE PATH "Dart SDK directory containing include/dart_api_dl.h")
set(TAIYIN_INCLUDE_DIR "" CACHE PATH "Taiyin C ABI include directory")
find_package(Threads REQUIRED)

add_library(taiyin_dart_callbacks SHARED
    callback_bridge.cpp
    "${DART_SDK}/include/dart_api_dl.c"
)
target_include_directories(taiyin_dart_callbacks PRIVATE
    "${DART_SDK}/include"
    "${TAIYIN_INCLUDE_DIR}"
)
target_compile_features(taiyin_dart_callbacks PRIVATE cxx_std_11)
target_link_libraries(taiyin_dart_callbacks PRIVATE Threads::Threads)
set_target_properties(taiyin_dart_callbacks PROPERTIES
    C_VISIBILITY_PRESET hidden
    CXX_VISIBILITY_PRESET hidden
)
# Keep the Linux companion compatible with the same manylinux baseline.
if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    target_link_options(taiyin_dart_callbacks PRIVATE -static-libgcc -static-libstdc++)
endif()
if(WIN32)
    set_target_properties(taiyin_dart_callbacks PROPERTIES PREFIX "")
endif()
install(TARGETS taiyin_dart_callbacks LIBRARY DESTINATION lib RUNTIME DESTINATION bin)
install(FILES "${DART_SDK}/LICENSE" DESTINATION share/doc/taiyin-dart-callbacks
    RENAME dart-sdk.txt)
