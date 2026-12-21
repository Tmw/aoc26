const std = @import("std");

const Day = struct {
    executable_name: []const u8,
    module_name: []const u8,
};

const days = [_]Day{
    .{ .executable_name = "day-01", .module_name = "day_01" },
    .{ .executable_name = "day-01-hashmapless", .module_name = "day_01_hashmapless" },
    .{ .executable_name = "day-02", .module_name = "day_02" },
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const aoc = b.createModule(.{
        .root_source_file = b.path("src/common/aoc/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{},
    });

    const aoc_tests = b.addTest(.{
        .root_module = aoc,
    });

    const run_aoc_tests = b.addRunArtifact(aoc_tests);
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_aoc_tests.step);

    for (days) |day| {
        const day_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/days/{s}/main.zig", .{day.module_name})),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "aoc", .module = aoc },
            },
        });

        const day_executable = b.addExecutable(.{
            .name = day.executable_name,
            .root_module = b.createModule(.{
                .root_source_file = b.path(b.fmt("src/common/entrypoint/main.zig", .{})),
                .target = target,
                .optimize = optimize,
                .imports = &.{
                    .{ .name = "day", .module = day_module },
                    .{ .name = "aoc", .module = aoc },
                },
            }),
        });

        b.installArtifact(day_executable);

        const run_step = b.step(b.fmt("run-{s}", .{day.executable_name}), b.fmt("Run {s}", .{day.executable_name}));
        const run_cmd = b.addRunArtifact(day_executable);
        run_step.dependOn(&run_cmd.step);
        run_cmd.step.dependOn(b.getInstallStep());
        run_cmd.addPassthruArgs();

        const exe_tests = b.addTest(.{
            .root_module = day_executable.root_module,
        });

        const run_exe_tests = b.addRunArtifact(exe_tests);
        test_step.dependOn(&run_exe_tests.step);

        const day_tests = b.addTest(.{
            .root_module = day_module,
        });
        const run_day_tests = b.addRunArtifact(day_tests);
        test_step.dependOn(&run_day_tests.step);
    }
}
