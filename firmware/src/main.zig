const microzig = @import("microzig");

pub const panic = microzig.panic;
pub const std_options = microzig.std_options(.{});

comptime {
    _ = microzig.export_startup();
}

pub fn main() void {
    const pins = microzig.board.pin_config.apply();
    pins.led.set_direction(.out);
    while (true) {
        pins.led.toggle();
        microzig.hal.time.sleep_ms(100);
        pins.led.toggle();
        microzig.hal.time.sleep_ms(500);
    }
}
