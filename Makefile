APP_NAME = MenuBarToggle
BUILD_DIR = .build/release
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
APP_DEST = $(HOME)/Applications
SWIFT_FLAGS =

.PHONY: build bundle install clean

build:
	swift build -c release $(SWIFT_FLAGS)

# Depends on build rather than being listed alongside it in install's prerequisites:
# Homebrew invokes make with -j, which would otherwise run the two in parallel.
bundle: build
	@mkdir -p "$(APP_BUNDLE)/Contents/MacOS"
	@cp $(BUILD_DIR)/$(APP_NAME) "$(APP_BUNDLE)/Contents/MacOS/"
	@cp Sources/$(APP_NAME)/Info.plist "$(APP_BUNDLE)/Contents/"

install: bundle
	@mkdir -p "$(APP_DEST)"
	@rm -rf "$(APP_DEST)/$(APP_NAME).app"
	@cp -R "$(APP_BUNDLE)" "$(APP_DEST)/"
	@echo "Installed to $(APP_DEST)/$(APP_NAME).app"

clean:
	swift package clean
	@rm -rf .build
