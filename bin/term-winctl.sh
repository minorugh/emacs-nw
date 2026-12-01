#!/bin/bash
# term-winctl.sh
# Updated : 2026-12-01
# gnome-terminal のウィンドウを app-id 指定で操作する。
# 使い方: term-winctl.sh raise|minimize|close <app-id>
#   raise    : app-id のウィンドウを前面に出す（最小化も解除する）
#   minimize : app-id のウィンドウを最小化する
#   close    : 前面のウィンドウが app-id なら最小化、それ以外は通常の close を送る
# 使われている場所: emacs-nw の 70-neomutt.el、End キーのショートカット（emacs-nw の make setup）

action=$1
app_id=$2

if [ "$action" = close ]; then
  if xprop -id $(xdotool getactivewindow) _GTK_APPLICATION_ID | grep -q $app_id; then
    xdotool getactivewindow windowminimize
  else
    wmctrl -c :ACTIVE:
  fi
  exit
fi

for id in $(xdotool search --class gnome-terminal); do
  xprop -id $id _GTK_APPLICATION_ID | grep -q $app_id || continue
  case $action in
    raise)    wmctrl -i -a $id ;;
    minimize) xdotool windowminimize $id ;;
  esac
done
