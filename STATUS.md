# XTEND SIP — Build Status

Authoritative specification: `BUILD.md`.

This file documents the planned build order (BUILD.md section 11 / 11a) and
current progress. Updated after every phase. Never overstates what exists —
nothing is listed as done unless its exit test genuinely passed.

## Current progress

**Phase 0 — Project Setup & Plan: DONE.** Scaffold of the `xtend_sip_core`
pure-Dart package committed and pushed. No protocol functionality exists yet.
See `PHASE_0_REPORT.md` and `FEATURES.md`.

**Phase 1 — Build Core (SIP/SDP/RTP/Transports): NOT STARTED.** Waiting for
explicit approval per BUILD.md section 13 rule 4.

## Planned build order

| Phase | Scope | Exit test (all against real FreeSWITCH) | Status |
|-------|-------|------------------------------------------|--------|
| 0 | Project setup & plan | `dart pub get` / `dart analyze` / `dart test` pass on the scaffold | DONE |
| 1 | SIP/SDP/RTP/RTCP/G.711 core, Digest auth, UDP/TCP/TLS/WS/WSS transports | Register, place a call, hang up, real two-way G.711 audio | not started |
| 2 | Android background service (foreground service, full-screen incoming call) | Backgrounded app receives and answers a call with two-way audio | not started |
| 3 | iOS scaffold (PushKit + CallKit, compile-only) | Compiles cleanly; no device run | not started |
| 4 | Push wake-up hardening (FCM + push-relay service via FreeSWITCH ESL) | App wakes for incoming calls after process death | not started |
| 5 | Additional codecs behind `CodecRegistry` (G.722, GSM, iLBC, then Opus) | Real call carries audio in each codec, not a G.711 fallback | not started |
| 6 | Media security (SRTP via SDES or DTLS-SRTP) | Wireshark shows encrypted RTP with working audio | not started |
| 7 | NAT traversal (STUN reflexive, TURN relay, full ICE) | Call connects via TURN from a symmetric-NAT network | not started |
| 8 | Advanced calling (hold/resume, REFER transfer, multi-call, forked calls, glare) | Hold then transfer to a third party; audio path correct | not started |
| 9 | Messaging & presence (SUBSCRIBE/NOTIFY/PUBLISH, MESSAGE, BLF, MWI) | BLF reflects live extension state; MESSAGE delivered end-to-end | not started |
| 10 | Full extension matrix (100rel/PRACK, UPDATE, session timers, GRUU, RFC 5626, PAI/Privacy/Diversion) | Each extension interop-verified against FreeSWITCH | not started |
| 11 | Reliability & diagnostics (statistics, PCAP, network-change recovery) | 8-hour registration + repeated calls, no leaks/crashes | not started |
| 12 | Hardening & v1.0 (fuzz, stress, perf, docs, security review, changelog) | All prior phases green; `v1.0.0` tag | not started |

## Scope guardrails

- Only G.711 (PCMU/PCMA) this round. No Opus/G.722/GSM/iLBC yet.
- No ICE/STUN/TURN, SRTP, presence, transfer, conferencing, video.
- No GRUU, SIP Outbound, session timers beyond basic refresh.
- No DNS SRV / dual-stack IPv6 (app uses direct server host:port).
- Working exclusively inside `packages/xtend_sip_core/` until Phase 1's exit
  test passes. `xtend_sip_android`, `xtend_sip_ios`, and `xtend_sip_flutter`
  are not started and no placeholder packages are created.

## Deferred / noted items

- DNS SRV lookup: not required (BUILD.md section 8).
- Forked calls, multiple early dialogs, glare handling: documented as future
  work (BUILD.md section 3), scheduled for Phase 8.
- SHA-256 Digest auth: nice-to-have bonus alongside MD5 (BUILD.md section 5),
  not required this round.
- Phase 2+ is deliberately deferred; do not start or lay groundwork.
