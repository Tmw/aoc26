const std = @import("std");
const aoc = @import("aoc");
const Io = std.Io;
const Top = aoc.Collections.Top;

const Waypoint = enum(usize) { R, O, Y, G, B, V };

const Robot = struct {
    // robot always starts on red; next red is 6 steps away.
    distances: [6]u8 = .{ 6, 1, 2, 3, 4, 5 },

    // move to moves the robot and returns the travelled distance
    pub fn moveTo(self: *@This(), waypoint: Waypoint) u8 {
        const tag = @backingInt(waypoint);
        const distance = self.distances[tag];

        for (0..self.distances.len) |idx| {
            var distance_left = distance;
            if (distance_left >= self.distances[idx]) {
                distance_left -= self.distances[idx];
                self.distances[idx] = 6 - distance_left;
                continue;
            }

            self.distances[idx] -= distance_left;
        }

        return distance;
    }
};

test "moving one advances the mappings by one" {
    var robot = Robot{};

    try std.testing.expectEqual(1, robot.moveTo(.O));
    try std.testing.expectEqual(1, robot.moveTo(.Y));
    try std.testing.expectEqual(1, robot.moveTo(.G));
    try std.testing.expectEqual(1, robot.moveTo(.B));
    try std.testing.expectEqual(1, robot.moveTo(.V));
    try std.testing.expectEqual(1, robot.moveTo(.R));
}

test "Example programs" {
    const TestCase = struct {
        waypoints: []const Waypoint,
        expectedDistance: usize,
    };

    const cases = [_]TestCase{
        .{ .waypoints = &[_]Waypoint{ .O, .B, .B, .V, .B }, .expectedDistance = 16 },
        .{ .waypoints = &[_]Waypoint{ .R, .O, .Y, .G, .B, .V }, .expectedDistance = 11 },
        .{ .waypoints = &[_]Waypoint{ .V, .B, .G, .Y, .O, .R }, .expectedDistance = 30 },
        .{ .waypoints = &[_]Waypoint{ .V, .V, .V, .V, .V, .V }, .expectedDistance = 35 },
    };

    for (cases) |case| {
        var robot = Robot{};
        var total: usize = 0;

        for (case.waypoints) |instruction| {
            const dist = robot.moveTo(instruction);
            total += dist;
        }

        try std.testing.expectEqual(case.expectedDistance, total);
    }
}

pub fn solve(
    _: std.process.Init,
    reader: *Io.Reader,
    _: *Io.Writer,
    reporter: *aoc.Reporter,
) !void {
    var robot = Robot{};
    var totalDistance: usize = 0;

    while (true) {
        const byte = reader.takeByte() catch |err| switch (err) {
            error.EndOfStream => break,
            else => return err,
        };

        if (byte == '\n') break;

        const waypoint = try parseWaypoint(byte);
        totalDistance += robot.moveTo(waypoint);
    }

    reporter.answerPartOne(totalDistance);
}

const WaypointParseError = error{InvalidWaypoint};

fn parseWaypoint(char: u8) WaypointParseError!Waypoint {
    return switch (char) {
        'r' => .R,
        'o' => .O,
        'y' => .Y,
        'g' => .G,
        'b' => .B,
        'v' => .V,
        else => WaypointParseError.InvalidWaypoint,
    };
}
