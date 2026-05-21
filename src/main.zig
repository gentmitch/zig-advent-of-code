const std = @import("std");
const d1 = @import("day1/day1.zig");

pub fn main(init: std.process.Init) !void {
    try d1.day1(init);
}
