#!/bin/sh

# 64-bit ARM needs a newer NDK than r10e (which has no arm64 toolchain or sysroot); r19c is the
# oldest NDK revision supported by scripts/waifulib/xcompile.py for aarch64 targets.
git submodule init && git submodule update
wget https://dl.google.com/android/repository/android-ndk-r19c-linux-x86_64.zip -o /dev/null
unzip android-ndk-r19c-linux-x86_64.zip
export ANDROID_NDK_HOME=$PWD/android-ndk-r19c/
export NDK_HOME=$PWD/android-ndk-r19c/
./waf configure -T debug --android=aarch64,4.9,21 --togles --disable-warns --prefix=./output || { echo "=== config.log ==="; cat build/config.log; exit 1; }
./waf build -k &&
./waf install
