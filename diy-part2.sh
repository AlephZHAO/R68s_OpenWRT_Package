#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
sed -i 's/192.168.1.1/10.0.0.1/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate

# Fix gn host build:
# 1) upstream gen.py now requires cipd (depot_tools) to fetch a pinned clang
#    toolchain on Linux; setting CXX makes gen.py use the system compiler
#    instead and skip the cipd step entirely.
# 2) the runner's system clang is 14, which fails to compile GN against
#    libstdc++ 12 ranges; use g++-12 instead. GCC 12 only knows the draft
#    spelling -std=c++2b, so patch gen.py to use it.
if [ -f feeds/helloworld/gn/Makefile ]; then
	sed -i 's#^\t$(PYTHON) $(HOST_BUILD_DIR)/build/gen.py \\#\tCXX=g++-12 LD=g++-12 AR=ar $(PYTHON) $(HOST_BUILD_DIR)/build/gen.py \\#' feeds/helloworld/gn/Makefile
	mkdir -p feeds/helloworld/gn/patches
	cat > feeds/helloworld/gn/patches/050-use-cxx2b-for-gcc12.patch <<'PATCH'
--- a/build/gen.py
+++ b/build/gen.py
@@ -505,9 +505,7 @@
   if not platform.is_msvc():
     clang_major = get_clang_major_version(cxx)
     # Clang before 17 uses the draft spelling for C++23.
-    cxx_standard = ('-std=c++2b'
-                    if clang_major is not None and clang_major < 17
-                    else '-std=c++23')
+    cxx_standard = '-std=c++2b'
 
     if options.debug:
       cflags.extend(['-O0', '-g'])
PATCH
fi

# Fix tuic-client build: upstream v2.1.0 moved sources into crates/tuic-client
# and no longer uses `#![feature(ip)]`, so the feed's old patch cannot apply.
rm -f feeds/helloworld/tuic-client/patches/001-Fix-rust-stable-build.patch
