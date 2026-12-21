namespace async_waitgroup;
import std;
import channel;
// The coordinator issues task IDs. Each ID is completed at most once.
// Waiters observe channel closure without consuming one another's notifications.
struct Group { id: u64 = 0, pending: i64 = 0, count: i64 = 0, done_bits: u64 = 0, sealed: bool = false, cancelled: bool = false, done: bool[>..] = [] }
inline fn waitgroup_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid or duplicate"; } if rc == 2 { return "cancelled"; } return "not ready"; }
inline fn open_group() -> Group {
    let c = channel::open<i64>(1); return Group { id: c.id, .. };
}
inline fn add(g: Group&) -> i64 {
    if g.id == 0 || g.sealed { return -1; }
    let id = g.count;
    if id >= 64 { g.done.push(false); }
    g.count += 1; g.pending += 1; return id;
}
inline fn add_many(g: Group&, n: i64) -> i64 {
    if g.id == 0 || g.sealed || n <= 0 { return -1; }
    let first = g.count;
    let end = first + n;
    if end > 64 {
        let start_ext = if first > 64 { first } else { 64 };
        for i in start_ext..end { g.done.push(false); }
    }
    g.count = end; g.pending += n; return first;
}
inline fn seal(g: Group&) -> bool {
    if g.id == 0 || g.sealed { return false; } g.sealed = true;
    if g.pending == 0 { channel::close(channel::Channel<i64> { id: g.id }); } return true;
}
inline fn is_task_done(g: Group&, id: i64) -> bool {
    if g.id == 0 || id < 0 || id >= g.count { return false; }
    if id < 64 { return (g.done_bits & ((1 as u64) << (id as u64))) != 0; }
    return g.done[id - 64];
}
inline fn finish(g: Group&, id: i64) -> i64 {
    if g.id == 0 || g.cancelled || id < 0 || id >= g.count { return 1; }
    if id < 64 {
        let bit = (1 as u64) << (id as u64);
        if (g.done_bits & bit) != 0 { return 1; }
        g.done_bits |= bit;
    } else {
        let idx = id - 64;
        if g.done[idx] { return 1; }
        g.done[idx] = true;
    }
    g.pending -= 1;
    if g.sealed && g.pending == 0 { channel::close(channel::Channel<i64> { id: g.id }); } return 0;
}
inline fn cancel(g: Group&) -> bool {
    if g.id == 0 || g.cancelled || (g.sealed && g.pending == 0) { return false; }
    g.sealed = true; g.cancelled = true; channel::close(channel::Channel<i64> { id: g.id }); return true;
}
async fn wait_zero(id: u64) -> bool {
    if id == 0 { return false; }
    let value, received = await channel::recv_async(channel::Channel<i64> { id: id }); return !received;
}
inline fn pending_count(g: Group&) -> i64 {
    if g.id == 0 { return 0; } return g.pending;
}
inline fn total_count(g: Group&) -> i64 {
    if g.id == 0 { return 0; } return g.count;
}
inline fn is_done(g: Group&) -> bool {
    return g.id != 0 && (g.cancelled || (g.sealed && g.pending == 0));
}
inline fn result(g: Group&) -> i64 {
    if g.id == 0 { return 1; } if g.cancelled { return 2; } if g.sealed && g.pending == 0 { return 0; } return 3;
}
inline fn release(g: Group&) -> bool {
    if g.id == 0 || result(g) == 3 { return false; }
    channel::release(channel::Channel<i64> { id: g.id }); g.id = 0; return true;
}
