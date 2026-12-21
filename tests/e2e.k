import std;
import async_waitgroup from "..";
import tasks;
async fn pending(id: u64) { let signal = await async_waitgroup::wait_zero(id); }
async fn main() {
    var g = async_waitgroup::open_group(); let a = async_waitgroup::add(g); let b = async_waitgroup::add(g); let c = async_waitgroup::add(g);
    assert(async_waitgroup::finish(g, a) == 0 && async_waitgroup::seal(g) && async_waitgroup::add(g) == -1);
    let early, ok = await tasks::timeout(async_waitgroup::wait_zero(g.id), 2); assert(!ok && !async_waitgroup::release(g));
    let one, two = await tasks::join2(tasks::timeout_void(pending(g.id), 2), tasks::timeout_void(pending(g.id), 2)); assert(!one && !two);
    assert(async_waitgroup::finish(g, b) == 0 && async_waitgroup::finish(g, b) == 1 && async_waitgroup::finish(g, c) == 0 && !async_waitgroup::cancel(g));
    let first, second = await tasks::join2(async_waitgroup::wait_zero(g.id), async_waitgroup::wait_zero(g.id)); assert(first && second && async_waitgroup::result(g) == 0 && async_waitgroup::release(g));
    var other = async_waitgroup::open_group(); let j = async_waitgroup::add(other); assert(async_waitgroup::cancel(other) && await async_waitgroup::wait_zero(other.id));
    assert(async_waitgroup::waitgroup_diagnostic(async_waitgroup::result(other)) == "cancelled" && async_waitgroup::finish(other, j) == 1 && async_waitgroup::release(other));
    var batch = async_waitgroup::open_group();
    assert(async_waitgroup::add_many(batch, 0) == -1);
    let first = async_waitgroup::add_many(batch, 3);
    assert(first == 0 && async_waitgroup::total_count(batch) == 3 && async_waitgroup::pending_count(batch) == 3 && !async_waitgroup::is_done(batch));
    assert(async_waitgroup::seal(batch) && async_waitgroup::finish(batch, 0) == 0 && async_waitgroup::is_task_done(batch, 0) && !async_waitgroup::is_task_done(batch, 1));
    assert(async_waitgroup::finish(batch, 1) == 0 && async_waitgroup::finish(batch, 2) == 0 && async_waitgroup::is_done(batch) && async_waitgroup::pending_count(batch) == 0);
    assert(async_waitgroup::release(batch));
    print("E2E OK");
}
