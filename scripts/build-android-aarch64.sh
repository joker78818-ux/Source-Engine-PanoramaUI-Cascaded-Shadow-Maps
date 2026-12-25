#!/bin/sh

# 64-bit ARM needs a newer NDK than r10e (which has no arm64 toolchain or sysroot); r19c is the
# oldest NDK revision supported by scripts/waifulib/xcompile.py for aarch64 targets.
git submodule init && git submodule update
wget -q https://dl.google.com/android/repository/android-ndk-r19c-linux-x86_64.zip
unzip -q android-ndk-r19c-linux-x86_64.zip
export ANDROID_NDK_HOME=$PWD/android-ndk-r19c/
export NDK_HOME=$PWD/android-ndk-r19c/
./waf configure -T debug --android=aarch64,4.9,21 --togles --disable-warns --prefix=./output || { echo "=== config.log ==="; cat build/config.log; exit 1; }
./waf build -k > /tmp/waf-build.log 2>&1
st=$?
echo "=== waf build exit: $st ==="
echo "=== FIRST ERROR CONTEXT ==="
grep -a -m1 -B 45 -A 5 "error:" /tmp/waf-build.log
echo "=== FIRST LOG LINES ==="
head -25 /tmp/waf-build.log
echo "=== ERROR SUMMARY ==="
grep -aiE "error c[0-9]+|error lnk[0-9]+|error:|fatal error|undefined reference" /tmp/waf-build.log | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.]+Z //' | sort | uniq -c | sort -rn | head -200
echo "=== LOG TAIL ==="
tail -30 /tmp/waf-build.log
# upload the full waf log as a run artifact (the base64 payload is piped to curl on stdin:
# it is far too large for a command-line argument)
python3 -c "import json,base64,sys; print(json.dumps({'name':'waf-build-android-aarch64.log','artifact':base64.b64encode(open('/tmp/waf-build.log','rb').read()).decode()}))" \
  | curl -s -X POST -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" \
      "https://api.github.com/repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID/artifacts" \
      -d @- > /tmp/artresp.json
echo "=== artifact upload status: $(python3 -c "import json;d=json.load(open('/tmp/artresp.json'));print(d.get('id'),d.get('archive_download_url'))" 2>&1 | head -1) ==="
exit $st
