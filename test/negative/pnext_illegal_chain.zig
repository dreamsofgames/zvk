//! Negative compile test: chaining a structure onto a base that its registry
//! `structextends` does not name must be rejected at comptime.

const zvk = @import("zvk");

pub fn main() void {
    var base: zvk.raw.BufferCreateInfo = .{
        .size = 0,
        .usage = .{},
        .sharing_mode = .exclusive,
        .queue_family_index_count = 0,
        .p_queue_family_indices = null,
    };
    var ext: zvk.raw.PhysicalDeviceVulkan13Features = .{};
    zvk.util.pnext.chain(&base, .{&ext});
}
