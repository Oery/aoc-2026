const std = @import("std");
const Io = std.Io;

const j2 = @import("j2");

const wps = [_]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };

fn index_of(a: u8) i32 {
    for (wps, 0..) |wp, i| {
        if (wp == a) return @intCast(i);
    }
    return 0;
}

fn distance(a: u8, b: u8) i32 {
    const idx_a = index_of(a);
    var idx_b = index_of(b);

    if (idx_b <= idx_a)
        idx_b += 6;

    return idx_b - idx_a;
}

pub fn main(init: std.process.Init) !void {
    if (init.minimal.args.vector.len != 2) {
        std.log.err("usage: ./j1 input.txt", .{});
        return;
    }

    const io = init.io;

    const arena: std.mem.Allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    const file = Io.Dir.cwd().openFile(io, args[1], .{}) catch unreachable;
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var f_reader = file.reader(io, &buffer);

    var line = std.Io.Writer.Allocating.init(init.gpa);
    defer line.deinit();

    while (true) {
        _ = f_reader.interface.streamDelimiter(&line.writer, '\n') catch |err| {
            if (err == error.EndOfStream) break else return err;
        };
        _ = f_reader.interface.toss(1);
    }

    var waypoints = line.toArrayList();
    defer waypoints.deinit(init.gpa);

    std.log.info("Input: {s}", .{waypoints.items});

    var total_distance: i32 = 0;
    var current: u8 = 'r';

    for (waypoints.items) |wp| {
        total_distance += distance(current, wp);
        current = wp;
    }

    std.log.info("Total Distance: {}", .{total_distance});

    // Part Two

    try part_two(init, waypoints);
}

fn get_best_instruction(current: u8, instructions: std.AutoHashMap(u8, i32)) std.AutoHashMap(u8, i32).Entry {
    var it = instructions.iterator();
    var best_entry = it.next().?;
    var best_distance: i32 = distance(current, best_entry.key_ptr.*);

    while (it.next()) |entry| {
        const dist = distance(current, entry.key_ptr.*);

        if (dist > best_distance) {
            best_distance = dist;
            best_entry = entry;
        }
    }

    return best_entry;
}

fn part_two(init: std.process.Init, waypoints: std.ArrayList(u8)) !void {
    var instructions = std.AutoHashMap(u8, i32).init(init.gpa);
    defer instructions.deinit();

    for (waypoints.items) |wp| {
        const value = instructions.get(wp) orelse 0;
        try instructions.put(wp, value + 1);
    }

    var it = instructions.iterator();

    while (it.next()) |entry| {
        std.log.info("{c}: {}", .{ entry.key_ptr.*, entry.value_ptr.* });
    }

    var total_distance: i32 = 0;
    var current: u8 = 'r';

    while (instructions.unmanaged.size > 0) {
        const best_entry = get_best_instruction(current, instructions);

        total_distance += distance(current, best_entry.key_ptr.*);
        best_entry.value_ptr.* -= 1;

        current = best_entry.key_ptr.*;

        if (best_entry.value_ptr.* <= 0) {
            _ = instructions.remove(best_entry.key_ptr.*);
        }
    }

    std.log.info("Best Total Distance: {}", .{total_distance});
}
