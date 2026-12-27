#!/bin/bash
# Restarts the portals once systemd knows the variables of this session. They have to run as
# services: copies started by hand take their D-Bus names, and the services fail.
sleep 1
systemctl --user restart xdg-desktop-portal-hyprland.service xdg-desktop-portal.service
