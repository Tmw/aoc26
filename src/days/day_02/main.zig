const std = @import("std");
const aoc = @import("aoc");
const Io = std.Io;
const Top = aoc.Collections.Top;

const Waypoint = enum(usize) { R, O, Y, G, B, V };
const NUM_UNIQUE_WAYPOINTS: u8 = @typeInfo(Waypoint).@"enum".field_names.len;

const Robot = struct {
    // robot always starts on red; next red is 6 steps away.
    distances: std.enums.EnumArray(Waypoint, u8) = .init(.{
        .R = 6,
        .O = 1,
        .Y = 2,
        .G = 3,
        .B = 4,
        .V = 5,
    }),

    // move to moves the robot and returns the travelled distance
    pub fn moveTo(self: *@This(), waypoint: Waypoint) u8 {
        const distance = self.currentDistanceTo(waypoint);
        var iter = self.distances.iterator();

        while (iter.next()) |dst| {
            var distance_left = distance;
            if (distance_left >= dst.value.*) {
                distance_left -= dst.value.*;
                self.distances.set(dst.key, NUM_UNIQUE_WAYPOINTS - distance_left);
                continue;
            }

            self.distances.set(dst.key, dst.value.* - distance_left);
        }

        return distance;
    }

    pub fn currentDistanceTo(self: *@This(), waypoint: Waypoint) u8 {
        return self.distances.get(waypoint);
    }

    // next farthest waypoint returns the waypoint with the greatest distance
    // picked from the list of provided waypoints.
    pub fn nextMostDistantWaypoint(self: *@This(), candidates: []const Waypoint) Waypoint {
        var result: Waypoint = undefined;
        var distance: usize = 0;

        for (candidates) |candidate| {
            if (self.distances.get(candidate) > distance) {
                result = candidate;
                distance = self.distances.get(candidate);
            }
        }

        return result;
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

test "nextFarthestWaypoint" {
    var robot = Robot{};

    // with robot currently on R, looping around to the next R is the farthest
    try std.testing.expectEqual(
        Waypoint.R,
        robot.nextMostDistantWaypoint(&[_]Waypoint{ .R, .O, .Y }),
    );

    // next farthest away if not looping around is Y in this provided list
    try std.testing.expectEqual(
        Waypoint.Y,
        robot.nextMostDistantWaypoint(&[_]Waypoint{ .O, .Y }),
    );

    // even when not sorted or with duplicates
    try std.testing.expectEqual(
        Waypoint.Y,
        robot.nextMostDistantWaypoint(&[_]Waypoint{ .Y, .O, .Y }),
    );
}

pub fn solve(
    init: std.process.Init,
    reader: *Io.File.Reader,
    reporter: *aoc.Reporter,
) !void {
    var robot = Robot{};
    var totalDistance: usize = 0;
    var waypointFrequency: std.AutoHashMap(Waypoint, usize) = .init(init.gpa);
    defer waypointFrequency.deinit();

    // part one:
    while (true) {
        const byte = reader.interface.takeByte() catch |err| switch (err) {
            error.EndOfStream => break,
            else => return err,
        };

        if (byte == '\n') break;

        const waypoint = try parseWaypoint(byte);
        totalDistance += robot.moveTo(waypoint);

        if (waypointFrequency.get(waypoint)) |count| {
            try waypointFrequency.put(waypoint, count + 1);
        } else {
            try waypointFrequency.put(waypoint, 1);
        }
    }
    reporter.answerPartOne(totalDistance);

    // part two:
    // move to initial location
    _ = robot.moveTo(.R);

    var currentLoc: Waypoint = .R;
    var total: usize = 0;
    while (waypointFrequency.count() > 0) {
        total += robot.moveTo(currentLoc);

        // look up frequency of the waypoint, multiply by distance
        // multiply the distance
        if (waypointFrequency.get(currentLoc)) |times| {
            const currentDistance = robot.currentDistanceTo(currentLoc);
            total += (times - 1) * currentDistance;
            _ = waypointFrequency.remove(currentLoc);
        }

        // the list of waypoints should be the keys of the frequencyMap.
        var iter = waypointFrequency.keyIterator();
        var buf: [NUM_UNIQUE_WAYPOINTS]Waypoint = undefined;
        var candidates: std.ArrayList(Waypoint) = .initBuffer(&buf);
        while (iter.next()) |key| {
            try candidates.appendBounded(key.*);
        }

        currentLoc = robot.nextMostDistantWaypoint(candidates.items);
    }

    reporter.answerPartTwo(total);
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
