CXX ?= g++
CXXFLAGS ?= -std=c++17 -O2 -Wall -Wextra -Isrc

BUILD_DIR := build
OUT_DIR := out
TARGET := $(BUILD_DIR)/gemini-pkg

SRCS := src/main.cpp
HDRS := src/browser.h src/config.h

.PHONY: all stage clean

all: $(TARGET) stage

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(TARGET): $(SRCS) $(HDRS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $(SRCS) -o $(TARGET)

stage: $(TARGET)
	mkdir -p $(OUT_DIR)/assets $(OUT_DIR)/pkg-build
	cp $(TARGET) $(OUT_DIR)/eboot.bin
	cp assets/app.css $(OUT_DIR)/assets/app.css
	cp -r pkg-build/* $(OUT_DIR)/pkg-build/ 2>/dev/null || true

clean:
	rm -rf $(BUILD_DIR) $(OUT_DIR)
