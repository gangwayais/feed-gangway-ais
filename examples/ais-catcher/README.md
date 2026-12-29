# AIS-catcher

| File | Use |
|---|---|
| `run.sh` | The command line with one more output |
| `config.json` | The `http` list for `/etc/AIS-catcher/config.json` |

Merge the `http` entry into your own `config.json`. Do not replace the file, or you lose your other settings and outputs. Then restart the service.

```sh
sudo systemctl restart ais-catcher
```
