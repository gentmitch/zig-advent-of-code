const std = @import("std");

pub fn day1(init: std.process.Init) !void {
    const cwd = std.Io.Dir.cwd();
    const file = try cwd.openFile(init.io, "src/day1/data.txt", .{ .mode = .read_only });
    defer file.close(init.io);

    const file_length = try file.length(init.io);
    const allocator = std.heap.page_allocator;
    const input = try allocator.alloc(u8, file_length);
    defer allocator.free(input);

    var fr = file.reader(init.io, input);
    const reader = &fr.interface;

    var current_pos: i32 = 50;
    var part1_end_of_rotation_zeros: i32 = 0;
    var part2_every_click_zeros: i64 = 0;

    while (try reader.takeDelimiter('\n')) |raw_line| {
        const line = std.mem.trim(u8, raw_line, " \t\r");
        if (line.len < 2) continue;

        const letter = line[0];
        const distance = std.fmt.parseInt(i32, line[1..], 10) catch |err| {
            std.debug.print("Failed to parse line '{s}': {}\n", .{ line, err });
            continue;
        };

        if (letter == 'R') {
            // Part 2: Calculate hits during rotation moving towards higher numbers
            // If current_pos is 0, we don't count it yet; we count when we hit it again after 100 clicks.
            const to_first_zero = if (current_pos == 0) @as(i32, 100) else 100 - current_pos;
            if (distance >= to_first_zero) {
                const remaining = distance - to_first_zero;
                part2_every_click_zeros += 1 + @divFloor(remaining, 100);
            }
            current_pos = @mod(current_pos + distance, 100);
        } else if (letter == 'L') {
            // Part 2: Calculate hits during rotation moving towards lower numbers
            const to_first_zero = if (current_pos == 0) @as(i32, 100) else current_pos;
            if (distance >= to_first_zero) {
                const remaining = distance - to_first_zero;
                part2_every_click_zeros += 1 + @divFloor(remaining, 100);
            }
            current_pos = @mod(current_pos - distance, 100);
        }

        // Part 1: Check if dial points at 0 after the rotation completes
        if (current_pos == 0) {
            part1_end_of_rotation_zeros += 1;
        }
    }

    std.debug.print("Part 1 (End of rotations): {d}\n", .{part1_end_of_rotation_zeros});
    std.debug.print("Part 2 (Every click during rotations): {d}\n", .{part2_every_click_zeros});
}
