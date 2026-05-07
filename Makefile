.PHONY: build clean run

build:
	xcodebuild -project KnightTouchBar2000.xcodeproj \
		-scheme KnightTouchBar2000 \
		-configuration Release build \
		CODE_SIGNING_ALLOWED=NO \
		CONFIGURATION_BUILD_DIR=./build

clean:
	rm -rf ./build
	xcodebuild clean -project KnightTouchBar2000.xcodeproj -scheme KnightTouchBar2000 -configuration Release

run: build
	open ./build/KnightTouchBar2000.app
