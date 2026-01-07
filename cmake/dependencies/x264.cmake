#
# Copyright (C) 2025  Academy Software Foundation
#
# SPDX-License-Identifier: Apache-2.0
#

INCLUDE(ProcessorCount) # require CMake 3.15+
PROCESSORCOUNT(_cpu_count)

SET(_version
    "stable"
)

RV_CREATE_STANDARD_DEPS_VARIABLES("RV_DEPS_X264" "${_version}" "make" "./configure")
RV_SHOW_STANDARD_DEPS_VARIABLES()

SET(_download_url
    "https://code.videolan.org/videolan/x264/-/archive/stable/x264-stable.tar.gz"
)
SET(_download_hash
    "SHA256=1108b94cd4c6943bc569afff1f8ec8c6034594a80d2baebc2b043bb438847485"
)

SET(_install_dir
    ${RV_DEPS_BASE_DIR}/${_target}/install
)

# x264 configure options
SET(_configure_options)
LIST(APPEND _configure_options "--prefix=${_install_dir}")
LIST(APPEND _configure_options "--enable-shared")
LIST(APPEND _configure_options "--enable-pic")
LIST(APPEND _configure_options "--disable-cli")
LIST(APPEND _configure_options "--disable-lavf")
LIST(APPEND _configure_options "--disable-swscale")

IF(RV_TARGET_WINDOWS)
  # Windows specific configuration
  LIST(APPEND _configure_options "--toolchain=msvc")
  LIST(APPEND _configure_options "--host=x86_64-w64-mingw32")
ELSEIF(RV_TARGET_DARWIN)
  # macOS specific configuration
  IF(RV_TARGET_APPLE_ARM64)
    LIST(APPEND _configure_options "--host=aarch64-apple-darwin")
  ELSE()
    LIST(APPEND _configure_options "--host=x86_64-apple-darwin")
  ENDIF()
ELSE()
  # Linux configuration
  LIST(APPEND _configure_options "--host=x86_64-linux-gnu")
ENDIF()

# Build configuration
SET(_build_command)
IF(RV_TARGET_WINDOWS)
  SET(_build_command make -j${_cpu_count})
ELSE()
  SET(_build_command make -j${_cpu_count})
ENDIF()

EXTERNALPROJECT_ADD(
  ${_target}
  URL ${_download_url}
  URL_HASH ${_download_hash}
  DOWNLOAD_NAME ${_target}_external_project.tar.gz
  DOWNLOAD_DIR ${RV_DEPS_DOWNLOAD_DIR}
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
  SOURCE_DIR ${_source_dir}
  BINARY_DIR ${_source_dir}
  INSTALL_DIR ${_install_dir}
  CONFIGURE_COMMAND
    ${CMAKE_COMMAND} -E env ${RV_DEPS_BASE_ENV_VARS}
    <SOURCE_DIR>/configure ${_configure_options}
  BUILD_COMMAND
    ${CMAKE_COMMAND} -E env ${RV_DEPS_BASE_ENV_VARS}
    ${_build_command}
  INSTALL_COMMAND
    ${CMAKE_COMMAND} -E env ${RV_DEPS_BASE_ENV_VARS}
    make install
  BUILD_IN_SOURCE FALSE
  BUILD_ALWAYS FALSE
  BUILD_BYPRODUCTS ${_install_dir}/lib/${CMAKE_SHARED_LIBRARY_PREFIX}x264${CMAKE_SHARED_LIBRARY_SUFFIX}
  USES_TERMINAL_BUILD TRUE
)

# Add x264 as a dependency to FFmpeg and enable libx264 encoder
SET_PROPERTY(
  GLOBAL APPEND
  PROPERTY "RV_FFMPEG_DEPENDS" "${_target}"
)

SET_PROPERTY(
  GLOBAL APPEND
  PROPERTY "RV_FFMPEG_EXTERNAL_LIBS" "--enable-gpl"
)

SET_PROPERTY(
  GLOBAL APPEND
  PROPERTY "RV_FFMPEG_EXTERNAL_LIBS" "--enable-version3"
)

SET_PROPERTY(
  GLOBAL APPEND
  PROPERTY "RV_FFMPEG_EXTERNAL_LIBS" "--enable-libx264"
)

# Add x264 library and include paths to FFmpeg
SET_PROPERTY(
  GLOBAL APPEND
  PROPERTY "RV_FFMPEG_EXTRA_LDFLAGS" "-L${_install_dir}/lib"
)

SET_PROPERTY(
  GLOBAL APPEND  
  PROPERTY "RV_FFMPEG_EXTRA_CFLAGS" "-I${_install_dir}/include"
)

# Add x264 pkgconfig path for FFmpeg to find x264
SET_PROPERTY(
  GLOBAL APPEND
  PROPERTY "RV_FFMPEG_PKG_CONFIG_PATHS" "${_install_dir}/lib/pkgconfig"
)

ADD_CUSTOM_TARGET(
  ${_target}_stage_target ALL
  COMMENT "Staging ${_target} for install"
  DEPENDS ${_target}
)

LIST(APPEND RV_DEPS_LIST ${_target})