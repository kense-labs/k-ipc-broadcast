import std;
import ipc_broadcast from "..";

fn main() {
    var b = ipc_broadcast::LocalBus { peers: 3, .. };
    b.peer_alive[0] = 1;
    b.peer_alive[2] = 1;
    let r = ipc_broadcast::publish_event(b, 64);
    assert(r.ok && r.delivered == 2 && r.seq == 1 && b.peer_recv[1] == 0);

    b.peer_alive[0] = 0;
    b.peer_alive[2] = 0;
    let none = ipc_broadcast::publish_event(b, 64);
    assert(!none.ok && none.rc == 2);
    assert(ipc_broadcast::broadcast_diagnostic(none.rc) == "no live peer listening on broadcast bus");
    let e1 = ipc_broadcast::publish_event(b, -1);
    assert(!e1.ok && e1.rc == 1);
    print("E2E OK");
}
