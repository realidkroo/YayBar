#!/bin/bash

# Build the project into the ./build directory
xcodebuild -project KnightTouchBar2000.xcodeproj \
	-scheme KnightTouchBar2000 \
	-configuration Release build \
	CODE_SIGNING_ALLOWED=NO \
	CONFIGURATION_BUILD_DIR=./build

if [ $? -eq 0 ]; then
    echo "--------------------------------------------------"
    echo "BUILD SUCCEEDED"
    echo "App located at: ./build/KnightTouchBar2000.app"
    echo "Run it with: open ./build/KnightTouchBar2000.app"
    echo "--------------------------------------------------"
else
    echo "BUILD FAILED"
fi
