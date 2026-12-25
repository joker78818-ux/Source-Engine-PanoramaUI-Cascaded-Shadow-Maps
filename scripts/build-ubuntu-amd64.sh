#!/bin/sh

git submodule init && git submodule update
sudo apt-get update
sudo apt-get install -f -y libopenal-dev g++-multilib gcc-multilib libpng-dev libjpeg-dev libfreetype6-dev libfontconfig1-dev libcurl4-gnutls-dev libsdl2-dev zlib1g-dev libbz2-dev libedit-dev

./waf configure -T debug --disable-warns --prefix=./output $* || { echo "=== config.log ==="; cat build/config.log; exit 1; }
./waf build -k > /tmp/waf-build.log 2>&1
st=$?
echo "=== waf build exit: $st ==="
echo "=== ERROR SUMMARY ==="
grep -aiE "error c[0-9]+|error lnk[0-9]+|error:|fatal error|undefined reference" /tmp/waf-build.log | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.]+Z //' | sort | uniq -c | sort -rn | head -200
echo "=== LOG TAIL ==="
tail -30 /tmp/waf-build.log
exit $st
