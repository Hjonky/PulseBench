// Imports
const std = @import("std");
const pinMask: u8 = 0b0001;

pub fn main() void {
    const sample: u8 = 0b101;
    std.debug.print("Pins 0-3 {} {} {} {}\n", .{
        isPinHigh(sample, (0)),
        isPinHigh(sample, (1)),
        isPinHigh(sample, (2)),
        isPinHigh(sample, (3)),
    });
}

fn isPinHigh(sample: u8, pin: u3) bool {
    return (sample & (pinMask << pin)) != 0;
}

// Tests
test "reads a high pin" {
    try std.testing.expect(isPinHigh(0b0100, 2));
}
