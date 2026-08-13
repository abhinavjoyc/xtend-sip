/// XTEND SIP — pure-Dart SIP/VoIP core.
///
/// This package implements SIP, SDP, RTP, RTCP, the G.711 codec and the
/// transport layer from scratch in pure Dart (see BUILD.md). The protocol
/// and media logic must remain pure Dart with no Flutter or platform
/// dependency and no code borrowed from existing SIP/RTP libraries.
///
/// Package layout mirrors BUILD.md section 1:
///
/// ``` text
/// lib/
///   sip/          SIP core (URI, headers, transactions, dialogs, auth)
///   sdp/          SDP offer/answer parsing and negotiation
///   rtp/          RTP (RFC 3550)
///   rtcp/         RTCP sender/receiver reports and BYE
///   codec/        Codec registry interface + G.711 (PCMU/PCMA)
///   transport/    UDP, TCP, TLS, WS, WSS behind a common SipTransport
/// ```
///
/// Phase 0 status: this is a structural scaffold only. No protocol
/// functionality has been implemented yet.
library;
