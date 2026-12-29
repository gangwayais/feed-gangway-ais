# OpenCPN

OpenCPN can forward what a connected receiver hears. Open Options, then Connections, then Add Connection.

| Setting | Value |
|---|---|
| Type | Network |
| Protocol | UDP |
| Address | `127.0.0.1` |
| DataPort | `10120` |
| Output on this port | ticked |

Apply. OpenCPN forwards only while it runs. For a station that stays on day and night a small computer with AIS-catcher, kplex or AIS Dispatcher is the better choice.

Run the [relay](../relay/) beside it. It posts to us with the address the [feed page](https://gangwayais.com/ais/feed/) gives your station.
