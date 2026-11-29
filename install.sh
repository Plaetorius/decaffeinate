#!/bin/zsh
set -e
bin=${DECAF_BIN:-$HOME/.local/bin}
plist=$HOME/Library/LaunchAgents/com.decaffeinate.decaf.plist
here=${0:A:h}
mkdir -p $bin ${plist:h}
install -m 755 $here/decaf $bin/decaf
sed "s|__DECAF_PATH__|$bin/decaf|" $here/com.decaffeinate.decaf.plist > $plist
launchctl bootout gui/$UID $plist 2>/dev/null || true
launchctl bootstrap gui/$UID $plist
echo "installed: $bin/decaf (runs hourly via launchd)"
echo "dry run now:"; $bin/decaf -n
