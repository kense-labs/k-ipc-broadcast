import std;
import ipc_broadcast from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for p0 in 0..2 {
        for p1 in 0..2 {
            for p2 in 0..2 {
                for bad_sz in 0..2 {
                    var b = ipc_broadcast::LocalBus { peers: 3, .. };
                    b.peer_alive[0] = p0;
                    b.peer_alive[1] = p1;
                    b.peer_alive[2] = p2;
                    let cnt = p0 + p1 + p2;
                    let sz = if bad_sz == 1 { 5000 } else { 64 };
                    let exp = bad_sz == 0 && cnt > 0;
                    let r = ipc_broadcast::publish_event(b, sz);
                    let post = if exp { r.rc == 0 && r.delivered == cnt && b.seq == 1 } else { r.rc > 0 && b.seq == 0 };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
