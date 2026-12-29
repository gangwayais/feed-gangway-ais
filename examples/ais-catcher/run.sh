#!/bin/sh
# AIS-catcher with Gangway AIS as one more output, by HTTPS with your key.
# Replace the placeholder with the address the feed page gives your station:
# https://gangwayais.com/ais/feed/
# Keep the outputs you already have and keep the quotes.

AIS-catcher -d:0 \
  -H "<your-https-address>" INTERVAL 30
