const rl = @import("raylib");

const PLATFORM_SPEED: f32 = 250.0;

const Platform = @This();

rect: rl.Rectangle,
color: rl.Color,
render_dimensions: rl.Vector2,

pub fn init(render_dimensions: rl.Vector2) Platform {
    var p: Platform = .{
        .rect = .{ .height = 20, .width = 100, .x = 350, .y = 0 },
        .color = rl.Color.red,
        .render_dimensions = render_dimensions,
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

pub fn update(self: *Platform, delta_time: f32) void { 
    if (rl.isWindowResized()) {
        self.calcY();
    }

    if (rl.isKeyDown(.d)) {
        self.rect.x = if (self.rect.x + self.rect.width + (PLATFORM_SPEED * delta_time) > self.render_dimensions.x) self.render_dimensions.x - self.rect.width else self.rect.x + (PLATFORM_SPEED * delta_time);
    }
    if (rl.isKeyDown(.a)) {
        self.rect.x = if (self.rect.x - (PLATFORM_SPEED * delta_time) <= 0) 0 else self.rect.x - (PLATFORM_SPEED * delta_time);
    }
}

pub fn calcY(self: *Platform) void {
    self.rect.y = 0.1 * self.render_dimensions.y;
}
