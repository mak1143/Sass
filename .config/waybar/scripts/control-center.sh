#!/usr/bin/env bash
# Toggle the control center panel (cc.py handles already-running state).
setsid -f /home/shoyo/.config/control-center/cc.py >/dev/null 2>&1
