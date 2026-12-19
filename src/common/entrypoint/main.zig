const std = @import("std");
const Io = std.Io;

const day = @import("day");

pub fn main(init: std.process.Init) !void {
    var inbuff: [1024]u8 = undefined;
    var file_reader: Io.File.Reader = .init(.stdin(), init.io, &inbuff);
    const reader = &file_reader.interface;

    var outbuff: [1024]u8 = undefined;
    var file_writer: Io.File.Writer = .init(.stdout(), init.io, &outbuff);
    const writer = &file_writer.interface;

    try day.solve(init, reader, writer);
}
