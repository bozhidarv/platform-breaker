const std = @import("std");
const rl = @import("raylib");

const Platform = @import("platform.zig");
const Ball = @import("ball.zig");
const PointBox = @import("pointBox.zig");
const Game = @import("game.zig");

pub fn main() anyerror!void {
    const render_width: i32 = 848;
    const render_height: i32 = 800;

    rl.setConfigFlags(.{ .window_resizable = true, .vsync_hint = true });
    rl.initWindow(render_width, render_height, "Platform breaker");
    defer rl.closeWindow();

    const render_target = try rl.loadRenderTexture(render_width, render_height);
    defer rl.unloadRenderTexture(render_target);

    rl.setTextureFilter(render_target.texture, .bilinear);

    rl.setTargetFPS(60);

    var game: Game = try .init(rl.mem, .{ .x = @floatFromInt(render_width), .y = @floatFromInt(render_height) }, @constCast(&render_target));
    defer game.deinit();

    var frame_time_to_update: f32 = 0;

    while (!rl.windowShouldClose() and !game.shouldQuit()) {
        if (game.shouldRestart()) {
            game.deinit();
            game = try .init(rl.mem, .{ .x = @floatFromInt(render_width), .y = @floatFromInt(render_height) }, @constCast(&render_target));
        }

        frame_time_to_update += rl.getFrameTime();
        game.update(frame_time_to_update);
        frame_time_to_update = 0;

        game.drawInRenderTarget();

        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(rl.Color.black);

        try game.draw();

        rl.drawFPS(0, 0);
    }
}
