# XTEND SIP --- Pure-Dart SIP/VoIP Core (MVP Scope)

## 0. Project Mission

Build a genuinely full-fledged pure-Dart SIP/VoIP core — multiple
codecs, SRTP, ICE/TURN, advanced calling, presence, the full extension
matrix, production hardening — reached in stages, not one pass. Phases
0-4 get a real call working end-to-end against FreeSWITCH first;
Phases 5-12 (section 11a) build it out to full commercial-grade scope.
Do not attempt to jump ahead — a call that doesn't reliably connect
makes every later feature meaningless.

### Core principles

1.  SIP/RTP/media protocol logic MUST remain pure Dart.
2.  Android/iOS code may exist only where the operating system is
    genuinely required.
3.  Do NOT use `flutter_webrtc`, `libwebrtc`, WebRTC, or a native SIP SDK.
4.  Do NOT implement features as stubs that silently pretend to work.
5.  Do NOT build anything in section 9 ("Explicitly Out of Scope")
    even if it seems easy or tempting mid-phase.
6.  Every phase has an executable exit test against real FreeSWITCH.
7.  Build everything from scratch in this repo. Do not vendor, copy,
    or depend on any existing SIP/RTP library or codebase (including
    flutter_sip_ua, sip_ua, or any other pub.dev SIP package) — the
    protocol/media core is original work.
8.  Every subsystem must be independently testable.
9.  Public APIs must be stable, documented, null-safe, and asynchronous
    where appropriate.

------------------------------------------------------------------------

# 1. Architecture

``` text
                         Flutter Application
                                |
                                v
                     xtend_sip_flutter
                                |
                +---------------+---------------+
                |                               |
                v                               v
        xtend_sip_android                xtend_sip_ios
        platform adapter                platform adapter
        (build + test now)              (scaffold only, untested)
                |                               |
                +---------------+---------------+
                                |
                                v
                         xtend_sip_core
                                |
        +-----------+------------+
        |           |            |
       SIP         SDP          MEDIA
        |           |            |
        |           |       +----+----+
        |           |       |         |
        |           |      RTP       RTCP
        |           |       |
        |           |     G.711 CODEC
        |           |       |
        |           |    AUDIO PIPELINE
        |           |
        +-----------+---------------------------+
                                |
                                v
                            FreeSWITCH
```

### Package boundaries

``` text
packages/
  xtend_sip_core/       (pure Dart: SIP, SDP, RTP, RTCP, G.711)
  xtend_sip_android/    (foreground service, audio routing, notifications)
  xtend_sip_ios/         (PushKit/CallKit scaffold, not tested this phase)
  xtend_sip_flutter/    (UI + wiring)
```

The core MUST NOT depend on platform packages. Platform packages MAY
depend on the core.

Codec registry should be an interface (`CodecRegistry`, `Encoder`,
`Decoder`) so a second codec (Opus, G.722, etc.) can be added later as
a new file without touching SIP/RTP internals — but only implement
G.711 now. Do not build Opus, G.722, GSM, or iLBC in this phase.

------------------------------------------------------------------------

# 2. Platform Requirements

### Android (build AND test this phase)

-   microphone / speaker / earpiece / speakerphone
-   wired headset, Bluetooth audio, audio focus, audio routing
-   foreground service (keeps SIP registration alive when backgrounded)
-   notifications, full-screen incoming-call UI
-   lifecycle integration, network callbacks
-   battery optimization exemption prompt

### iOS (scaffold only, not tested this phase — no Apple Developer
account or Mac available yet)

-   PushKit registration + CallKit reporting (native Swift delegate)
-   AVAudioSession routing
-   Info.plist background modes (voip, audio)
-   Must compile. Do not attempt to sign, run, or debug on-device.

The protocol/media core must not contain any Android or iOS logic.

------------------------------------------------------------------------

# 3. SIP Core (build what's needed to actually call)

Methods required: REGISTER, INVITE, ACK, BYE, CANCEL, OPTIONS.

(NOT required this phase: INFO, UPDATE, PRACK, REFER, NOTIFY,
SUBSCRIBE, PUBLISH, MESSAGE — see section 9.)

Required call handling: outgoing calls, incoming calls, registration
and re-registration, cancellation, rejection, answering, termination,
provisional responses (100/180/183), basic early media.

NOT required this phase: forked calls, multiple early dialogs, glare
handling — real edge cases, but not what blocks "the phone rings and
I can answer it." Document as future work if they come up naturally.

------------------------------------------------------------------------

# 4. Transaction & Dialog Engine

Implement correct INVITE/non-INVITE client and server transaction
state machines with standard retransmission/timeout timers (per RFC
3261) — this genuinely matters for reliability against real networks,
don't skip it or hack it with arbitrary retries.

Dialog tracking: Call-ID, local/remote tag, local/remote CSeq, route
set, remote target, Contact, dialog state. Support early → confirmed →
terminated transitions. Each call has isolated dialog state.

------------------------------------------------------------------------

# 5. Authentication

Support 401/407 Digest authentication, MD5 (what FreeSWITCH uses by
default), qop, nonce, cnonce, nonce-count. SHA-256 support is a nice
bonus if trivial to add alongside MD5, but MD5 is what has to actually
work. Credentials must never appear in normal logs.

------------------------------------------------------------------------

# 6. SIP Headers (essential set only)

Via, From, To, Contact, Call-ID, CSeq, Max-Forwards, Content-Type,
Content-Length, Authorization, WWW-Authenticate, Expires, User-Agent.
Parse and preserve unknown headers without crashing, but no need to
special-case ones outside this list.

------------------------------------------------------------------------

# 7. SIP URI

Support `sip:user@host` and `sips:user@host`. Parse user, host, port,
URI parameters (incl. `transport=`), IPv4 and bracketed IPv6.

------------------------------------------------------------------------

# 8. Transports

Implement from scratch: UDP, TCP, TLS, WS, WSS, behind a common
`SipTransport` interface so the SIP core doesn't care which one is
active. Each must actually round-trip a REGISTER against FreeSWITCH.
TLS must do real certificate + hostname validation (no
`badCertificateCallback => true` shortcuts).

DNS SRV lookup is NOT required — the app takes a direct server
host:port from the user, that's sufficient for this phase.

------------------------------------------------------------------------

# 9. Explicitly Out of Scope This Phase

Do not build these even if they seem straightforward mid-task. Note
them in `STATUS.md` as deferred, don't silently skip without saying so:

-   Any codec other than G.711 (PCMU/PCMA) — no Opus, G.722, GSM, iLBC
-   ICE, STUN, TURN, advanced NAT traversal
-   SRTP / media encryption (SIP signalling TLS is in scope, media
    encryption is not, this phase)
-   Presence, BLF, MWI, SUBSCRIBE/NOTIFY/PUBLISH, MESSAGE
-   Call transfer (REFER), conferencing, hold/resume
-   Video (audio only)
-   GRUU, RFC 5626 SIP Outbound, session timers beyond basic refresh
-   Fuzz testing, stress testing, formal performance benchmarking
-   DNS SRV / dual-stack IPv6

If any of these turn out to be trivially required to make a basic call
work against this specific FreeSWITCH server (e.g. it insists on a
session timer), implement the minimum needed and note it — don't block
on principle, but don't proactively build the general case either.

------------------------------------------------------------------------

# 10. SDP / RTP / RTCP

SDP: parse/generate single audio media section, G.711 PCMU/PCMA,
sendrecv/sendonly/recvonly/inactive directions, offer/answer codec
negotiation. Never advertise a codec that can't actually encode/decode
— since only G.711 is implemented, only advertise G.711.

RTP: sequence number, timestamp, SSRC, payload type, packet
validation, basic jitter buffer, packet-loss tolerance — build from
scratch per RFC 3550.

RTCP: Sender/Receiver Reports, BYE — enough for basic call-quality
visibility, not a full stats dashboard.

------------------------------------------------------------------------

# 11. Phased Build Order

## Phase 0 --- Project Setup & Plan

1. Read this entire BUILD.md.
2. Scaffold the `xtend_sip_core` Dart package (pubspec.yaml, folder
   layout matching section 1's architecture: sip/, sdp/, rtp/, rtcp/,
   codec/, transport/).
3. Create `STATUS.md` documenting the planned build order and current
   progress (starts empty, updated after each phase).
4. Do NOT start Phase 1 yet. Commit and push the scaffold, then stop
   for approval.

## Phase 1 --- Build Core (SIP/SDP/RTP/Transports) From Scratch

Implement SIP URI/header parsing, the transaction/dialog engine,
Digest auth, SDP offer/answer, RTP/RTCP, G.711 codec, and the
UDP/TCP/TLS/WS/WSS transports — all as described in sections 3-10 —
entirely new code, no external SIP/RTP dependency.
Exit test: successfully register, place a call, and hang up, with
real two-way G.711 audio, against the actual FreeSWITCH server.

## Phase 2 --- Android Background Service

Foreground service keeps registration alive when backgrounded.
Full-screen incoming-call notification wakes the device and can
answer/decline even from a locked screen.
Exit test: register, background the app (home button, not
force-stop), receive a call from another SIP phone, answer it, verify
two-way audio.

## Phase 3 --- iOS Scaffold (compile-only)

PushKit + CallKit native delegate, Info.plist background modes. Must
compile cleanly. No testing, no signing, no device run this phase.

## Phase 4 --- Push Wake-Up Hardening (after Phase 2 is confirmed working)

FCM integration for Android so incoming calls wake the app even if
Android has killed the process entirely. This depends on a separate
push-relay service (built separately, see PUSH_RELAY spec) that
watches FreeSWITCH for incoming calls via ESL. Do not start this phase
until Phase 2 passes its exit test on a real device.

------------------------------------------------------------------------

# 11a. Path to a Full-Fledged Library (Phase 5 onward)

Everything below is real, intended work — not abandoned scope. It's
sequenced after Phases 0-4 because none of it matters if calls don't
work yet. Each phase still follows section 13's rule: one at a time,
exit test required, stop for approval before the next. Do not start
any of these until explicitly told to.

## Phase 5 --- Additional Codecs

G.722, then GSM 06.10 and iLBC, added one at a time behind the
`CodecRegistry` interface from section 1 — each is a new file, SIP/RTP
internals must not change to add a codec. Opus last: isolate it fully;
if pure-Dart Opus proves impractical without violating the no-WebRTC
rule, document the limitation and move on, don't let it block anything
after it.
Exit test per codec: real call against FreeSWITCH negotiates and
carries audio in that codec specifically (not just falls back to G.711).

## Phase 6 --- Media Security (SRTP)

SRTP for media encryption, keyed via SDES or DTLS-SRTP (pick one,
document why). Signalling TLS already exists from Phase 1 — this adds
encryption to the audio itself.
Exit test: Wireshark capture of a call shows encrypted RTP, and the
call still has working audio.

## Phase 7 --- NAT Traversal (ICE/STUN/TURN)

STUN for reflexive candidate discovery, TURN relay as fallback, full
ICE candidate gathering/connectivity checks/nomination. Needed once
this has to work from arbitrary networks, not just ones that can reach
FreeSWITCH directly.
Exit test: call connects and carries audio from a network requiring
TURN relay (e.g. symmetric NAT simulation).

## Phase 8 --- Advanced Calling

Hold/resume (re-INVITE with sendonly/inactive), call transfer (REFER,
attended and blind), multiple concurrent calls, forked calls and
early-dialog handling, glare/collision handling.
Exit test: place a call, hold it, transfer it to a third party,
confirm the transfer completes and audio path is correct on the new leg.

## Phase 9 --- Messaging & Presence

SUBSCRIBE/NOTIFY/PUBLISH, MESSAGE, BLF (busy lamp field), MWI (message
waiting indicator).
Exit test: BLF correctly reflects another extension's real-time state
change; MESSAGE delivers a SIP instant message end-to-end.

## Phase 10 --- Full Extension Matrix

100rel/PRACK, UPDATE, full session timers (Session-Expires/Min-SE with
refresher negotiation), GRUU, RFC 5626 SIP Outbound (flow tokens,
Path, Service-Route, registration recovery), P-Asserted-Identity/
Privacy/Diversion.
Exit test: interop-verified against FreeSWITCH for each extension
individually — don't claim support without a real negotiated exchange.

## Phase 11 --- Reliability & Diagnostics

Structured diagnostics, media/call statistics (loss, jitter, RTT),
PCAP tooling for protocol debugging, network-change recovery
(Wi-Fi↔cellular handoff, reconnect with backoff), long-running
stability (multi-hour registration, repeated calls, background/
foreground cycles).
Exit test: 8-hour registration and repeated call cycles with no leaks,
crashes, or state corruption.

## Phase 12 --- Hardening & v1.0

Fuzz testing, stress testing, performance benchmarking, full API
documentation, dependency/security/license review, semantic
versioning, changelog. Only after this phase passes does the library
earn a `v1.0.0` tag and the label "full-fledged."

------------------------------------------------------------------------

# 12. Git Workflow

Small logical commits, one per numbered item, not one giant commit.

``` text
git status
git add -A
git commit -m "phase 1: verify UDP/TCP/TLS against FreeSWITCH"
git push origin master
```

Never commit generated secrets (google-services.json, .p12 certs,
API keys).

------------------------------------------------------------------------

# 13. OpenCode Operating Rules

1.  Read this entire BUILD.md before writing any code.
2.  Do Phase 0 (gap analysis) first, always. Do not skip to Phase 1.
3.  Implement one phase at a time. Do not proceed to the next phase
    until the current phase's exit test passes against real
    FreeSWITCH.
4.  After each phase: update STATUS.md, run analyzer, run the exit
    test, commit, push, then STOP and wait for explicit approval
    before starting the next phase.
5.  If something in section 9 (Explicitly Out of Scope) seems tempting
    to add, don't — note it in STATUS.md as a future item instead.
6.  If something cannot be implemented correctly, document it in
    STATUS.md rather than faking it with a stub.
7.  At the end of every phase, before committing, create a report file
    named `PHASE_<N>_REPORT.md` (e.g. `PHASE_0_REPORT.md`,
    `PHASE_1_REPORT.md`) covering:
    -   What was actually built this phase (files/modules, not just a
        restatement of the spec)
    -   The full list of features that now genuinely work, with a one-
        line note on how each was verified (which exit test, against
        real FreeSWITCH — no feature listed without a verification
        note)
    -   What was explicitly NOT built this phase and why (link back to
        section 9/11a if it's deferred scope, or explain if something
        turned out harder than expected)
    -   Known bugs, limitations, or edge cases discovered
    -   Also update the running `FEATURES.md` at the repo root — one
        cumulative file listing every feature across all phases so
        far, each tagged with the phase that added it and its
        verification status (verified / partial / not started). This
        is the single file to check "is X actually built yet" without
        digging through every phase report.
    Do not mark a feature as done in `FEATURES.md` unless its exit
    test genuinely passed against real FreeSWITCH — this file must
    never overstate what exists.

------------------------------------------------------------------------

# 14. Definition of Done (per phase)

-   Implementation exists and is not a stub.
-   Analyzer passes.
-   Exit test passes against the real FreeSWITCH server, not a mock.
-   Error handling and basic lifecycle handling exist.
-   No secrets committed.
-   `PHASE_<N>_REPORT.md` written and `FEATURES.md` updated (section
    13, rule 7) — a phase isn't done until its report exists.

"Compiles" is not sufficient. "Registered against FreeSWITCH and
completed a real call with audio" is the actual bar for Phase 1.

------------------------------------------------------------------------

# 15. Roadmap Note

Sections 5-12 above (in 11a) cover the path from this MVP to a
genuinely full-fledged library: more codecs, SRTP, ICE/TURN, advanced
calling, presence/messaging, the full extension matrix, reliability,
and hardening to v1.0. None of it is abandoned — it's just not this
round. Don't start it without explicit approval.

------------------------------------------------------------------------

# 16. Current Focus: xtend_sip_core ONLY

For now, work exclusively inside `packages/xtend_sip_core/`. Do not
create, scaffold, or touch `xtend_sip_android/`, `xtend_sip_ios/`, or
`xtend_sip_flutter/` yet — those are later work, not part of this
round.

`xtend_sip_core` is plain Dart with no Flutter dependency. It must be
buildable and testable with plain `dart pub get` / `dart test` / `dart
run` directly on this machine — no Flutter SDK, no Android/iOS
toolchain, no emulator required to verify Phase 1's exit test. Write a
small CLI/test harness inside the core package if useful (e.g. a
`bin/register_test.dart` that registers against FreeSWITCH and prints
the result) so the exit test can be run and shown without any platform
app existing yet.

Phase 2 onward (Android service, iOS scaffold, push relay) is
deliberately deferred — don't start it, don't lay groundwork for it,
don't create empty placeholder packages for it. Stop after Phase 1's
exit test passes.

# 17. First Instruction to OpenCode

``` text
Read BUILD.md completely. It is the authoritative spec for this phase
of the project — note that section 9 and section 15 explicitly list
what NOT to build right now, and section 16 restricts scope to
xtend_sip_core only. Section 0 principle 7 requires this to be built
from scratch — do not add flutter_sip_ua, sip_ua, or any other
existing SIP/RTP package as a dependency, and do not copy code from
any existing SIP library. This is intentional, not an oversight.

Scaffold the xtend_sip_core package structure per section 1. Create
STATUS.md with the planned build order.

Do not begin Phase 1. Implement Phase 0 (project setup) ONLY.

When Phase 0 is complete: update STATUS.md, write PHASE_0_REPORT.md
and FEATURES.md per section 13 rule 7, commit, push, then STOP and
wait for explicit approval before starting Phase 1.

When you do get approval for Phase 1: work only inside
packages/xtend_sip_core/. Do not create the android, ios, or flutter
packages yet. Build SIP/SDP/RTP/transport entirely from scratch, no
external SIP library dependency. Verify Phase 1's exit test using a
plain Dart script or `dart test`, runnable with no Flutter SDK.
```
