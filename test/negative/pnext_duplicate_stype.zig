//! Negative compile test: two structures with the same sType in a single chain
//! must be rejected at comptime.

const zvk = @import("zvk");

pub fn main() void {
    var base: zvk.raw.PhysicalDeviceFeatures2 = .{ .features = .{} };
    var a: zvk.raw.PhysicalDeviceVulkan13Features = .{};
    var b: zvk.raw.PhysicalDeviceVulkan13Features = .{};
    zvk.util.pnext.chain(&base, .{ &a, &b });
}
