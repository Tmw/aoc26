const std = @import("std");
const Io = std.Io;
const aoc = @import("aoc");
const day = @import("day");

const BUF_SIZE = 1024;
pub fn main(init: std.process.Init) !void {
    var inbuff: [BUF_SIZE]u8 = undefined;
    var file_reader: Io.File.Reader = .init(.stdin(), init.io, &inbuff);
    const reader = &file_reader.interface;

    var outbuff: [BUF_SIZE]u8 = undefined;
    var file_writer: Io.File.Writer = .init(.stdout(), init.io, &outbuff);
    const writer = &file_writer.interface;

    var reporter: aoc.Reporter = .init(init.io);
    try day.solve(init, reader, writer, &reporter);
    try reporter.print(writer);
}
