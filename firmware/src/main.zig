const microzig = @import("microzig");

pub const panic = microzig.panic;
pub const std_options = microzig.std_options(.{});

comptime {
    _ = microzig.export_startup();
}

const pin_config = microzig.hal.pins.GlobalConfiguration{
    .GPIO3 = .{ .name = "signal_in", .direction = .in, .pull = .down },
    .GPIO25 = .{ .name = "led", .direction = .out },
};

pub fn main() void {
    const pins = pin_config.apply();
    while (true) {
        var samples: [20]u1 = undefined;
        for (0..samples.len) |i| {
            samples[i] = pins.signal_in.read();
            microzig.hal.time.sleep_ms(50);
        }
        for (samples) |level| {
            pins.led.put(level);
            microzig.hal.time.sleep_ms(200);
        }
    }
}
