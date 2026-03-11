APP_NAME = MenuBarToggle
BUILD_DIR = .build/release
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
INSTALL_DIR = $(HOME)/Applications

.PHONY: build install clean

build:
	swift build -c release

install: build
	@mkdir -p "$(APP_BUNDLE)/Contents/MacOS"
	@cp $(BUILD_DIR)/$(APP_NAME) "$(APP_BUNDLE)/Contents/MacOS/"
	@cp Sources/MenuBarToggle/Info.plist "$(APP_BUNDLE)/Contents/"
	@mkdir -p "$(INSTALL_DIR)"
	@rm -rf "$(INSTALL_DIR)/$(APP_NAME).app"
	@cp -R "$(APP_BUNDLE)" "$(INSTALL_DIR)/"
	@echo "Installed to $(INSTALL_DIR)/$(APP_NAME).app"

clean:
	swift package clean
	@rm -rf .build
