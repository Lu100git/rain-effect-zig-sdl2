// src/app.zig
const std = @import("std");
// Import the shared C module
const c = @import("c.zig").c;
const AppError = @import("c.zig").AppError; // If you moved errors there

// public constants, they can be used in main
pub const window_width: i32 = 640;
pub const window_height: i32 = 480;

pub const App = struct {
    window: ?*c.SDL_Window,
    renderer: ?*c.SDL_Renderer,
    width: u32,
    height: u32,

    // create the window and the renderer,
    // handle the errors
    pub fn init() AppError!App {
        if (c.SDL_Init(c.SDL_INIT_VIDEO) != 0) {
            return AppError.SDLInitFailed;
        }

        const window = c.SDL_CreateWindow(
            "Rain effect on Zig and SDL2 By: Lu",
            c.SDL_WINDOWPOS_CENTERED,
            c.SDL_WINDOWPOS_CENTERED,
            window_width,
            window_height,
            c.SDL_WINDOW_SHOWN,
        ) orelse return AppError.WindowCreationFailed;

        const renderer = c.SDL_CreateRenderer(
            window,
            -1,
            c.SDL_RENDERER_ACCELERATED,
        ) orelse return AppError.RendererCreationFailed;

        return App{
            .window = window,
            .renderer = renderer,
            .width = window_width,
            .height = window_height,
        };
    }

    pub fn deinit(self: *App) void {
        if (self.renderer) |r| c.SDL_DestroyRenderer(r);
        if (self.window) |w| c.SDL_DestroyWindow(w);
        c.SDL_Quit();
    }
};
