#!/bin/bash

set -euo pipefail

dnf5 install -y \
	--enablerepo=terra \
	noctalia-greeter \
	umbriel-nightly \
	noctalia

systemctl enable --force greetd.service
systemctl set-default graphical.target
