cmake_minimum_required(VERSION 3.22.1)

project(torrentflow_native LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Location of the Android ARM64 libraries installed through vcpkg
set(VCPKG_INSTALLED_DIR
    "D:/Development/vcpkg/installed/arm64-android"
)

list(APPEND CMAKE_PREFIX_PATH "${VCPKG_INSTALLED_DIR}")

find_package(LibtorrentRasterbar CONFIG REQUIRED)

add_library(
    torrentflow_native
    SHARED
    torrentflow_native.cpp
)

target_link_libraries(
    torrentflow_native
    PRIVATE
    LibtorrentRasterbar::torrent-rasterbar
    android
    log
)