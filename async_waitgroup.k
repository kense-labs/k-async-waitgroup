namespace async_waitgroup;
import std;
import channel;
// The coordinator issues task IDs. Each ID is completed at most once.
// Waiters observe channel closure without consuming one another's notifications.
struct Group { id: u64 = 0, pending: i64 = 0, sealed: bool = false, cancelled: bool = false, done: bool[>..] = [] }
inline fn waitgroup_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid or duplicate"; } if rc == 2 { return "cancelled"; } return "not ready"; }
inline fn open_group() -> Group {
    let c = channel::open<i64>(1); return Group { id: c.id, .. };
}
inline fn add(g: Group&) -> i64 {
    if g.id == 0 || g.sealed { return -1; } let id = g.done.len; g.done.push(false); g.pending += 1; return id;
}
inline fn seal(g: Group&) -> bool {
    if g.id == 0 || g.sealed { return false; } g.sealed = true;
    if g.pending == 0 { channel::close(channel::Channel<i64> { id: g.id }); } return true;
}
inline fn finish(g: Group&, id: i64) -> i64 {
    if g.id == 0 || g.cancelled || id < 0 || id >= g.done.len || g.done[id] { return 1; }
    g.done[id] = true; g.pending -= 1;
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
inline fn result(g: Group&) -> i64 {
    if g.id == 0 { return 1; } if g.cancelled { return 2; } if g.sealed && g.pending == 0 { return 0; } return 3;
}
inline fn release(g: Group&) -> bool {
    if g.id == 0 || result(g) == 3 { return false; }
    channel::release(channel::Channel<i64> { id: g.id }); g.id = 0; return true;
}
