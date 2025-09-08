const std = @import("std");
const rl = @import("raylib");

const PointBox = @This();

rect: rl.Rectangle,
color: rl.Color,
alloc: ?std.mem.Allocator,

fn generateRandomColor() !rl.Color {
    var prng: std.Random.DefaultPrng = .init(blk: {
        var seed: u64 = undefined;
        try std.posix.getrandom(std.mem.asBytes(&seed));
        break :blk seed;
    });
    const rand = prng.random();

    return switch (rand.intRangeAtMost(u2, 1, 3)) {
        1 => rl.Color.red,
        2 => rl.Color.blue,
        3 => rl.Color.green,
        else => unreachable,
    };
}

pub fn init() !PointBox {
    return .{
        .rect = .{
            .x = 0,
            .y = 0,
            .height = 20,
            .width = 75,
        },
        .color = try generateRandomColor(),
        .alloc = null,
    };
}

pub fn construct(alloc: std.mem.Allocator, x: f32, y: f32) !*PointBox {
    var p_box = try alloc.create(PointBox);
    p_box.color = try generateRandomColor();
    p_box.rect = .{
        .x = x,
        .y = y,
        .height = 20,
        .width = 75,
    };
    p_box.alloc = alloc;
    return p_box;
}

pub inline fn deinit(self: *PointBox) void {
    if (self.alloc) |allocator| {
        allocator.destroy(self);
    }
}

pub fn draw(self: *const PointBox) void {
    rl.drawRectangle(
        @intFromFloat(self.rect.x),
        @intFromFloat(self.rect.y),
        @intFromFloat(self.rect.width),
        @intFromFloat(self.rect.height),
        self.color,
    );
}
