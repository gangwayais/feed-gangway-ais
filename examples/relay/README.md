# Relay

AIS-catcher as a small relay for programs that only send plain UDP: AIS Dispatcher, rtl-ais, OpenCPN, kplex and Signal K. They send to `127.0.0.1` port `10120`. The relay adds your key and posts to us.

`gangway-relay.service` runs it as a service on Linux. Check where AIS-catcher is on your computer with `command -v AIS-catcher` and change the path in the file if it differs.
