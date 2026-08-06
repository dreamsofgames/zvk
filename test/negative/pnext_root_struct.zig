//! Negative compile test: a structure with no registry `structextends` is a root
//! structure and must be rejected when placed inside a chain.

const zvk = @import("zvk");

pub fn main() void {
    var base: zvk.raw.PhysicalDeviceFeatures2 = .{ .features = .{} };
    var ext: zvk.raw.BufferCreateInfo = .{
        .size = 0,
        .usage = .{},
        .sharing_mode = .exclusive,
        .queue_family_index_count = 0,
        .p_queue_family_indices = null,
    };
    zvk.util.pnext.chain(&base, .{&ext});
}
