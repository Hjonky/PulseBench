const std = @import("std");
const microzig = @import("microzig");

const PicoBuild = microzig.MicroBuild(.{ .rp2xxx = true });

pub fn build(b: *std.Build) void {
    const dep = b.dependency("microzig", .{});
    const pico = PicoBuild.init(b, dep) orelse return;

    const firmware = pico.add_firmware(.{
        .name = "pulsebench",
        .target = pico.ports.rp2xxx.boards.raspberrypi.pico,
        .optimize = .ReleaseSmall,
        .root_source_file = b.path("src/main.zig"),
    });

    pico.install_firmware(firmware, .{});
}
