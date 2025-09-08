const std = @import("std");
const rl = @import("raylib");

const Platform = @import("platform.zig");
const Ball = @import("ball.zig");
const PointBox = @import("pointBox.zig");

const Game = @This();

const PauseState = enum {
    PAUSED,
    WON,
    LOST,
    RUNNING,
    QUIT,
    RESTART,

    pub fn isPaused(self: *const PauseState) bool {
        return self.* == .WON or self.* == .LOST or self.* == .PAUSED;
    }
};

// user: []u8,
points: u6,
render_rect: rl.Rectangle,
alloc: std.mem.Allocator,
game_state: PauseState,
point_boxes: []?*PointBox,
platform: Platform,
ball: Ball,
render_texture: *rl.RenderTexture2D,
scale: f32,

fn generatePointBoxes(alloc: std.mem.Allocator, render_v: rl.Vector2) ![]?*PointBox {
    var curr_x: f32 = 0;
    var curr_y: f32 = render_v.y;

    var items: []?*PointBox = try alloc.alloc(?*PointBox, 55);
    for (0..55) |i| {
        items[i] = try PointBox.construct(alloc, curr_x, curr_y);
        curr_x += 77;
        if (curr_x + 77 >= render_v.x) {
            curr_y -= 22;
            curr_x = 0;
        }
    }
    return items;
}

pub fn init(alloc: std.mem.Allocator, render_dim: rl.Vector2, render_texture: *rl.RenderTexture2D) !Game {
    return .{
        .render_rect = .{
            .x = -1,
            .y = -1,
            .width = render_dim.x,
            .height = render_dim.y,
        },
        .points = 0,
        .alloc = alloc,
        .game_state = .RUNNING,
        .point_boxes = try generatePointBoxes(alloc, render_dim),
        .platform = .init(render_dim),
        .ball = .init(render_dim),
        .render_texture = render_texture,
        .scale = 0,
    };
}

fn recalculateRenderFrame(self: *Game) void {
    self.scale = @min(
        @as(f32, @floatFromInt(rl.getScreenWidth())) / self.render_rect.width,
        @as(f32, @floatFromInt(rl.getRenderHeight())) / self.render_rect.height,
    );
    self.render_rect.x = (@as(f32, @floatFromInt(rl.getScreenWidth())) - self.render_rect.width * self.scale) * 0.5;
    self.render_rect.y = (@as(f32, @floatFromInt(rl.getRenderHeight())) - self.render_rect.height * self.scale) * 0.5;
}

pub fn update(self: *Game, delta_time: f32) void {
    if (rl.isWindowResized() or self.render_rect.x == -1) {
        self.recalculateRenderFrame();
    }

    if (self.game_state.isPaused()) {
        if (rl.isKeyPressed(.enter)) {
            self.game_state = if (self.game_state == .PAUSED) .RUNNING else .QUIT;
        }
        if (self.game_state != .PAUSED and rl.isKeyPressed(.r)) {
            self.game_state = .RESTART;
        }
        return;
    }

    if (rl.isKeyPressed(.p)) {
        self.game_state = .PAUSED;
        return;
    }

    _ = self.ball.collisionUpdateWithRect(&self.platform.rect);
    if (self.ball.update(delta_time)) {
        self.game_state = .LOST;
    }

    self.platform.update(delta_time);

    var has_point_boxes = false;
    for (0..self.point_boxes.len) |i| {
        if (self.point_boxes[i] != null) {
            if (self.ball.collisionUpdateWithRect(&self.point_boxes[i].?.rect)) {
                self.point_boxes[i].?.deinit();
                self.point_boxes[i] = null;
            }
            has_point_boxes = true;
        }
    }

    if (!has_point_boxes) {
        self.game_state = .WON;
    }
}

pub fn shouldQuit(self: *const Game) bool {
    return self.game_state == .QUIT;
}

pub fn shouldRestart(self: *const Game) bool {
    return self.game_state == .RESTART;
}

pub fn drawInRenderTarget(self: *const Game) void {
    if (self.game_state.isPaused()) {
        return;
    }

    rl.beginTextureMode(self.render_texture.*);
    defer rl.endTextureMode();

    rl.clearBackground(rl.getColor(0x3c3c3cff));
    self.platform.draw();
    self.ball.draw();

    for (0..self.point_boxes.len) |i| {
        if (self.point_boxes[i] != null) {
            self.point_boxes[i].?.draw();
        }
    }
}

fn drawText(self: *const Game) !void {
    const text: [:0]const u8 = switch (self.game_state) {
        .LOST => "You lost",
        .WON => "You won",
        .PAUSED => "Pause",
        else => unreachable,
    };

    const font_size: i32 = @intFromFloat(50 * self.scale);
    const font = try rl.getFontDefault();
    const text_size = rl.measureTextEx(font, text, @floatFromInt(font_size), @floatFromInt(@divTrunc(@max(font_size, 10), 10)));
    rl.drawText(
        text,
        @as(i32, @intFromFloat(self.render_rect.x)) + @as(i32, @intFromFloat(@as(f32, @floatFromInt(@divTrunc(self.render_texture.texture.width, 2))) * self.scale)) - @divTrunc(@as(i32, @intFromFloat(text_size.x)), 2),
        @as(i32, @intFromFloat(self.render_rect.y)) + @as(i32, @intFromFloat(@as(f32, @floatFromInt(@divTrunc(self.render_texture.texture.height, 2))) * self.scale)) - @divTrunc(@as(i32, @intFromFloat(text_size.y)), 2),
        font_size,
        rl.Color.white,
    );
}

pub fn draw(self: *const Game) !void {
    rl.drawTexturePro(self.render_texture.texture, .{
        .width = @floatFromInt(self.render_texture.texture.width),
        .height = @floatFromInt(self.render_texture.texture.height),
        .x = 0,
        .y = 0,
    }, .{
        .x = self.render_rect.x,
        .y = self.render_rect.y,
        .width = self.render_rect.width * self.scale,
        .height = self.render_rect.height * self.scale,
    }, .{ .x = 0, .y = 0 }, 0, rl.Color.white);

    if (self.game_state.isPaused()) {
        try self.drawText();
    }
}

pub fn run() bool {
    return false;
}

pub fn deinit(self: *Game) void {
    for (self.point_boxes) |point_box| {
        if (point_box != null) {
            point_box.?.deinit();
        }
    }
    self.alloc.free(self.point_boxes);
}
