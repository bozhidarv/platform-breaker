const rl = @import("raylib");

const Ball = @This();

center: rl.Vector2,
radius: f32,
color: rl.Color,
speed: rl.Vector2,
render_dimensions: rl.Vector2,

pub fn init(render_dimensions: rl.Vector2) Ball {
    return .{
        .center = .{
            .x = 400,
            .y = 300,
        },
        .speed = .{
            .x = 250,
            .y = 250,
        },
        .radius = 10,
        .color = rl.Color.red,
        .render_dimensions = render_dimensions,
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

pub fn update(self: *Ball, delta_time: f32) bool {
    if (self.center.y + (self.speed.y*delta_time) <= 0) {
        return true;
    }

    if ((self.center.x + (self.speed.x*delta_time) >= self.render_dimensions.x) or (self.center.x + (self.speed.x*delta_time) <= 0)) {
        self.speed.x *= -1;
    }

    if (self.center.y + (self.speed.y*delta_time) >= self.render_dimensions.y) {
        self.speed.y *= -1;
    }

    self.center = self.center.add(self.speed.scale(delta_time));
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
