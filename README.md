# tropos

SS7/SIGTRAN signalling gateway implemented in Erlang/OTP.

`tropos` terminates M3UA over SCTP (RFC 4666), performs MTP3-level routing
between Application Server Processes (ASPs), translates SCCP Global Titles,
and demultiplexes TCAP transactions for upstream service logic
(MAP / CAP / INAP). It is intended for in-network deployment as a
Signal Transfer Point (STP) or Signalling Gateway (SG) front-end to
legacy TDM SS7 links via an M3UA peer.

## Layers

```
+----------------------------------------------------------+
|                  application (MAP / CAP / INAP)          |
+----------------------------------------------------------+
|                       TCAP  (tropos_tcap)                |
+----------------------------------------------------------+
|                       SCCP  (tropos_sccp / GTT)          |
+----------------------------------------------------------+
|                       MTP3  (tropos_mtp3)                |
+----------------------------------------------------------+
|                       M3UA  (tropos_m3ua)                |
+----------------------------------------------------------+
|                       SCTP  (tropos_sctp / gen_sctp)     |
+----------------------------------------------------------+
```

## Features

- M3UA ASP state machine (RFC 4666 §4)
- ITU-T (14-bit) and ANSI (24-bit) point code formats
- SCCP class 0/1 connectionless, Global Title Translation (E.164/E.214/E.212)
- TCAP short / long dialogue handling with abort and timer supervision
- Application Server (AS) load-share / broadcast / override traffic modes
- Per-link congestion procedures and link-set route management
- Audit trail for regulatory traceability (ETSI TS 133 108)
- Hot code load via OTP release upgrades

## Build

```
rebar3 compile
rebar3 release
_build/default/rel/tropos/bin/tropos foreground
```

## Configuration

See `config/sys.config` for the local point code, ASP identifiers,
SCTP listen endpoints, and the static GTT table. Routing keys may be
provisioned at runtime through `tropos_router:install/1`.

## License

Proprietary. Internal use only.
