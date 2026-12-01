#!/bin/bash
for id in $(xdotool search --class gnome-terminal); do
  xprop -id $id _GTK_APPLICATION_ID | grep -q local.emacsnw && xdotool windowminimize $id
done
