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
    var map: std.AutoHashMap(u64, u64) = .init(init.gpa);
    defer map.deinit();

    // turn into map with item => occurances
    while (try reader.takeDelimiter('\n')) |line| {
        const item = try std.fmt.parseInt(u64, line, 10);
        const count = map.get(item) orelse 0;
        try map.put(item, count + 1);
    }

    // transform into array we can sort
    var list: std.ArrayList(Item) = try .initCapacity(init.gpa, map.count());
    defer list.deinit(init.gpa);

    var iter = map.iterator();
    while (iter.next()) |entry| {
        try list.append(init.gpa, .{
            .identifier = entry.key_ptr.*,
            .count = entry.value_ptr.*,
        });
    }

    // sort results by count
    std.mem.sort(Item, list.items, {}, lessThan);

    // multiply the counts
    const n = @min(3, list.items.len);
    const top_items = list.items[0..n];
    const bottom_items = list.items[list.items.len - n ..];

    reporter.answerPartOne(product(top_items));
    reporter.answerPartTwo(product(bottom_items));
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
