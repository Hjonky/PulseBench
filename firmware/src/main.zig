const microzig = @import("microzig");

pub const panic = microzig.panic;
pub const std_options = microzig.std_options(.{});

comptime {
    _ = microzig.export_startup();
}

const pin_config = microzig.hal.pins.GlobalConfiguration{
    .GPIO2 = .{ .name = "signal_out", .direction = .out },
    .GPIO3 = .{ .name = "signal_in", .direction = .in, .pull = .down },
    .GPIO25 = .{ .name = "led", .direction = .out },
};

pub fn main() void {
    const pins = pin_config.apply();
    while (true) {
        pins.signal_out.put(1);
        var level = pins.signal_in.read();
        pins.led.put(level);
        microzig.hal.time.sleep_ms(100);
        pins.signal_out.put(0);
        level = pins.signal_in.read();
        pins.led.put(level);
        microzig.hal.time.sleep_ms(500);
    }
}
