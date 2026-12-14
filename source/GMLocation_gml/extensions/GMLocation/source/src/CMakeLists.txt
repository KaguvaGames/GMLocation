set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# GameMaker iOS integration (optional)
# =============================================================================
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

# =============================================================================
# Public headers for Apple XCFramework packaging
# =============================================================================
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")

set(EXT_PUBLIC_HEADERS_TVOS
    "${CMAKE_SOURCE_DIR}/src/tvos/${PROJECT_NAME}_tvos.h;${CMAKE_SOURCE_DIR}/code_gen/tvos/${PROJECT_NAME}Internal_tvos.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the tvOS xcframework")

# =============================================================================
# Sources
#   native/  the shared core + entry points (every platform but Android, which is Java) + the Windows (WinRT) and
#            Linux (none) backends, each guarded by #if
#   apple/   the CoreLocation backend, shared by macOS and iOS
#   ios/     the iOS Objective-C entry class
# =============================================================================
file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp")

if(APPLE)
  file(GLOB _APPLE_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/apple/*.mm")
  list(APPEND TARGET_SRCS ${_APPLE_SRCS})
  if(CMAKE_OSX_SYSROOT MATCHES "iphone")
    file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm")
    list(APPEND TARGET_SRCS ${_IOS_SRCS})
  else()
    target_link_libraries(${PROJECT_NAME} PRIVATE "-framework Foundation" "-framework CoreLocation" "-framework AppKit")
  endif()
endif()

target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")

if(WIN32)
  # C++/WinRT (Windows SDK 10.0.17134+): Windows.Devices.Geolocation, Windows.Devices.Sensors
  target_link_libraries(${PROJECT_NAME} PRIVATE windowsapp shell32)
  if(MSVC)
    target_compile_options(${PROJECT_NAME} PRIVATE /bigobj /EHsc)
  endif()
endif()

if(UNIX AND NOT APPLE AND NOT ANDROID)
  find_package(Threads REQUIRED)
  target_link_libraries(${PROJECT_NAME} PRIVATE Threads::Threads)
endif()
