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

# Fix gn host build: upstream gen.py now requires cipd (depot_tools) to fetch
# a pinned clang toolchain on Linux. Setting CXX makes gen.py use the system
# compiler instead and skip the cipd step entirely.
if [ -f feeds/helloworld/gn/Makefile ]; then
	sed -i 's#^\t$(PYTHON) $(HOST_BUILD_DIR)/build/gen.py \\#\tCXX=clang++ LD=clang++ AR=ar $(PYTHON) $(HOST_BUILD_DIR)/build/gen.py \\#' feeds/helloworld/gn/Makefile
fi
