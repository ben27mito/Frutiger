#!/bin/sh
set -e
sed '/<theme>/,/<\/theme>/ s@<name>[^<]*</name>@<name>TigerAero</name>@' /etc/xdg/openbox/rc.xml > /etc/skel/.config/openbox/rc.xml
