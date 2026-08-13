# XTEND SIP — Feature Register

Cumulative list of every feature across all phases, each tagged with the phase
that added it and its verification status. This is the single file to check
"is X actually built yet". A feature is only marked `verified` if its exit
test genuinely passed against real FreeSWITCH (or, for Phase 0, if the
toolchain checks passed). Never overstates what exists.

Legend: verified / partial / not started

## Phase 0 — Project setup

| Feature | Phase | Verification | Status |
|---------|-------|--------------|--------|
| `xtend_sip_core` pure-Dart package scaffold (`pubspec.yaml`, `analysis_options.yaml`, `lib/` layout) | 0 | `dart pub get` + `dart analyze` (0 issues) + `dart test` (1 test passing) on this machine | verified |
| Architecture layout `lib/sip/`, `lib/sdp/`, `lib/rtp/`, `lib/rtcp/`, `lib/codec/`, `lib/transport/` matching BUILD.md section 1 | 0 | Structural test `test/scaffold_test.dart` asserts every subsystem directory exists | verified |
| No Flutter / no platform / no external SIP-RTP dependency | 0 | `pubspec.yaml` declares no dependencies; `flutter` not installed and not required | verified |
| `STATUS.md` planned build order + progress | 0 | Reviewed in `PHASE_0_REPORT.md` | verified |
| `FEATURES.md` cumulative register | 0 | This file | verified |

## Phase 1 — Build core (not started)

| Feature | Phase | Verification | Status |
|---------|-------|--------------|--------|
| SIP URI parsing (sip/sips, user, host, port, params, IPv6) | 1 | none — exit test pending | not started |
| SIP header parse/serialize (Via, From, To, Contact, Call-ID, CSeq, Max-Forwards, Content-Type, Content-Length, Authorization, WWW-Authenticate, Expires, User-Agent) | 1 | none — exit test pending | not started |
| Transaction engine (RFC 3261 timers, retransmission) | 1 | none — exit test pending | not started |
| Dialog engine (Call-ID, tags, CSeq, route set, early→confirmed→terminated) | 1 | none — exit test pending | not started |
| Digest auth 401/407 (MD5, qop, nonce, cnonce, nonce-count) | 1 | none — exit test pending | not started |
| Methods REGISTER/INVITE/ACK/BYE/CANCEL/OPTIONS | 1 | none — exit test pending | not started |
| Call handling (outgoing/incoming, register + re-register, cancel, reject, answer, terminate, 100/180/183, early media) | 1 | none — exit test pending | not started |
| SDP offer/answer (single audio line, G.711, sendrecv/sendonly/recvonly/inactive) | 1 | none — exit test pending | not started |
| RTP (RFC 3550 sequence/timestamp/SSRC, jitter buffer, packet-loss tolerance) | 1 | none — exit test pending | not started |
| RTCP (SR/RR, BYE) | 1 | none — exit test pending | not started |
| G.711 codec (PCMU/PCMA) + `CodecRegistry`/`Encoder`/`Decoder` interface | 1 | none — exit test pending | not started |
| Transports UDP / TCP / TLS / WS / WSS behind `SipTransport` (TLS with real cert + hostname validation) | 1 | none — exit test pending | not started |
| CLI/`dart run` exit-test harness (e.g. `bin/register_test.dart`) | 1 | none — exit test pending | not started |

## Later phases (not started)

| Feature | Phase | Verification | Status |
|---------|-------|--------------|--------|
| Android foreground service, full-screen incoming-call UI, audio routing | 2 | none — exit test pending | not started |
| iOS PushKit/CallKit scaffold (compile-only) | 3 | none — exit test pending | not started |
| FCM push wake-up + push-relay service (ESL) | 4 | none — exit test pending | not started |
| G.722 / GSM / iLBC / Opus codecs | 5 | none — exit test pending | not started |
| SRTP (SDES or DTLS-SRTP) | 6 | none — exit test pending | not started |
| STUN / TURN / ICE | 7 | none — exit test pending | not started |
| Hold/resume, REFER transfer, multi-call, forked calls, glare | 8 | none — exit test pending | not started |
| SUBSCRIBE/NOTIFY/PUBLISH, MESSAGE, BLF, MWI | 9 | none — exit test pending | not started |
| 100rel/PRACK, UPDATE, session timers, GRUU, SIP Outbound, PAI/Privacy/Diversion | 10 | none — exit test pending | not started |
| Stats, PCAP tooling, network-change recovery, 8h stability | 11 | none — exit test pending | not started |
| Fuzz/stress/perf hardening, full docs, security review, `v1.0.0` | 12 | none — exit test pending | not started |

## Explicitly out of scope (BUILD.md section 9)

Video, conferencing, presence-only features already captured above, SRTP
before Phase 6, ICE/STUN/TURN before Phase 7, non-G.711 codecs before Phase 5,
DNS SRV, dual-stack IPv6, fuzz/stress/perf benchmarking. Not built in any
phase before their scheduled slot.
