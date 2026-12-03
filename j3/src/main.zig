const std = @import("std");
const Io = std.Io;

const j3 = @import("j3");

fn get_squares(lst: std.ArrayList(std.ArrayList(u8)), x: usize, y: usize) i32 {
    var squares: i32 = 0;

    for (x..lst.items.len) |x2| {
        if (lst.items[x2].items[y] != '#') continue;
        const length = x2 - x;

        if (length <= 0 or length + y >= lst.items[x2].items.len) {
            continue;
        }

        if (lst.items[x2].items[y + length] == '#' and lst.items[x].items[y + length] == '#') {
            squares += 1;
        }
    }

    return squares;
}

fn get_rotated_squares(lst: std.ArrayList(std.ArrayList(u8)), x: usize, y: usize) i32 {
    var squares: i32 = 0;

    for (x..lst.items.len) |x2| {
        for ((y + 1)..lst.items.len) |y2| {
            if (lst.items[x2].items[y2] != '#' or (x2 == x and y2 == y)) continue;

            const len_x = x2 - x;
            const len_y = y2 - y;

            if (len_x > y) {
                continue;
            }

            if (x + len_y >= lst.items.len or lst.items[x + len_y].items[y - len_x] != '#') {
                continue;
            }

            if (x2 + len_y >= lst.items.len or lst.items[x2 + len_y].items[y2 - len_x] != '#') {
                continue;
            }

            squares += 1;
        }
    }

    return squares;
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

    var lst = std.ArrayList(std.ArrayList(u8)).empty;

    while (true) {
        _ = f_reader.interface.streamDelimiter(&line.writer, '\n') catch |err| {
            if (err == error.EndOfStream) break else return err;
        };
        _ = f_reader.interface.toss(1);

        var item = try std.ArrayList(u8).initCapacity(arena, 1);

        try item.appendSlice(arena, line.written());
        try lst.append(arena, item);

        line.clearRetainingCapacity();
    }

    var total_squares: i32 = 0;
    var total_rotated_squares: i32 = 0;

    for (lst.items, 0..) |_, i| {
        for (lst.items[i].items, 0..) |char_j, j| {
            if (char_j != '#') continue;
            total_squares += get_squares(lst, i, j);
            total_rotated_squares += get_rotated_squares(lst, i, j);
        }
    }

    std.log.info("input contains {} squares", .{total_squares});
    std.log.info("input contains {} rotated squares", .{total_rotated_squares});
}
