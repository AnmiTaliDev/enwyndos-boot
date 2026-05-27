# SPDX-FileCopyrightText: AnmiTaliDev <anmitalidev@nuros.org>
# SPDX-License-Identifier: GPL-3.0-or-later

ASM = nasm
ASM_FLAGS = -f bin

SRC_DIR = src
BUILD_DIR = build

TARGET = $(BUILD_DIR)/boot.bin
SOURCE = $(SRC_DIR)/boot.asm

.PHONY: all clean build_dir

all: build_dir $(TARGET)

$(TARGET): $(SOURCE)
	$(ASM) $(ASM_FLAGS) $< -o $@

build_dir:
	mkdir -p $(BUILD_DIR)

clean:
	rm -rf $(BUILD_DIR)
