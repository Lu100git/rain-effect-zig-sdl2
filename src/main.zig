const std = @import("std");
// this module calls SDL.h from the C library
const c = @import("c.zig").c;

// we will handle SDL2 init prosscess with this App module
const app_module = @import("app.zig");
const App = app_module.App;

// single droplet, contains an X and a Y
const Drop = struct {
    x: i32,
    y: i32,
};

// some SDL functions return int values
// this will handle those uncheck values,
// and makes the code cleaner by getting rid of _ =
fn enforce(ret: c_int) void {
    if (ret != 0) {
        std.log.err("SDL Error: {s}", .{c.SDL_GetError()});
        unreachable;
    }
}

pub fn main(init: std.process.Init) !void {
    // Initialize SDL2
    var app = try App.init();
    defer app.deinit();

    // get the width and height, height needs to be u32
    // so it can be implemented with uintLessThan
    const WINDOW_WIDTH = app_module.window_width;
    const WINDOW_HEIGHT = app.height;

    // implement radom
    const io = init.io;
    const rng_impl: std.Random.IoSource = .{ .io = io };
    const random = rng_impl.interface();

    // calculate how many drops we can fit accross the screen
    // we divide by 2, since each drop will be 2 pixels width
    const count = @divTrunc(WINDOW_WIDTH, 2);

    // create an array of drops, each drop has an X and a Y
    // and randomize the Y value of each drop before we update the coordinates
    var drops: [count]Drop = undefined;
    for (0..count) |i| {
        const x: i32 = @intCast(i * 4);
        const y: i32 = @intCast(random.uintLessThan(u32, WINDOW_HEIGHT));
        drops[i] = Drop{ .x = x, .y = y };
    }

    // create an SDL rect "object" for rendering
    var rectangle = c.SDL_Rect{ .x = 0, .y = 0, .w = 2, .h = 20 };
    var x_pos: i32 = rectangle.x;
    var y_pos: i32 = rectangle.y;

    // drops will fall at this speed
    const velocity_y: i32 = 4;

    // main loop
    var is_running = true;
    while (is_running) {
        // get the SDL events, what happens if user clics the [X] or if ESC is pressed
        var event: c.SDL_Event = undefined;
        while (c.SDL_PollEvent(&event) != 0) {
            if (event.type == c.SDL_QUIT) is_running = false;
            if (event.type == c.SDL_KEYDOWN and event.key.keysym.sym == c.SDLK_ESCAPE) is_running = false;
        }

        // update the Y coordinate of each drop
        // and when it reaches the bottom, bring it back up
        for (0..drops.len) |i| {
            drops[i].y += velocity_y;
            if (drops[i].y > WINDOW_HEIGHT) {
                drops[i].y = random.intRangeAtMost(i32, -40, -20);
            }
        }

        // ### RENDER ####################################################
        enforce(c.SDL_SetRenderDrawColor(app.renderer, 0, 0, 0, 255));
        enforce(c.SDL_RenderClear(app.renderer));

        // place the SDL rect at each drop coordinate
        // before the render buffer swaps
        for (&drops) |single_drop| {
            x_pos = single_drop.x;
            y_pos = single_drop.y;
            rectangle.x = x_pos;
            rectangle.y = y_pos;
            enforce(c.SDL_SetRenderDrawColor(app.renderer, 0, 255, 255, 255));
            enforce(c.SDL_RenderFillRect(app.renderer, &rectangle));
        }

        c.SDL_RenderPresent(app.renderer);
        c.SDL_Delay(10);
        // #############################################################
    }
}
