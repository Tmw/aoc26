const std = @import("std");
const aoc = @import("aoc");
const Io = std.Io;
const Top = aoc.Collections.Top;

const Item = struct {
    identifier: u64,
    count: u64,
};

pub fn solve(
    init: std.process.Init,
    reader: *Io.Reader,
    _: *Io.Writer,
    reporter: *aoc.Reporter,
) !void {
    var lines: std.ArrayList(u64) = .empty;
    defer lines.deinit(init.gpa);
    while (try reader.takeDelimiter('\n')) |line| {
        const parsed = try std.fmt.parseInt(u64, line, 10);
        try lines.append(init.gpa, parsed);
    }

    std.mem.sort(u64, lines.items, {}, std.sort.asc(u64));

    const Top3 = Top(Item, 3, lessThan);
    const Bottom3 = Top(Item, 3, moreThan);
    var top_items: Top3 = .empty;
    var bottom_items: Bottom3 = .empty;

    var count: u64 = 1;
    var iter = std.mem.window(u64, lines.items, 2, 1);

    while (iter.next()) |pair| {
        const prev = pair[0];
        const line = pair[1];

        if (prev == line and iter.index != null) {
            count += 1;
            continue;
        }

        const item: Item = .{
            .identifier = prev,
            .count = count,
        };

        _ = top_items.insert(item);
        _ = bottom_items.insert(item);

        count = 1;
    }

    reporter.answerPartOne(product(top_items.all()));
    reporter.answerPartTwo(product(bottom_items.all()));
}

fn product(items: []const Item) u64 {
    var total: u64 = 1;
    for (items) |item| {
        total *= item.identifier;
    }

    return total;
}

fn lessThan(_: void, a: Item, b: Item) bool {
    return a.count > b.count;
}

fn moreThan(_: void, a: Item, b: Item) bool {
    return a.count < b.count;
}
