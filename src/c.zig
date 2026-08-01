// src/c.zig
const std = @import("std");
// Import SDL2 headers here
pub const c = @cImport({
    @cInclude("SDL2/SDL.h");
    // Add other includes like SDL_image if needed later
});

// You can also define common errors here if you want
pub const AppError = error{
    SDLInitFailed,
    WindowCreationFailed,
    RendererCreationFailed,
};
