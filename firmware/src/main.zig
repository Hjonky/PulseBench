const microzig = @import("microzig");

pub const panic = microzig.panic;
pub const std_options = microzig.std_options(.{});

comptime {
    _ = microzig.export_startup();
}

const pin_config = microzig.hal.pins.GlobalConfiguration{
    .GPIO0 = .{ .function = .UART0_TX },
    .GPIO3 = .{ .name = "signal_in", .direction = .in, .pull = .down },
    .GPIO25 = .{ .name = "led", .direction = .out },
};

pub fn main() !void {
    const pins = pin_config.apply();

    const uart = microzig.hal.uart.instance.UART0;
    uart.apply(.{
        .clock_config = microzig.hal.clock_config,
        .baud_rate = 115200,
    });

    _ = try uart.write_blocking("hello\n", .no_deadline);

    while (true) {
        var samples: [20]u1 = undefined;
        for (0..samples.len) |i| {
            samples[i] = pins.signal_in.read();
            microzig.hal.time.sleep_ms(50);
        }

        var bits: [20]u8 = "00000000000000000000".*;
        for (samples, 0..samples.len) |level, i| {
            bits[i] += level;
        }

        _ = try uart.write_blocking(&bits, .no_deadline);
        _ = try uart.write_blocking("\n", .no_deadline);

        for (samples) |level| {
            pins.led.put(level);
            microzig.hal.time.sleep_ms(200);
        }
    }
}
