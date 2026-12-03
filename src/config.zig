const std = @import("std");

pub const Config = struct {
    /// Path to config directory
    path: []const u8,
    allocator: std.mem.Allocator,
    io: std.Io,

    /// Opens custom directory, loads file and parse to custom type
    pub fn loadJsonConfigWithType(self: Config, dir: std.Io.Dir, file_name: []const u8, comptime t: anytype) !t {
        const file = try dir.openFile(self.io, file_name, .{});
        defer file.close(self.io);
        var read_buffer: [4096]u8 = undefined;
        var fr = file.reader(self.io, &read_buffer);
        const reader = &fr.interface;

        var json_reader = std.json.Reader.init(self.allocator, reader);

        const parsed = try std.json.parseFromTokenSource(
            t,
            self.allocator,
            &json_reader,
            .{},
        );
        return parsed.value;
    }

    /// Loads config directory and parse json file to type
    pub fn unwrapConfig(self: Config, file_name: []const u8, comptime t: anytype) !t {
        const _d = try std.Io.Dir.cwd().openDir(self.io, self.path, .{});
        return self.loadJsonConfigWithType(_d, file_name, t);
    }

    pub fn listFiles(dir: std.Io.Dir) !std.Io.Dir.Iterator {
        return dir.iterate();
    }
};

test "unwrap_config" {
    const allocator = std.testing.allocator;
    const io = std.testing.io;
    var writer: std.Io.Writer.Allocating = .init(allocator);
    defer writer.deinit();

    const User = struct {
        name: []const u8 = "",
        lastname: []const u8 = "",
    };

    const message = struct {
        user: User,
    };

    const expected = message{ .user = User{ .name = "abcdefg", .lastname = "abcdefg" } };

    var config = Config{
        .path = "./tests/",
        .io = io,
        .allocator = allocator,
    };

    try std.json.Stringify.value(expected, .{}, &writer.writer);
    std.log.err("{s}", .{writer.written()});

    const result: message = try config.unwrapConfig("test.json", message);

    try std.testing.expectEqualStrings(expected.user.lastname, result.user.lastname);
}
