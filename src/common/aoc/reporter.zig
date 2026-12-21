const std = @import("std");
const Timestamp = std.Io.Timestamp;
const Writer = std.Io.Writer;

pub const Reporter = struct {
    const Self = @This();

    io: std.Io = undefined,
    timerStart: Timestamp,

    partOne: ?usize = null,
    partTwo: ?usize = null,

    pub fn init(io: std.Io) Self {
        return Self{
            .io = io,
            .timerStart = Timestamp.now(io, .awake),
        };
    }

    pub fn answerPartOne(self: *Self, ans: usize) void {
        self.partOne = ans;
    }

    pub fn answerPartTwo(self: *Self, ans: usize) void {
        self.partTwo = ans;
    }

    pub fn print(self: *Self, writer: *Writer) !void {
        const end = Timestamp.now(self.io, .awake);
        if (self.partOne) |partOne| {
            try writer.print("Result part A: {d}\n", .{partOne});
        }
        if (self.partTwo) |partTwo| {
            try writer.print("Result part B: {d}\n", .{partTwo});
        }
        try writer.print("Took {f}\n", .{self.timerStart.durationTo(end)});
        try writer.flush();
    }
};
