#!/bin/bash
# emacs-nw-toggle.sh
# Updated : 2026-12-01
# F12 のトグル。TTY 版の端末があれば最小化と前面化を切り替え、なければ GUI 版の emacs-toggle に任せる。
# TTY 版の端末は xdotool search --class emacs に引っかからないので、名札（_GTK_APPLICATION_ID）で見分ける。
# 使われている場所: F12 のショートカット（emacs-nw の make setup）

app_id=local.emacsnw.Terminal

if xprop -id $(xdotool getactivewindow) _GTK_APPLICATION_ID | grep -q $app_id; then
  exec term-winctl.sh minimize $app_id
fi

for id in $(xdotool search --class gnome-terminal); do
  if xprop -id $id _GTK_APPLICATION_ID | grep -q $app_id; then
    exec term-winctl.sh raise $app_id
  fi
done

exec emacs-toggle
