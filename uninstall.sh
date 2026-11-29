#!/bin/zsh
plist=$HOME/Library/LaunchAgents/com.decaffeinate.decaf.plist
launchctl bootout gui/$UID $plist 2>/dev/null
rm -f $plist ${DECAF_BIN:-$HOME/.local/bin}/decaf
echo "uninstalled"
