//! The hand-maintained table of platform and window-system stand-in types that
//! `vk.xml` declares by name only, supplied here because zvk binds no C headers.
//! It lives beside the generated sources but `zig build generate` only reads it.

pub const Display = opaque {};

pub const VisualID = c_ulong;

pub const Window = c_ulong;

pub const RROutput = c_ulong;

pub const xcb_connection_t = opaque {};

pub const xcb_visualid_t = u32;

pub const xcb_window_t = u32;

pub const wl_display = opaque {};

pub const wl_surface = opaque {};

pub const ubm_device = opaque {};

pub const ubm_surface = opaque {};

pub const IDirectFB = opaque {};

pub const IDirectFBSurface = opaque {};

pub const ANativeWindow = opaque {};

pub const AHardwareBuffer = opaque {};

pub const HINSTANCE = ?*anyopaque;

pub const HWND = ?*anyopaque;

pub const HMONITOR = ?*anyopaque;

pub const HANDLE = ?*anyopaque;

pub const SECURITY_ATTRIBUTES = opaque {};

pub const DWORD = u32;

pub const LPCWSTR = ?[*:0]const u16;

pub const CAMetalLayer = opaque {};

pub const MTLDevice_id = ?*anyopaque;

pub const MTLCommandQueue_id = ?*anyopaque;

pub const MTLBuffer_id = ?*anyopaque;

pub const MTLTexture_id = ?*anyopaque;

pub const MTLSharedEvent_id = ?*anyopaque;

pub const IOSurfaceRef = ?*anyopaque;

pub const zx_handle_t = u32;

pub const GgpStreamDescriptor = u32;

pub const GgpFrameToken = u64;

pub const NvSciSyncAttrList = ?*anyopaque;

pub const NvSciSyncObj = ?*anyopaque;

pub const NvSciSyncFence = opaque {};

pub const NvSciBufAttrList = ?*anyopaque;

pub const NvSciBufObj = ?*anyopaque;

pub const _screen_context = opaque {};

pub const _screen_window = opaque {};

pub const _screen_buffer = opaque {};

pub const OHNativeWindow = opaque {};

pub const OH_NativeBuffer = opaque {};

pub const OHBufferHandle = opaque {};

pub const RemoteAddressNV = ?*anyopaque;

pub const StdVideoH264ProfileIdc = enum(i32) { _ };

pub const StdVideoH264LevelIdc = enum(i32) { _ };

pub const StdVideoH265ProfileIdc = enum(i32) { _ };

pub const StdVideoH265LevelIdc = enum(i32) { _ };

pub const StdVideoVP9Profile = enum(i32) { _ };

pub const StdVideoVP9Level = enum(i32) { _ };

pub const StdVideoAV1Profile = enum(i32) { _ };

pub const StdVideoAV1Level = enum(i32) { _ };

pub const StdVideoH264SequenceParameterSet = opaque {};

pub const StdVideoH264PictureParameterSet = opaque {};

pub const StdVideoDecodeH264PictureInfo = opaque {};

pub const StdVideoDecodeH264ReferenceInfo = opaque {};

pub const StdVideoEncodeH264SliceHeader = opaque {};

pub const StdVideoEncodeH264PictureInfo = opaque {};

pub const StdVideoEncodeH264ReferenceInfo = opaque {};

pub const StdVideoH265VideoParameterSet = opaque {};

pub const StdVideoH265SequenceParameterSet = opaque {};

pub const StdVideoH265PictureParameterSet = opaque {};

pub const StdVideoDecodeH265PictureInfo = opaque {};

pub const StdVideoDecodeH265ReferenceInfo = opaque {};

pub const StdVideoEncodeH265SliceSegmentHeader = opaque {};

pub const StdVideoEncodeH265PictureInfo = opaque {};

pub const StdVideoEncodeH265ReferenceInfo = opaque {};

pub const StdVideoDecodeVP9PictureInfo = opaque {};

pub const StdVideoAV1SequenceHeader = opaque {};

pub const StdVideoDecodeAV1PictureInfo = opaque {};

pub const StdVideoDecodeAV1ReferenceInfo = opaque {};

pub const StdVideoEncodeAV1DecoderModelInfo = opaque {};

pub const StdVideoEncodeAV1OperatingPointInfo = opaque {};

pub const StdVideoEncodeAV1PictureInfo = opaque {};

pub const StdVideoEncodeAV1ReferenceInfo = opaque {};

pub const StdVideoEncodeAV1ExtensionHeader = opaque {};

test "stand-in widths and shapes are what the C headers say" {
    comptime {
        if (@sizeOf(xcb_window_t) != 4) @compileError("xcb_window_t must be 32-bit");
        if (@sizeOf(xcb_visualid_t) != 4) @compileError("xcb_visualid_t must be 32-bit");
        if (@sizeOf(zx_handle_t) != 4) @compileError("zx_handle_t must be 32-bit");
        if (@sizeOf(DWORD) != 4) @compileError("Windows DWORD must be 32-bit (LLP64)");
        if (@sizeOf(GgpStreamDescriptor) != 4) @compileError("GgpStreamDescriptor must be 32-bit");
        if (@sizeOf(GgpFrameToken) != 8) @compileError("GgpFrameToken must be 64-bit");
        if (@sizeOf(Window) != @sizeOf(c_ulong)) @compileError("Xlib Window is an XID (unsigned long)");
        if (@sizeOf(VisualID) != @sizeOf(c_ulong)) @compileError("Xlib VisualID is unsigned long");
        if (@sizeOf(RROutput) != @sizeOf(c_ulong)) @compileError("RROutput is an XID (unsigned long)");

        if (@sizeOf(HANDLE) != @sizeOf(*anyopaque)) @compileError("HANDLE must be pointer-sized");
        if (@sizeOf(HWND) != @sizeOf(*anyopaque)) @compileError("HWND must be pointer-sized");
        if (@sizeOf(MTLDevice_id) != @sizeOf(*anyopaque)) @compileError("MTLDevice_id must be pointer-sized");
        if (@sizeOf(IOSurfaceRef) != @sizeOf(*anyopaque)) @compileError("IOSurfaceRef must be pointer-sized");
        if (@sizeOf(RemoteAddressNV) != @sizeOf(*anyopaque)) @compileError("RemoteAddressNV must be pointer-sized");
        if (@sizeOf(LPCWSTR) != @sizeOf(*anyopaque)) @compileError("LPCWSTR must be pointer-sized");

        if (@sizeOf(StdVideoH264ProfileIdc) != 4) @compileError("StdVideo enums are 32-bit");
        if (@sizeOf(StdVideoAV1Level) != 4) @compileError("StdVideo enums are 32-bit");
    }

    const XlibSurfaceCreateInfoShape = extern struct {
        dpy: ?*Display,
        window: Window,
    };
    const VideoDecodeH264PictureInfoShape = extern struct {
        p_std_picture_info: ?*const StdVideoDecodeH264PictureInfo,
    };
    const Win32SurfaceCreateInfoShape = extern struct {
        hinstance: HINSTANCE,
        hwnd: HWND,
    };
    comptime {
        if (@alignOf(XlibSurfaceCreateInfoShape) == 0) @compileError("unreachable");
        if (@sizeOf(VideoDecodeH264PictureInfoShape) != @sizeOf(*anyopaque)) {
            @compileError("a single StdVideo pointer member is one word");
        }
        if (@sizeOf(Win32SurfaceCreateInfoShape) != 2 * @sizeOf(*anyopaque)) {
            @compileError("HINSTANCE/HWND pair is two words");
        }
    }

    const name: LPCWSTR = std_name: {
        const w: [*:0]const u16 = &[_:0]u16{ 'z', 'v', 'k' };
        break :std_name w;
    };
    if (name.?[3] != 0) unreachable;
}
