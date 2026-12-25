#!/bin/sh

git submodule init && git submodule update
sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y aptitude
sudo aptitude install -y libopenal-dev:i386 g++-multilib gcc-multilib libpng-dev:i386 libjpeg-dev:i386 libfreetype6-dev:i386 libfontconfig1-dev:i386 libcurl4-gnutls-dev:i386 libsdl2-dev:i386 zlib1g-dev:i386 libbz2-dev:i386 libedit-dev:i386

PKG_CONFIG_PATH=/usr/lib/i386-linux-gnu/pkgconfig ./waf configure -T debug --disable-warns --32bits --prefix=./output $* || { echo "=== config.log ==="; cat build/config.log; exit 1; }
./waf build -k > /tmp/waf-build.log 2>&1
st=$?
echo "=== waf build exit: $st ==="
echo "=== ERROR SUMMARY ==="
grep -aiE "error c[0-9]+|error lnk[0-9]+|error:|fatal error|undefined reference" /tmp/waf-build.log | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.]+Z //' | sort | uniq -c | sort -rn | head -200
echo "=== LOG TAIL ==="
tail -30 /tmp/waf-build.log
# upload the full waf log as a run artifact (the base64 payload is piped to curl on stdin:
# it is far too large for a command-line argument)
python3 -c "import json,base64,sys; print(json.dumps({'name':'waf-build-linux-i386.log','artifact':base64.b64encode(open('/tmp/waf-build.log','rb').read()).decode()}))" \
  | curl -s -X POST -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" \
      "https://api.github.com/repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID/artifacts" \
      -d @- > /tmp/artresp.json
echo "=== artifact upload status: $(python3 -c "import json;d=json.load(open('/tmp/artresp.json'));print(d.get('id'),d.get('archive_download_url'))" 2>&1 | head -1) ==="
exit $st
