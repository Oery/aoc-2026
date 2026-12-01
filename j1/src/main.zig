const std = @import("std");
const Io = std.Io;

const j1 = @import("j1");

fn sortKeys(_: void, a: [2]i32, b: [2]i32) bool {
    return (a[1] > b[1]);
}

pub fn main(init: std.process.Init) !void {
    if (init.minimal.args.vector.len != 2) {
        std.log.err("usage: ./j1 input.txt", .{});
        return;
    }

    const io = init.io;

    const file = Io.Dir.cwd().openFile(io, "./input.txt", .{}) catch unreachable;
    defer file.close(io);

    var lst = std.ArrayList(i32).empty;
    defer lst.deinit(init.gpa);

    var buffer: [4096]u8 = undefined;
    var f_reader = file.reader(io, &buffer);

    var line = std.Io.Writer.Allocating.init(init.gpa);
    defer line.deinit();

    while (true) {
        _ = f_reader.interface.streamDelimiter(&line.writer, '\n') catch |err| {
            if (err == error.EndOfStream) break else return err;
        };
        _ = f_reader.interface.toss(1);
        const number = try std.fmt.parseInt(i32, line.written(), 10);
        try lst.append(init.gpa, number);
        line.clearRetainingCapacity();
    }

    var map = std.AutoHashMap(i32, i32).init(init.gpa);
    defer map.deinit();

    for (lst.items) |num| {
        if (map.get(num)) |val| {
            try map.put(num, val + 1);
        } else {
            try map.put(num, 1);
        }
    }

    var kvp_lst = std.ArrayList([2]i32).empty;
    defer kvp_lst.deinit(init.gpa);

    var it = map.iterator();

    while (it.next()) |entry| {
        const a = .{ entry.key_ptr.*, entry.value_ptr.* };
        try kvp_lst.append(init.gpa, a);
    }

    std.mem.sort(
        [2]i32,
        kvp_lst.items,
        {},
        sortKeys,
    );

    // for (kvp_lst.items) |item| {
    //     std.log.info("{}: {}", .{ item[0], item[1] });
    // }

    const answer = kvp_lst.items[0][0] * kvp_lst.items[1][0] * kvp_lst.items[2][0];
    std.log.info("Answer: {}", .{answer});

    const last = kvp_lst.items.len - 1;
    const answer_two = kvp_lst.items[last][0] * kvp_lst.items[last - 1][0] * kvp_lst.items[last - 2][0];
    std.log.info("Answer 2: {}", .{answer_two});
}
