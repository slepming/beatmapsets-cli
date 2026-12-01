const std = @import("std");

pub const Config = struct {
    /// Path to config directory
    path: std.Io.Dir.path,
    allocator: std.mem.Allocator,
    io: std.Io,
    read_buffer_len: u64 = 1024,
    comptime options_type: type = undefined,

    /// Opens directory, loads file and parse to `options_type`
    fn loadJsonConfig(self: Config, dir: std.Io.Dir, file_name: []const u8) !self.options_type {
        var read_buffer: [self.read_buffer_len]u8 = undefined;
        const file = try dir.openFile(self.io, file_name, .{});
        const fr = file.reader(self.io, &read_buffer);
        var reader = &fr.interface;

        var buffer: [self.read_buffer_len]u8 = undefined;
        _ = try reader.readSliceAll(&buffer);
        return std.json.parseFromSlice(
            self.options_type,
            self.allocator,
            &buffer,
            .{},
        );
    }

    /// Opens custom directory, loads file and parse to custom type
    pub fn loadJsonConfigWithType(self: Config, dir: std.Io.Dir, file_name: []const u8, comptime t: anytype) !t {
        var read_buffer: [self.read_buffer_len]u8 = undefined;
        const file = try dir.openFile(self.io, file_name, .{});
        const fr = file.reader(self.io, &read_buffer);
        var reader = &fr.interface;

        var buffer: [self.read_buffer_len]u8 = undefined;
        _ = try reader.readSliceAll(&buffer);
        return std.json.parseFromSlice(
            t,
            self.allocator,
            &buffer,
            .{},
        );
    }

    /// Loads config directory and parse json file to `options_type`
    pub fn unwrapConfig(self: Config, file_name: []const u8) !self.options_type {
        const _d = std.Io.Dir.cwd().openDir(self.io, ".", .{});
        return self.loadJsonConfig(_d, file_name);
    }

    /// Loads config directory and parse json file to custom type
    pub fn unwrapConfigWithType(self: Config, file_name: []const u8, comptime t: anytype) !t {
        const _d = std.Io.Dir.cwd().openDir(self.io, ".", .{});
        return self.loadJsonConfigWithType(_d, file_name, t);
    }

    pub fn listFiles(dir: std.Io.Dir) !std.Io.Dir.Iterator {
        return dir.iterate();
    }
};
