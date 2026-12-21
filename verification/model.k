import std;
import async_waitgroup from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import channel;
fn main() {
    for mask in 256 {
        var g = async_waitgroup::open_group(); let a = async_waitgroup::add(g); let b = async_waitgroup::add(g); async_waitgroup::seal(g);
        var seen: i64 = 0; var cancelled = false; var want = false; var actual = false; var ok = true;
        for j in 4 {
            let op = (mask >> (2 * j)) & 3;
            if op == 2 { want = !cancelled && seen != 3; actual = async_waitgroup::cancel(g); if want { cancelled = true; } }
            else { want = op < 2 && !cancelled && (seen & (1 << op)) == 0; actual = async_waitgroup::finish(g, op) == 0; if want { seen |= 1 << op; } }
            let expected = if cancelled { 2 } else { if seen == 3 { 0 } else { 3 } };
            let counts = [2, 1, 1, 0]; if actual != want || g.pending != counts[seen] || async_waitgroup::result(g) != expected || channel::is_closed(channel::Channel<i64> { id: g.id }) != (expected != 3) { ok = false; }
        }
        async_waitgroup::cancel(g); let released = async_waitgroup::release(g); law(mask, want, actual, ok && released && !async_waitgroup::release(g));
    }
    var bg = async_waitgroup::open_group();
    let f0 = async_waitgroup::add_many(bg, 3);
    let b_ok = f0 == 0 && async_waitgroup::total_count(bg) == 3 && async_waitgroup::pending_count(bg) == 3 && !async_waitgroup::is_done(bg)
        && async_waitgroup::seal(bg) && async_waitgroup::finish(bg, 0) == 0 && async_waitgroup::is_task_done(bg, 0) && !async_waitgroup::is_task_done(bg, 1)
        && async_waitgroup::finish(bg, 1) == 0 && async_waitgroup::finish(bg, 2) == 0 && async_waitgroup::is_done(bg) && async_waitgroup::release(bg);
    law(256, true, b_ok, b_ok);
}
