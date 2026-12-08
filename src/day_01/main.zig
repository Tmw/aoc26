const std = @import("std");
const Io = std.Io;

const Item = struct {
    identifier: u64,
    count: u64,
};

pub fn main(init: std.process.Init) !void {
    var inbuff: [1024]u8 = undefined;
    var file_reader: Io.File.Reader = .init(.stdin(), init.io, &inbuff);
    const rdr = &file_reader.interface;
    var map: std.AutoHashMap(u64, u64) = .init(init.gpa);
    defer map.deinit();

    // turn into map with item => occurances
    while (try rdr.takeDelimiter('\n')) |line| {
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

    var outbuff: [1024]u8 = undefined;
    var file_writer: Io.File.Writer = .init(.stdout(), init.io, &outbuff);
    const writer = &file_writer.interface;

    try writer.print("result A: {any}\n", .{product(top_items)});
    try writer.print("result B: {any}\n", .{product(bottom_items)});
    try writer.flush();
}

fn product(items: []Item) u64 {
    var total: u64 = 1;
    for (items) |item| {
        total *= item.identifier;
    }

    return total;
}

fn lessThan(_: void, a: Item, b: Item) bool {
    return a.count > b.count;
}
