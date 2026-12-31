export PATH := $(CURDIR)/.build/blood/bin:$(HOME)/.blood/bin:$(PATH)
BLOOD_ARCHIVE = blood-0.0.23-macos-arm64.tar.gz
BLOOD_SHA = f211878a859e2c230a952092a10b07979783afc18d68ab321f4ea927c3e34355
APP = Sunset.app/Contents

.PHONY: build test bootstrap install
build:
	mkdir -p .build $(APP)/MacOS
	blood build sunset --release --emit staticlib --emit-header .build/sunset.h -o .build/libsunset.a
	clang -O2 -target arm64-apple-macos15 -c Trackpad.c -o .build/Trackpad.o
	swiftc -O -target arm64-apple-macos15 -I .build -import-objc-header Bridge.h Curve.swift Lighting.swift Configurations.swift Panel.swift main.swift .build/Trackpad.o .build/libsunset.a -o $(APP)/MacOS/Sunset
	cp Info.plist $(APP)/Info.plist
	codesign --force --sign - Sunset.app

test:
	blood test

bootstrap:
	mkdir -p .build/blood/bin
	curl -fsSL --retry 3 https://github.com/anomalyco/blood/releases/download/v0.0.23/$(BLOOD_ARCHIVE) -o .build/$(BLOOD_ARCHIVE)
	echo "$(BLOOD_SHA)  .build/$(BLOOD_ARCHIVE)" | shasum -a 256 -c -
	tar -xzf .build/$(BLOOD_ARCHIVE) -C .build/blood/bin
	.build/blood/bin/blood --version

install: build
	codesign --verify --deep --strict Sunset.app
	mkdir -p "$(HOME)/Applications"
	ditto Sunset.app "$(HOME)/Applications/Sunset.app"
