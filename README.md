# decaffeinate

Finds and kills orphaned `caffeinate` processes on macOS, the ones that would otherwise keep your Mac awake forever.

## Why

`caffeinate` stops in only three ways: it hits a timeout (`-t`), the process it waits on exits (`-w`), or the command it wraps finishes. Run it bare (`caffeinate -i &`) from a script, a terminal or an AI agent, and none of those apply. The thing that started it exits, and `caffeinate` keeps running with launchd as its parent until you reboot.

The result is a Mac that never idle-sleeps, so the battery drains overnight while nothing is running. You probably won't notice, because `caffeinate` itself uses almost no CPU and never shows up in Activity Monitor's energy list. The only sign is in `pmset -g assertions`:

```
pid 97115(caffeinate): 291:06:12 PreventUserIdleSystemSleep  "caffeinate command-line tool"
```

That one had been running for 12 days.

## What it kills

A `caffeinate` process is killed only when **all** of these are true:

- its parent is launchd (PID 1), because whatever started it has exited
- it has no `-t` timeout and no `-w` PID to wait on
- it doesn't wrap a command (`caffeinate -i make` stops when `make` stops)
- it has been running for more than 2 hours

Anything still owned by a live terminal, script or app is left alone.

## Install

```sh
git clone https://github.com/Plaetorius/decaffeinate && cd decaffeinate
./install.sh      # copies decaf to ~/.local/bin and runs it hourly via launchd
```

## Use

```sh
decaf -n                   # dry run: list what would be killed
decaf                      # kill now
DECAF_MIN_AGE=600 decaf    # use a 10-minute threshold instead of 2 hours
```

Kills are written to the system log (`log show --last 1d --predicate 'eventMessage CONTAINS "orphaned caffeinate"'`) and to `/tmp/decaf.log`.

```sh
./uninstall.sh
```

## Better: don't create orphans

```sh
caffeinate -i long-job          # awake until long-job exits
caffeinate -i -w <pid> &        # awake until <pid> exits
caffeinate -i -t 25200 &        # awake for at most 7 hours
```

MIT licensed.
