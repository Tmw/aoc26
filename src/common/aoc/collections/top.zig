const std = @import("std");

pub fn Top(
    comptime item: type,
    comptime n: usize,
    comptime less_than_fn: fn (void, item, item) bool,
) type {
    return struct {
        const Self = @This();
        items: [n]item = undefined,
        len: usize = 0,

        pub const empty: Self = .{};

        pub fn insert(self: *Self, new_item: item) bool {
            if (self.len == n and
                less_than_fn({}, self.items[n - 1], new_item))
            {
                return false;
            }

            const idx = self.findInsertionIndex(new_item);

            // Make room for the new item.
            var i = @min(self.len, n - 1);
            while (i > idx) : (i -= 1) {
                self.items[i] = self.items[i - 1];
            }

            self.items[idx] = new_item;

            if (self.len < n) {
                self.len += 1;
            }

            return true;
        }

        fn findInsertionIndex(self: *const Self, new_item: item) usize {
            var low: usize = 0;
            var high: usize = self.len;

            while (low < high) {
                const idx = low + (high - low) / 2;
                const current_item = self.items[idx];

                if (less_than_fn({}, current_item, new_item)) {
                    low = idx + 1;
                } else {
                    high = idx;
                }
            }

            return low;
        }

        pub fn all(self: *Self) []const item {
            return self.items[0..self.len];
        }
    };
}

test "Top - configured with std.sort.desc(u8) keeps highest first" {
    const Case = struct {
        inputs: []const u8,
        expected: []const u8,
    };

    const cases = [_]Case{
        .{ .inputs = &.{1}, .expected = &.{1} },
        .{ .inputs = &.{ 1, 2 }, .expected = &.{ 2, 1 } },
        .{ .inputs = &.{ 2, 1 }, .expected = &.{ 2, 1 } },
        .{ .inputs = &.{ 2, 1, 6 }, .expected = &.{ 6, 2, 1 } },
        .{ .inputs = &.{ 2, 1, 6, 5 }, .expected = &.{ 6, 5, 2 } },
        .{ .inputs = &.{ 2, 2, 6, 5 }, .expected = &.{ 6, 5, 2 } },
        .{ .inputs = &.{ 2, 5, 6, 5 }, .expected = &.{ 6, 5, 5 } },
    };

    const Top3 = Top(u8, 3, std.sort.desc(u8));
    inline for (cases) |case| {
        var t: Top3 = .empty;
        for (case.inputs) |item| {
            _ = t.insert(item);
        }

        try std.testing.expectEqualSlices(
            u8,
            case.expected,
            t.all(),
        );
    }
}

test "Top - configured with std.sort.asc(u8) keeps lowest" {
    const Case = struct {
        inputs: []const u8,
        expected: []const u8,
    };

    const cases = [_]Case{
        .{ .inputs = &.{1}, .expected = &.{1} },
        .{ .inputs = &.{ 1, 2 }, .expected = &.{ 1, 2 } },
        .{ .inputs = &.{ 2, 1 }, .expected = &.{ 1, 2 } },
        .{ .inputs = &.{ 2, 1, 6 }, .expected = &.{ 1, 2, 6 } },
        .{ .inputs = &.{ 2, 1, 6, 5 }, .expected = &.{ 1, 2, 5 } },
        .{ .inputs = &.{ 2, 2, 6, 5 }, .expected = &.{ 2, 2, 5 } },
        .{ .inputs = &.{ 2, 5, 6, 5 }, .expected = &.{ 2, 5, 5 } },
    };

    const Top3 = Top(u8, 3, std.sort.asc(u8));
    inline for (cases) |case| {
        var t: Top3 = .empty;
        for (case.inputs) |item| {
            _ = t.insert(item);
        }

        try std.testing.expectEqualSlices(
            u8,
            case.expected,
            t.all(),
        );
    }
}
