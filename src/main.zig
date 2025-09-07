const std = @import("std");
const rl = @import("raylib");
const rlg = @import("raygui");

const PLATFORM_SPEED: f32 = 5.0;

const Platform = struct {
    rect: rl.Rectangle,
    color: rl.Color,

    pub fn init() Platform {
        var p: Platform = .{
            .rect = .{ .height = 20, .width = 100, .x = 350, .y = 0 },
            .color = rl.Color.red,
        };
        p.calcY();
        return p;
    }

    pub fn draw(self: *const Platform) void {
        rl.drawRectangle(
            @intFromFloat(self.rect.x),
            @intFromFloat(self.rect.y),
            @intFromFloat(self.rect.width),
            @intFromFloat(self.rect.height),
            self.color,
        );
    }

    pub fn update(self: *Platform) void {
        if (rl.isWindowResized()) {
            self.calcY();
        }

        if (rl.isKeyDown(.d)) {
            const screen_width: f32 = @floatFromInt(rl.getScreenWidth());
            self.rect.x = if (self.rect.x + self.rect.width + PLATFORM_SPEED > screen_width) screen_width - self.rect.width else self.rect.x + PLATFORM_SPEED;
        }
        if (rl.isKeyDown(.a)) {
            self.rect.x = if (self.rect.x - PLATFORM_SPEED <= 0) 0 else self.rect.x - PLATFORM_SPEED;
        }
    }

    pub fn calcY(self: *Platform) void {
        const render_height = rl.getScreenHeight();
        self.rect.y = 0.9 * @as(f32, @floatFromInt(render_height));
    }
};

pub const Ball = struct {
    center: rl.Vector2,
    radius: f32,
    color: rl.Color,
    speed: rl.Vector2,

    pub fn init() Ball {
        return .{
            .center = .{
                .x = 400,
                .y = 300,
            },
            .speed = .{
                .x = 4,
                .y = 4,
            },
            .radius = 10,
            .color = rl.Color.red,
        };
    }

    pub fn draw(self: *const Ball) void {
        rl.drawCircle(
            @intFromFloat(self.center.x),
            @intFromFloat(self.center.y),
            self.radius,
            self.color,
        );
    }

    pub fn update(self: *Ball) bool {
        const screen_height: f32 = @floatFromInt(rl.getScreenHeight());

        if (self.center.y + self.speed.y >= screen_height) {
            return true;
        }

        const screen_width: f32 = @floatFromInt(rl.getScreenWidth());

        if ((self.center.x + self.speed.x >= screen_width) or (self.center.x + self.speed.x <= 0)) {
            self.speed.x *= -1;
        }

        if (self.center.y + self.speed.y <= 0) {
            self.speed.y *= -1;
        }

        self.center = self.center.add(self.speed);
        return false;
    }

    pub fn collisionUpdateWithRect(self: *Ball, rect: *const rl.Rectangle) bool {
        const box_top_left: rl.Vector2 = .{
            .x = rect.x,
            .y = rect.y,
        };

        const box_top_right: rl.Vector2 = .{
            .x = rect.x + rect.width,
            .y = rect.y,
        };

        const box_bottom_left: rl.Vector2 = .{
            .x = rect.x,
            .y = rect.y + rect.height,
        };

        const box_bottom_right: rl.Vector2 = .{
            .x = rect.x + rect.width,
            .y = rect.y + rect.height,
        };

        var collision: bool = false;

        if (rl.checkCollisionCircleLine(self.center, self.radius, box_top_left, box_top_right) or
            rl.checkCollisionCircleLine(self.center, self.radius, box_bottom_left, box_bottom_right))
        {
            self.speed.y *= -1;
            collision = true;
        }
        if (rl.checkCollisionCircleLine(self.center, self.radius, box_top_left, box_bottom_left) or
            rl.checkCollisionCircleLine(self.center, self.radius, box_top_right, box_bottom_right))
        {
            self.speed.x *= -1;
            collision = true;
        }
        return collision;
    }
};

pub const PointBox = struct {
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
};

fn generatePointBoxes(alloc: std.mem.Allocator) ![]?*PointBox {
    const screen_width: f32 = @floatFromInt(rl.getScreenWidth());

    var curr_x: f32 = 0;
    var curr_y: f32 = 0;

    var items: []?*PointBox = try alloc.alloc(?*PointBox, 50);
    for (0..50) |i| {
        items[i] = try PointBox.construct(alloc, curr_x, curr_y);
        curr_x += 77;
        if (curr_x + 77 >= screen_width) {
            curr_y += 22;
            curr_x = 0;
        }
    }
    return items;
}

pub fn main() !void {
    // rl.setConfigFlags(.{ .window_resizable = true });
    rl.initWindow(800, 600, "Hello World");
    defer rl.closeWindow();

    rl.setTargetFPS(60);

    rlg.loadStyle("styles/dark/style_dark.rgs");

    var platform: Platform = .init();
    var ball: Ball = .init();

    const items = try generatePointBoxes(rl.mem);
    defer {
        for (items) |item| {
            if (item) |item_fs| {
                item_fs.deinit();
            }
        }
        rl.mem.free(items);
    }

    var is_game_finished = false;

    while (!rl.windowShouldClose()) {
        if (!is_game_finished) {
            _ = ball.collisionUpdateWithRect(&platform.rect);
            is_game_finished = ball.update();
            platform.update();
        }

        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(rl.getColor(@intCast(rlg.getStyle(.default, .{ .default = .background_color }))));

        platform.draw();
        ball.draw();

        if (is_game_finished) {
            rl.drawText("You lost", 300, 250, 50, rl.Color.white);
            if (rl.isKeyPressed(.enter)) {
                break;
            }
        }

        for (0..items.len) |i| {
            if (items[i] != null) {
                if (!is_game_finished and ball.collisionUpdateWithRect(&items[i].?.rect)) {
                    items[i].?.deinit();
                    items[i] = null;
                } else {
                    items[i].?.draw();
                }
            }
        }
    }
}
