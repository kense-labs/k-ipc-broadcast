namespace ipc_broadcast;

import std;
import .internal.ipc_broadcast_core;

struct LocalBus {
    peers:      i64    = 3,
    peer_alive: i64[8] = [0; 8],
    peer_recv:  i64[8] = [0; 8],
    seq:        i64    = 0,
}

struct BroadcastResult {
    ok:        bool = false,
    rc:        i64  = 0,
    delivered: i64  = 0,
    seq:       i64  = 0,
}

fn broadcast_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid broadcast payload size"; }
    return "no live peer listening on broadcast bus";
}

fn publish_event(b: LocalBus&, payload_bytes: i64) -> BroadcastResult {
    if !ipc_broadcast_core::msg_ok(payload_bytes) {
        return BroadcastResult { ok: false, rc: 1, .. };
    }
    var n: i64 = 0;
    for i in 0..b.peers {
        if b.peer_alive[i] == 1 {
            b.peer_recv[(i) & 7] += 1;
            n += 1;
        }
    }
    if n == 0 {
        return BroadcastResult { ok: false, rc: 2, .. };
    }
    b.seq += 1;
    return BroadcastResult { ok: true, rc: 0, delivered: n, seq: b.seq };
}
