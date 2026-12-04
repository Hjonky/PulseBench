const microzig = @import("microzig");

pub const panic = microzig.panic;
pub const std_options = microzig.std_options(.{});

comptime {
    _ = microzig.export_startup();
}

const pin_config = microzig.hal.pins.GlobalConfiguration{
    .GPIO0 = .{ .function = .UART0_TX },
    .GPIO3 = .{ .name = "signal_in", .direction = .in, .pull = .down, .function = .PIO0 },
    .GPIO25 = .{ .name = "led", .direction = .out },
};

const pio_hal = microzig.hal.pio;
const capture_program = blk: {
    @setEvalBranchQuota(100_000);
    break :blk pio_hal.assemble(@embedFile("capture.pio"), .{})
        .get_program_by_name("capture");
};

pub fn main() !void {
    const pins = pin_config.apply();

    const pio = pio_hal.num(0);
    const sm: pio_hal.StateMachine = .sm0;

    try pio.sm_load_and_start_program(sm, capture_program, .{
        .pin_mappings = .{ .in_base = pins.signal_in },
        .shift = .{ .in_shiftdir = .left },
    });
    pio.sm_set_enabled(sm, true);

    const uart = microzig.hal.uart.instance.UART0;
    uart.apply(.{
        .clock_config = microzig.hal.clock_config,
        .baud_rate = 115200,
    });

    _ = try uart.write_blocking("hello\n", .no_deadline);

    while (true) {
        var samples: [20]u1 = undefined;
        for (0..samples.len) |i| {
            pio.sm_blocking_write(sm, 0);
            const word = pio.sm_blocking_read(sm);
            samples[i] = @truncate(word);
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
