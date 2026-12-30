# Extend only the pinned Web target, without modifying the core source tree.
cmake_minimum_required(VERSION 3.19)
set(calendar_bridge "${CMAKE_CURRENT_LIST_DIR}/calendar_bridge.cpp")
cmake_language(DEFER CALL target_sources taiyin_web PRIVATE "${calendar_bridge}")
cmake_language(DEFER CALL target_include_directories taiyin_web PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
