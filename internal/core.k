namespace core;

import std;

fn msg_ok(bytes: i64) -> bool {
    return bytes >= 0 && bytes <= 4096;
}
