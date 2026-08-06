//! Vulkan C name to Zig name conversion: the mechanical, exception-free rules
//! for types, commands, fields, parameters, enum values, and flag bits.

const std = @import("std");
const mem = std.mem;
const ascii = std.ascii;
const Allocator = mem.Allocator;

pub const Tags = struct {
    list: []const []const u8,

    pub fn matchSuffix(self: Tags, name: []const u8) ?[]const u8 {
        var best: ?[]const u8 = null;
        for (self.list) |tag| {
            if (tag.len == 0 or tag.len >= name.len) continue;
            if (!mem.endsWith(u8, name, tag)) continue;
            if (best == null or tag.len > best.?.len) best = tag;
        }
        return best;
    }
};

pub fn typeName(c_name: []const u8) []const u8 {
    if (mem.startsWith(u8, c_name, "Vk")) return c_name[2..];
    return c_name;
}

pub fn commandName(gpa: Allocator, c_name: []const u8) ![]u8 {
    const stripped = if (mem.startsWith(u8, c_name, "vk")) c_name[2..] else c_name;
    const out = try gpa.dupe(u8, stripped);
    if (out.len > 0) out[0] = ascii.toLower(out[0]);
    return out;
}

pub fn pfnName(c_name: []const u8) []const u8 {
    if (mem.startsWith(u8, c_name, "vk")) return c_name[2..];
    return c_name;
}

pub fn funcPointerName(gpa: Allocator, c_name: []const u8) ![]u8 {
    const body = if (mem.startsWith(u8, c_name, "PFN_vk"))
        c_name[6..]
    else if (mem.startsWith(u8, c_name, "PFN_"))
        c_name[4..]
    else
        c_name;
    return std.fmt.allocPrint(gpa, "Pfn{s}", .{body});
}

pub fn constantName(c_name: []const u8) []const u8 {
    if (mem.startsWith(u8, c_name, "VK_")) return c_name[3..];
    return c_name;
}

pub fn fieldName(gpa: Allocator, c_name: []const u8) ![]u8 {
    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(gpa);
    try writeSnake(gpa, &out, c_name, .{});
    return out.toOwnedSlice(gpa);
}

pub fn paramName(gpa: Allocator, c_name: []const u8) ![]u8 {
    var name = c_name;
    if (name.len >= 3 and name[0] == 'p' and name[1] == 'p' and ascii.isUpper(name[2])) {
        name = name[2..];
    } else if (name.len >= 2 and name[0] == 'p' and ascii.isUpper(name[1])) {
        name = name[1..];
    }
    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(gpa);
    try writeSnake(gpa, &out, name, .{});
    return out.toOwnedSlice(gpa);
}

pub fn enumValueName(
    gpa: Allocator,
    tags: Tags,
    type_c_name: []const u8,
    value_c_name: []const u8,
    is_bitmask: bool,
) ![]u8 {
    var prefix: std.ArrayList(u8) = .empty;
    defer prefix.deinit(gpa);
    try derivePrefix(gpa, tags, type_c_name, &prefix);

    var rest = value_c_name;
    if (prefix.items.len > 0 and mem.startsWith(u8, value_c_name, prefix.items)) {
        rest = value_c_name[prefix.items.len..];
    } else if (mem.startsWith(u8, value_c_name, "VK_")) {
        rest = value_c_name["VK_".len..];
    }

    var head = rest;
    var tail: []const u8 = "";
    if (tags.matchSuffix(rest)) |tag| {
        if (rest.len > tag.len and rest[rest.len - tag.len - 1] == '_') {
            head = rest[0 .. rest.len - tag.len - 1];
            tail = rest[rest.len - tag.len - 1 ..];
        }
    }

    if (is_bitmask) {
        if (mem.endsWith(u8, head, "_BIT")) {
            head = head[0 .. head.len - "_BIT".len];
        } else if (mem.eql(u8, head, "BIT")) {
            head = "";
        }
    }

    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(gpa);
    try out.ensureTotalCapacity(gpa, head.len + tail.len);
    for (head) |c| out.appendAssumeCapacity(ascii.toLower(c));
    for (tail) |c| out.appendAssumeCapacity(ascii.toLower(c));
    if (out.items.len > 0 and out.items[0] == '_') _ = out.orderedRemove(0);
    return out.toOwnedSlice(gpa);
}

pub fn errorName(gpa: Allocator, tags: Tags, code: []const u8) ![]u8 {
    var rest = code;
    if (mem.startsWith(u8, rest, "VK_ERROR_")) {
        rest = rest["VK_ERROR_".len..];
    } else if (mem.startsWith(u8, rest, "VK_")) {
        rest = rest["VK_".len..];
    }

    var out: std.ArrayList(u8) = .empty;
    var it = mem.splitScalar(u8, rest, '_');
    while (it.next()) |seg| {
        if (seg.len == 0) continue;
        var is_tag = false;
        for (tags.list) |t| {
            if (mem.eql(u8, t, seg)) {
                is_tag = true;
                break;
            }
        }
        if (is_tag) {
            try out.appendSlice(gpa, seg);
        } else {
            try out.append(gpa, ascii.toUpper(seg[0]));
            for (seg[1..]) |c| try out.append(gpa, ascii.toLower(c));
        }
    }
    return out.toOwnedSlice(gpa);
}

pub fn escapeIdent(gpa: Allocator, name: []const u8) ![]u8 {
    if (needsEscape(name)) return std.fmt.allocPrint(gpa, "@\"{s}\"", .{name});
    return gpa.dupe(u8, name);
}

const keywords = std.StaticStringMap(void).initComptime(.{
    .{"addrspace"},   .{"align"},   .{"allowzero"},   .{"and"},
    .{"anyframe"},    .{"anytype"}, .{"asm"},         .{"break"},
    .{"callconv"},    .{"catch"},   .{"comptime"},    .{"const"},
    .{"continue"},    .{"defer"},   .{"else"},        .{"enum"},
    .{"errdefer"},    .{"error"},   .{"export"},      .{"extern"},
    .{"fn"},          .{"for"},     .{"if"},          .{"inline"},
    .{"linksection"}, .{"noalias"}, .{"noinline"},    .{"nosuspend"},
    .{"opaque"},      .{"or"},      .{"orelse"},      .{"packed"},
    .{"pub"},         .{"resume"},  .{"return"},      .{"struct"},
    .{"suspend"},     .{"switch"},  .{"test"},        .{"threadlocal"},
    .{"try"},         .{"union"},   .{"unreachable"}, .{"var"},
    .{"volatile"},    .{"while"},
});

fn needsEscape(name: []const u8) bool {
    if (name.len == 0) return true;
    if (ascii.isDigit(name[0])) return true;
    for (name) |c| switch (c) {
        'a'...'z', 'A'...'Z', '0'...'9', '_' => {},
        else => return true,
    };
    if (keywords.has(name)) return true;
    if (std.zig.isPrimitive(name)) return true;
    return false;
}

const SnakeOptions = struct {
    upper: bool = false,
    split_trailing_digits: bool = false,
};

fn writeSnake(gpa: Allocator, out: *std.ArrayList(u8), name: []const u8, opts: SnakeOptions) !void {
    for (name, 0..) |c, i| {
        const prev: ?u8 = if (i > 0) name[i - 1] else null;
        const next: ?u8 = if (i + 1 < name.len) name[i + 1] else null;

        var boundary = false;
        if (prev) |p| {
            if (ascii.isUpper(c)) {
                boundary = if (ascii.isLower(p))
                    true
                else
                    next != null and ascii.isLower(next.?);
            } else if (opts.split_trailing_digits and ascii.isDigit(c) and !ascii.isDigit(p)) {
                boundary = allDigits(name[i..]);
            }
        }

        if (boundary) try out.append(gpa, '_');
        try out.append(gpa, if (opts.upper) ascii.toUpper(c) else ascii.toLower(c));
    }
}

fn allDigits(s: []const u8) bool {
    for (s) |c| if (!ascii.isDigit(c)) return false;
    return s.len > 0;
}

fn derivePrefix(gpa: Allocator, tags: Tags, type_c_name: []const u8, out: *std.ArrayList(u8)) !void {
    var t = type_c_name;
    if (tags.matchSuffix(t)) |tag| t = t[0 .. t.len - tag.len];

    try writeSnake(gpa, out, t, .{ .upper = true, .split_trailing_digits = true });

    for ([_][]const u8{ "_FLAG_BITS", "_FLAGS" }) |marker| {
        if (mem.lastIndexOf(u8, out.items, marker)) |at| {
            const tail_len = out.items.len - (at + marker.len);
            mem.copyForwards(u8, out.items[at..], out.items[at + marker.len ..]);
            out.shrinkRetainingCapacity(at + tail_len);
            break;
        }
    }

    if (out.items.len > 0 and out.items[out.items.len - 1] != '_') try out.append(gpa, '_');
}

const testing = std.testing;

const test_tags: Tags = .{ .list = &.{
    "KHR",     "EXT", "NV",  "NVX",    "AMD",     "AMDX",   "INTEL", "IMG",
    "QCOM",    "ARM", "SEC", "MSFT",   "MESA",    "GOOGLE", "VALVE", "HUAWEI",
    "FUCHSIA", "GGP", "QNX", "LUNARG", "ANDROID",
} };

test "keyword table matches the compiler's" {
    for (keywords.keys()) |kw| try testing.expect(std.zig.Token.getKeyword(kw) != null);
    var n: usize = 0;
    for (std.zig.Token.keywords.keys()) |kw| {
        try testing.expect(keywords.has(kw));
        n += 1;
    }
    try testing.expectEqual(n, keywords.keys().len);
}

test "Tags.matchSuffix" {
    try testing.expectEqualStrings("KHR", test_tags.matchSuffix("VkGeometryFlagBitsKHR").?);
    try testing.expectEqualStrings("KHR", test_tags.matchSuffix("VK_IMAGE_LAYOUT_PRESENT_SRC_KHR").?);
    try testing.expectEqualStrings("NV", test_tags.matchSuffix("VK_IMAGE_USAGE_SHADING_RATE_IMAGE_BIT_NV").?);
    try testing.expectEqualStrings("AMDX", test_tags.matchSuffix("VkExecutionGraphPipelineCreateInfoAMDX").?);
    try testing.expect(test_tags.matchSuffix("VkImageLayout") == null);
    try testing.expect(test_tags.matchSuffix("VK_IMAGE_LAYOUT_GENERAL") == null);
}

test "typeName" {
    try testing.expectEqualStrings("ImageCreateInfo", typeName("VkImageCreateInfo"));
    try testing.expectEqualStrings("Result", typeName("VkResult"));
    try testing.expectEqualStrings("PhysicalDeviceFeatures2KHR", typeName("VkPhysicalDeviceFeatures2KHR"));
    try testing.expectEqualStrings("PFN_vkAllocationFunction", typeName("PFN_vkAllocationFunction"));
}

fn expectCommand(expected: []const u8, c_name: []const u8) !void {
    const got = try commandName(testing.allocator, c_name);
    defer testing.allocator.free(got);
    try testing.expectEqualStrings(expected, got);
}

test "commandName" {
    try expectCommand("createInstance", "vkCreateInstance");
    try expectCommand("cmdDraw", "vkCmdDraw");
    try expectCommand("cmdDrawIndexed", "vkCmdDrawIndexed");
    try expectCommand("getPhysicalDeviceFeatures2KHR", "vkGetPhysicalDeviceFeatures2KHR");
    try expectCommand("enumerateInstanceExtensionProperties", "vkEnumerateInstanceExtensionProperties");
}

fn expectField(expected: []const u8, c_name: []const u8) !void {
    const got = try fieldName(testing.allocator, c_name);
    defer testing.allocator.free(got);
    try testing.expectEqualStrings(expected, got);
}

test "fieldName" {
    try expectField("s_type", "sType");
    try expectField("p_next", "pNext");
    try expectField("p_queue_family_indices", "pQueueFamilyIndices");
    try expectField("max_image_array_layers", "maxImageArrayLayers");
    try expectField("api_version", "apiVersion");
    try expectField("x", "x");
    try expectField(
        "max_descriptor_set_update_after_bind_uniform_buffers_dynamic",
        "maxDescriptorSetUpdateAfterBindUniformBuffersDynamic",
    );
    try expectField("shading_rate_image", "shadingRateImage");
    try expectField("max_multiview_view_count", "maxMultiviewViewCount");
    try expectField("flags", "flags");
}

test "fieldName digit policy: a digit run stays glued to the word before it" {
    try expectField("pipeline_statistics2", "pipelineStatistics2");
    try expectField("shader_int64", "shaderInt64");
    try expectField("shader_shared_float64_atomic_add", "shaderSharedFloat64AtomicAdd");
    try expectField("sparse_residency2_samples", "sparseResidency2Samples");
    try expectField("max_image_dimension2d", "maxImageDimension2D");
    try expectField("residency_standard2d_block_shape", "residencyStandard2DBlockShape");
}

test "fieldName acronyms" {
    try expectField("device_uuid", "deviceUUID");
    try expectField("device_luid", "deviceLUID");
    try expectField("pfn_user_callback", "pfnUserCallback");
    try expectField("src_access_mask", "srcAccessMask");
}

fn expectParam(expected: []const u8, c_name: []const u8) !void {
    const got = try paramName(testing.allocator, c_name);
    defer testing.allocator.free(got);
    try testing.expectEqualStrings(expected, got);
}

test "paramName" {
    try expectParam("viewports", "pViewports");
    try expectParam("data", "ppData");
    try expectParam("next", "pNext");
    try expectParam("viewport_count", "viewportCount");
    try expectParam("create_info", "pCreateInfo");
    try expectParam("command_buffers", "pCommandBuffers");
}

test "paramName leaves a non-Hungarian leading p alone" {
    try expectParam("primitive_count", "primitiveCount");
    try expectParam("present", "present");
    try expectParam("pfn_user_callback", "pfnUserCallback");
    try expectParam("p", "p");
}

fn expectEnum(expected: []const u8, type_c_name: []const u8, value_c_name: []const u8, is_bitmask: bool) !void {
    const got = try enumValueName(testing.allocator, test_tags, type_c_name, value_c_name, is_bitmask);
    defer testing.allocator.free(got);
    try testing.expectEqualStrings(expected, got);
}

test "enumValueName: plain enums" {
    try expectEnum("general", "VkImageLayout", "VK_IMAGE_LAYOUT_GENERAL", false);
    try expectEnum("present_src_khr", "VkImageLayout", "VK_IMAGE_LAYOUT_PRESENT_SRC_KHR", false);
    try expectEnum(
        "depth_read_only_optimal",
        "VkImageLayout",
        "VK_IMAGE_LAYOUT_DEPTH_READ_ONLY_OPTIMAL",
        false,
    );
    try expectEnum(
        "depth_read_only_optimal_khr",
        "VkImageLayout",
        "VK_IMAGE_LAYOUT_DEPTH_READ_ONLY_OPTIMAL_KHR",
        false,
    );
    try expectEnum("r8g8b8a8_unorm", "VkFormat", "VK_FORMAT_R8G8B8A8_UNORM", false);
    try expectEnum("1d", "VkImageType", "VK_IMAGE_TYPE_1D", false);
    try expectEnum("application_info", "VkStructureType", "VK_STRUCTURE_TYPE_APPLICATION_INFO", false);
}

test "enumValueName: bitmasks drop the _BIT infix" {
    try expectEnum("sampled", "VkImageUsageFlagBits", "VK_IMAGE_USAGE_SAMPLED_BIT", true);
    try expectEnum(
        "shading_rate_image_nv",
        "VkImageUsageFlagBits",
        "VK_IMAGE_USAGE_SHADING_RATE_IMAGE_BIT_NV",
        true,
    );
    try expectEnum("opaque_khr", "VkGeometryFlagBitsKHR", "VK_GEOMETRY_OPAQUE_BIT_KHR", true);
    try expectEnum("1", "VkSampleCountFlagBits", "VK_SAMPLE_COUNT_1_BIT", true);
    try expectEnum("16", "VkSampleCountFlagBits", "VK_SAMPLE_COUNT_16_BIT", true);
    try expectEnum("color_attachment", "VkImageUsageFlagBits", "VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT", true);
    try expectEnum("shader_sampled_read", "VkAccessFlagBits2", "VK_ACCESS_2_SHADER_SAMPLED_READ_BIT", true);
    try expectEnum("none", "VkPipelineStageFlagBits2", "VK_PIPELINE_STAGE_2_NONE", true);
    try expectEnum(
        "top_of_pipe",
        "VkPipelineStageFlagBits2",
        "VK_PIPELINE_STAGE_2_TOP_OF_PIPE_BIT",
        true,
    );
    try expectEnum(
        "hrd_compliant_khr",
        "VkVideoEncodeH264CapabilityFlagBitsKHR",
        "VK_VIDEO_ENCODE_H264_CAPABILITY_HRD_COMPLIANT_BIT_KHR",
        true,
    );
}

test "enumValueName: falls back to stripping VK_ when the derived prefix does not match" {
    try expectEnum("success", "VkResult", "VK_SUCCESS", false);
    try expectEnum("error_out_of_host_memory", "VkResult", "VK_ERROR_OUT_OF_HOST_MEMORY", false);
    try expectEnum("suboptimal_khr", "VkResult", "VK_SUBOPTIMAL_KHR", false);
}

fn expectEscaped(expected: []const u8, name: []const u8) !void {
    const got = try escapeIdent(testing.allocator, name);
    defer testing.allocator.free(got);
    try testing.expectEqualStrings(expected, got);
}

test "escapeIdent" {
    try expectEscaped("@\"1\"", "1");
    try expectEscaped("@\"type\"", "type");
    try expectEscaped("@\"opaque\"", "opaque");
    try expectEscaped("@\"error\"", "error");
    try expectEscaped("@\"align\"", "align");
    try expectEscaped("@\"1d\"", "1d");
    try expectEscaped("@\"\"", "");
    try expectEscaped("sampled", "sampled");
    try expectEscaped("present_src_khr", "present_src_khr");
    try expectEscaped("shading_rate_image_nv", "shading_rate_image_nv");
    try expectEscaped("p_next", "p_next");
    try expectEscaped("opaque_khr", "opaque_khr");
}

test "enumValueName composed with escapeIdent" {
    const raw = try enumValueName(
        testing.allocator,
        test_tags,
        "VkSampleCountFlagBits",
        "VK_SAMPLE_COUNT_1_BIT",
        true,
    );
    defer testing.allocator.free(raw);
    const escaped = try escapeIdent(testing.allocator, raw);
    defer testing.allocator.free(escaped);
    try testing.expectEqualStrings("@\"1\"", escaped);
}
