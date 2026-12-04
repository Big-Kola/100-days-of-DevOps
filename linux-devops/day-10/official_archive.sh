#!/bin/bash

set -e

zip -r /archives/xfusioncorp_official.zip /var/www/html/official

scp -o BatchMode=yes /archives/xfusioncorp_official.zip natasha@ststor01:/archives/
