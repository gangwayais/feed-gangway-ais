<p align="center">
  <a href="https://gangwayais.com"><img src="https://gangwayais.com/img/ais-logo-cyan.png" alt="Gangway AIS" width="280"></a>
</p>

# Feed Gangway AIS

Setup notes, example configurations and troubleshooting for AIS station owners who send what their receiver hears to [Gangway AIS](https://gangwayais.com).

## Start here

### [gangwayais.com/stations/feed-us/](https://gangwayais.com/stations/feed-us/)

Your setup begins on that page. It says what your station sends and what you get back, and how a station that keeps sending can earn a station plan with a [station data key](#station-data) of its own. From there the [feed page](https://gangwayais.com/ais/feed/) gives your station its own address and key, asks you to accept the station terms and opens a private station page for you. That step tells us who runs each station and how to reach you about it.

This repository is a companion to the page. It holds example files, notes for common programs and help when nothing arrives. Each example uses placeholders. Your own HTTPS address and key come from the [feed page](https://gangwayais.com/ais/feed/).

A new station sends over HTTPS with its own key. Plain UDP to a port of ours is not taken from new stations. A station that already sends by UDP to its own port goes on as it is.

**One-command install:** [github.com/gangwayais/gangway-feeder](https://github.com/gangwayais/gangway-feeder) sets up a Raspberry Pi or Linux feeder with your station key in one line. It also holds a Signal K plugin for boats.

## What feeding us changes

Feeding us adds one destination to your receiver. It changes nothing for the other networks you feed. Your receiver, your aerial and your other outputs stay as they are. We ask for no exclusivity and you can stop when you like.

## Contents

- [Before you start](#before-you-start)
- [AIS-catcher](#ais-catcher)
- [docker-shipfeeder](#docker-shipfeeder)
- [AIS Dispatcher](#ais-dispatcher)
- [Programs that only send UDP](#programs-that-only-send-udp)
- [Any program that can post](#any-program-that-can-post)
- [Your station page](#your-station-page)
- [Station data](#station-data)
- [Troubleshooting](#troubleshooting)
- [Example files](examples/)

## Before you start

1. Open the [feed page](https://gangwayais.com/ais/feed/).
2. Give your email, name your station if you like and accept the [Station Agreement](https://gangwayais.com/legal/station/).
3. Pick what you use. The page shows the steps with your own address and key already in them. Keep both to yourself.
4. Add the output to your program with the lines below.
5. Stay on the feed page. It checks for your station every 10 seconds and then opens its private page.

The examples use these placeholders.

| Placeholder | Where it comes from |
|---|---|
| `<your-https-address>` | The link the feed page shows in the AIS-catcher steps. It ends with your key |
| `<your-key>` | Your station key, shown on the feed page. It starts with `gw` |

Keep the quotes around the address. Without them some shells, the one on a Mac for example, refuse the line.

## AIS-catcher

### Command line

Add one `-H` output to the command you already run.

```sh
AIS-catcher -d:0 -H "<your-https-address>" INTERVAL 30
```

If the command already sends to other networks, keep those outputs and add ours after them.

```sh
AIS-catcher -d:0 -u <other-network-host> <other-network-port> -H "<your-https-address>" INTERVAL 30
```

Leave the protocol on its default, which carries the NMEA sentences. With `INTERVAL 30` it posts every 30 seconds, so the first messages take up to half a minute to show.

### Web interface

Open Settings, then Outputs. Press + Add output, choose HTTP, enter your address, leave the protocol on its default and save.

### Configuration file

AIS-catcher installed as a service on Debian or Raspberry Pi OS reads its settings from `/etc/AIS-catcher`. Add our entry to the `http` list in `config.json`. Keep the entries you already have.

```json
{
  "config": "aiscatcher",
  "version": 1,
  "http": [
    { "url": "<your-https-address>", "interval": 30 }
  ]
}
```

Then restart the service.

```sh
sudo systemctl restart ais-catcher
```

See [examples/ais-catcher](examples/ais-catcher/).

### dAISy and other USB receivers

AIS-catcher reads the receiver itself. A dAISy gives NMEA over USB at 38400 baud.

```sh
AIS-catcher -e 38400 /dev/ttyACM0 -H "<your-https-address>" INTERVAL 30
```

On Windows use the COM port of the receiver, such as `COM3`.

## docker-shipfeeder

Shipfeeder sends to us natively, by HTTPS with your station key. Put the key in the `.env` file beside your `docker-compose.yml`.

```
GANGWAY_FEEDER_KEY=<your-key>
```

If your `docker-compose.yml` has no Gangway line yet, add it to the environment of the shipfeeder service.

```yaml
environment:
  - GANGWAY_FEEDER_KEY=${GANGWAY_FEEDER_KEY}
```

Then pull the newest Shipfeeder and restart it. The feeds you have stay on.

```sh
docker compose pull && docker compose up -d
```

See [examples/docker-shipfeeder](examples/docker-shipfeeder/).

## Programs that only send UDP

AIS Dispatcher, rtl-ais, OpenCPN, kplex and Signal K send plain UDP, which cannot carry your key. They send to AIS-catcher on the same computer. AIS-catcher adds the key and posts to us. It is free for Linux, Windows and macOS.

Run it beside your program and leave it running.

```sh
AIS-catcher -x 127.0.0.1 10120 -H "<your-https-address>" INTERVAL 30
```

Then point your program at address `127.0.0.1`, port `10120`. To run it as a service on Linux see [examples/relay](examples/relay/).

### AIS Dispatcher

Open Configuration, then Output. Add a destination.

| Field | Value |
|---|---|
| Destination IP | `127.0.0.1` |
| Port | `10120` |
| Comment | `Gangway AIS` |

Save. The destinations you already have stay as they are.

### rtl-ais

Add this to the command you run. rtl-ais keeps sending where it sends now.

```sh
-U 127.0.0.1:10120
```

An older rtl-ais without `-U` sends to one destination only. Send it to kplex on the same computer and let kplex pass the sentences on. See [examples/kplex/kplex-rtl-ais.conf](examples/kplex/kplex-rtl-ais.conf).

### OpenCPN

Open Options, then Connections, then Add Connection.

| Setting | Value |
|---|---|
| Type | Network |
| Protocol | UDP |
| Address | `127.0.0.1` |
| DataPort | `10120` |
| Output on this port | ticked |

Apply. OpenCPN forwards what your receiver hears only while it runs.

### A Class B transponder through kplex

Many transponders give NMEA 0183 on a serial output or on their own network port. kplex can read either and pass on only what the transponder hears. The filter `+AIVDM:-all` sends the `!AIVDM` sentences of other vessels and holds back your own vessel's `!AIVDO` sentences and other instrument data.

See [examples/kplex/kplex-transponder.conf](examples/kplex/kplex-transponder.conf). Check your transponder's manual for its baud rate or its network port.

### Signal K

Our own plugin sends with your key and needs no AIS-catcher. It is in [github.com/gangwayais/gangway-feeder](https://github.com/gangwayais/gangway-feeder). With the AIS forwarding plugin instead, add a UDP endpoint with address `127.0.0.1` and port `10120`.

## Any program that can post

Send the NMEA sentences, one per line, by HTTPS POST with your key in the header. Each batch gets a reply.

```sh
curl -H "Authorization: Bearer <your-key>" --data-binary @sentences.txt https://feed.gangwayais.com/api/ingest
```

## Your station page

Your station page is private to you. It opens only from its own long address, which the feed page gives you. It shows your station's history, its uptime, where it heard vessels and the vessels only your station heard.

- **Find it the first time.** Stay on the [feed page](https://gangwayais.com/ais/feed/) in the browser where you started. Once your station sends, it links to the station page.
- **Lost the link?** Ask for it on [gangwayais.com/ais/station/](https://gangwayais.com/ais/station/). We send it to the email your station gave us.
- **Give it a name.** Give it one on the feed page or later on your station page. The name is what your page shows.
- **Link it to your account.** About a week after your station starts, its page shows how it stands against the [entry rules](https://gangwayais.com/stations/feed-us/). You can join from that page. You accept the Station Agreement and your station links to your account. Nothing changes on your receiver.

## Station data

While your station holds a station plan and keeps sending, you can make a station data key on your private station page. The key reads the vessels your own station hears and the vessels in the area around it, live, so you can use them in your own map, app or project for non-commercial use.

A station plan brings your station page and this key. It brings no dashboard and no business tools. Those are part of the [Watch plans](https://gangwayais.com/#pricing-watch), which anyone may take.

| | Station Essential | Station Professional |
|---|---|---|
| Requests | 2 a minute | 10 a minute |
| Requests a month | 30,000 | 30,000 |
| Area | 570 nm around your station | the whole world |
| Vessels per answer | 1,000 | 5,000 |
| Track history | 3 days | 7 days |

Station Professional is by invitation. Your station page shows the limits of your own plan.

- **Make the key.** Open your private station page and press **Make my key**. We send a code to your station's email, the address your station joined with. Enter it on the page and your key is shown once. Keep it to yourself, never in a public page or repository. A new key replaces the old one, which stops working at once.
- **Use it.** Send it in the `Authorization` header.

  ```sh
  curl -H "Authorization: Bearer <your-station-key>" https://gangwayais.com/v1/station/vessels
  ```

  The addresses, fields and examples are in the [documentation](https://gangwayais.com/docs/credits/#station-data).
- **It follows your station.** The key pauses by itself when your station stops sending and works again as soon as it sends. It also pauses with your plan after a second month in a row below 85 % of the hours online and comes back when the plan does.
- **Conditions of use.** Non-commercial use only, with the credit "AIS data from Gangway AIS (gangwayais.com)" wherever you show the data. They are shown on your station page and in section 5 of the [Station Agreement](https://gangwayais.com/legal/station/). For a commercial project write to [desk@gangwayais.com](mailto:desk@gangwayais.com).

## Troubleshooting

**The feed page says nothing has arrived.**
AIS-catcher posts once a minute, or every 30 seconds with `INTERVAL 30`. Give it a minute. Then look at the output of AIS-catcher: `return code 200` means the batch arrived.

**"no matches found" or a line that stops at the question mark.**
The address stands without quotes. Put it in double quotes, as in the examples.

**Return code 401.**
The key is not right. Copy the address again with the copy button on the feed page.

**My program sends by UDP and nothing arrives.**
A new station cannot send UDP to us directly. Send to AIS-catcher on the same computer, as under [Programs that only send UDP](#programs-that-only-send-udp).

**Check that you send NMEA.**
Each line must start with `!AIVDM` (or `!AIVDO` for your own vessel, which we do not use).

**The station page says the station is muted.**
A station that keeps sending impossible positions is muted for an hour at a time. Check that you send live reception from your own receiver and not a recording, a test file or a replay.

**Vessels only my station hears are not on the chart yet.**
A new station is checked first. What it hears shows on its own page at once, while its vessels stay off the public chart until the check is done: usually within a day, up to a few days where no other station hears the same vessels. Then vessels that another source also hears appear at once. Vessels only your station hears are recorded and counted and appear once its first 24 hours on the chart are up.

**My internet address changes.**
Nothing to do. Your station is known by its key and keeps its name and history.

**My station data key answers "paused".**
The key works while your station sends and holds its plan. Check that your station page shows it on air and the plan running. If it does and the key still answers paused, write to [desk@gangwayais.com](mailto:desk@gangwayais.com).

**Still stuck?**
Open an issue with the [feeding help template](https://github.com/gangwayais/feed-gangway-ais/issues/new/choose) or write to [desk@gangwayais.com](mailto:desk@gangwayais.com). Never post your key, your HTTPS address or your station page address in a public issue.

## Licence

The text of this repository is published under the [Creative Commons Attribution 4.0 International licence](LICENSE). You may copy and adapt it, in a forum post or in your own setup guide for example, as long as you credit Gangway AIS and link here. The example configuration files in [examples/](examples/) are under the [MIT licence](examples/LICENSE) so you can paste them into your own setup freely.

Copyright Gangway AIS. The Gangway AIS name and logo are not covered by these licences.

<sub>AIS data can be missing, delayed or wrong. Not for navigation.</sub>
