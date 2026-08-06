//! Layer 1 of zvk: the idiomatic Vulkan wrappers — one method per command
//! on a proxy type, with error unions, slices, and optionals over Layer 0,
//! generated from `vk.xml` 1.4.358 on 2026-08-05. Regenerate with
//! `zig build generate` rather than editing this file.

const std = @import("std");
const Allocator = std.mem.Allocator;
const raw = @import("raw.zig");
const platform = @import("platform.zig");
const features = @import("features.zig");

pub const Config = features.Config;

inline fn tbl(dispatch: anytype) @TypeOf(&dispatch.table) {
    return &dispatch.table;
}

fn assertSelected(comptime T: type, comptime field: []const u8, comptime c_name: []const u8) void {
    if (!@hasField(T, field)) @compileError(
        "zvk: " ++ c_name ++ " is not in this Config's dispatch table — " ++
            "add the extension that provides it to `Config.extensions`, or raise `Config.api_version`",
    );
}

pub const Error = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_LAYER_NOT_PRESENT`
    LayerNotPresent,
    /// `VK_ERROR_EXTENSION_NOT_PRESENT`
    ExtensionNotPresent,
    /// `VK_ERROR_FEATURE_NOT_PRESENT`
    FeatureNotPresent,
    /// `VK_ERROR_INCOMPATIBLE_DRIVER`
    IncompatibleDriver,
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_FRAGMENTED_POOL`
    FragmentedPool,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    /// `VK_ERROR_OUT_OF_POOL_MEMORY`
    OutOfPoolMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_FRAGMENTATION`
    Fragmentation,
    /// `VK_ERROR_NOT_PERMITTED`
    NotPermitted,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_INCOMPATIBLE_DISPLAY_KHR`
    IncompatibleDisplayKHR,
    /// `VK_ERROR_INVALID_SHADER_NV`
    InvalidShaderNV,
    /// `VK_ERROR_IMAGE_USAGE_NOT_SUPPORTED_KHR`
    ImageUsageNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PICTURE_LAYOUT_NOT_SUPPORTED_KHR`
    VideoPictureLayoutNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_OPERATION_NOT_SUPPORTED_KHR`
    VideoProfileOperationNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_FORMAT_NOT_SUPPORTED_KHR`
    VideoProfileFormatNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_CODEC_NOT_SUPPORTED_KHR`
    VideoProfileCodecNotSupportedKHR,
    /// `VK_ERROR_VIDEO_STD_VERSION_NOT_SUPPORTED_KHR`
    VideoStdVersionNotSupportedKHR,
    /// `VK_ERROR_INVALID_DRM_FORMAT_MODIFIER_PLANE_LAYOUT_EXT`
    InvalidDrmFormatModifierPlaneLayoutEXT,
    /// `VK_ERROR_PRESENT_TIMING_QUEUE_FULL_EXT`
    PresentTimingQueueFullEXT,
    /// `VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT`
    FullScreenExclusiveModeLostEXT,
    /// `VK_ERROR_INVALID_VIDEO_STD_PARAMETERS_KHR`
    InvalidVideoStdParametersKHR,
    /// `VK_ERROR_COMPRESSION_EXHAUSTED_EXT`
    CompressionExhaustedEXT,
    /// `VK_ERROR_NOT_ENOUGH_SPACE_KHR`
    NotEnoughSpaceKHR,
    /// `VK_TIMEOUT`
    Timeout,
    CommandNotLoaded,
};

/// `vkCreateInstance`
pub const CreateInstanceError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_LAYER_NOT_PRESENT`
    LayerNotPresent,
    /// `VK_ERROR_EXTENSION_NOT_PRESENT`
    ExtensionNotPresent,
    /// `VK_ERROR_INCOMPATIBLE_DRIVER`
    IncompatibleDriver,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkEnumerateInstanceExtensionProperties`
pub const EnumerateInstanceExtensionPropertiesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_LAYER_NOT_PRESENT`
    LayerNotPresent,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumerateInstanceExtensionProperties`
pub const EnumerateInstanceExtensionPropertiesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumerateInstanceExtensionProperties`
pub const EnumerateInstanceExtensionPropertiesResult = struct {
    value: []raw.ExtensionProperties,
    status: EnumerateInstanceExtensionPropertiesStatus,
};

/// `vkEnumerateInstanceLayerProperties`
pub const EnumerateInstanceLayerPropertiesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumerateInstanceLayerProperties`
pub const EnumerateInstanceLayerPropertiesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumerateInstanceLayerProperties`
pub const EnumerateInstanceLayerPropertiesResult = struct {
    value: []raw.LayerProperties,
    status: EnumerateInstanceLayerPropertiesStatus,
};

/// `vkEnumerateInstanceVersion`
pub const EnumerateInstanceVersionError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkEnumeratePhysicalDevices`
pub const EnumeratePhysicalDevicesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumeratePhysicalDevices`
pub const EnumeratePhysicalDevicesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumeratePhysicalDevices`
pub const EnumeratePhysicalDevicesResult = struct {
    value: []raw.PhysicalDevice,
    status: EnumeratePhysicalDevicesStatus,
};

/// `vkEnumeratePhysicalDeviceGroups`
pub const EnumeratePhysicalDeviceGroupsError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumeratePhysicalDeviceGroups`
pub const EnumeratePhysicalDeviceGroupsStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumeratePhysicalDeviceGroups`
pub const EnumeratePhysicalDeviceGroupsResult = struct {
    value: []raw.PhysicalDeviceGroupProperties,
    status: EnumeratePhysicalDeviceGroupsStatus,
};

/// `vkCreateDisplayPlaneSurfaceKHR`
pub const CreateDisplayPlaneSurfaceKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateXlibSurfaceKHR`
pub const CreateXlibSurfaceKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateXcbSurfaceKHR`
pub const CreateXcbSurfaceKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateWaylandSurfaceKHR`
pub const CreateWaylandSurfaceKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateAndroidSurfaceKHR`
pub const CreateAndroidSurfaceKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateWin32SurfaceKHR`
pub const CreateWin32SurfaceKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDebugReportCallbackEXT`
pub const CreateDebugReportCallbackEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateStreamDescriptorSurfaceGGP`
pub const CreateStreamDescriptorSurfaceGGPError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateViSurfaceNN`
pub const CreateViSurfaceNNError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkEnumeratePhysicalDeviceGroupsKHR`
pub const EnumeratePhysicalDeviceGroupsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumeratePhysicalDeviceGroupsKHR`
pub const EnumeratePhysicalDeviceGroupsKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumeratePhysicalDeviceGroupsKHR`
pub const EnumeratePhysicalDeviceGroupsKHRResult = struct {
    value: []raw.PhysicalDeviceGroupProperties,
    status: EnumeratePhysicalDeviceGroupsKHRStatus,
};

/// `vkCreateIOSSurfaceMVK`
pub const CreateIOSSurfaceMVKError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateMacOSSurfaceMVK`
pub const CreateMacOSSurfaceMVKError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDebugUtilsMessengerEXT`
pub const CreateDebugUtilsMessengerEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateImagePipeSurfaceFUCHSIA`
pub const CreateImagePipeSurfaceFUCHSIAError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateMetalSurfaceEXT`
pub const CreateMetalSurfaceEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateHeadlessSurfaceEXT`
pub const CreateHeadlessSurfaceEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDirectFBSurfaceEXT`
pub const CreateDirectFBSurfaceEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateScreenSurfaceQNX`
pub const CreateScreenSurfaceQNXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateSurfaceOHOS`
pub const CreateSurfaceOHOSError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateUbmSurfaceSEC`
pub const CreateUbmSurfaceSECError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceImageFormatProperties`
pub const GetPhysicalDeviceImageFormatPropertiesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDevice`
pub const CreateDeviceError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_EXTENSION_NOT_PRESENT`
    ExtensionNotPresent,
    /// `VK_ERROR_FEATURE_NOT_PRESENT`
    FeatureNotPresent,
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkEnumerateDeviceExtensionProperties`
pub const EnumerateDeviceExtensionPropertiesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_LAYER_NOT_PRESENT`
    LayerNotPresent,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumerateDeviceExtensionProperties`
pub const EnumerateDeviceExtensionPropertiesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumerateDeviceExtensionProperties`
pub const EnumerateDeviceExtensionPropertiesResult = struct {
    value: []raw.ExtensionProperties,
    status: EnumerateDeviceExtensionPropertiesStatus,
};

/// `vkEnumerateDeviceLayerProperties`
pub const EnumerateDeviceLayerPropertiesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumerateDeviceLayerProperties`
pub const EnumerateDeviceLayerPropertiesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumerateDeviceLayerProperties`
pub const EnumerateDeviceLayerPropertiesResult = struct {
    value: []raw.LayerProperties,
    status: EnumerateDeviceLayerPropertiesStatus,
};

/// `vkGetPhysicalDeviceImageFormatProperties2`
pub const GetPhysicalDeviceImageFormatProperties2Error = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_IMAGE_USAGE_NOT_SUPPORTED_KHR`
    ImageUsageNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_OPERATION_NOT_SUPPORTED_KHR`
    VideoProfileOperationNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_FORMAT_NOT_SUPPORTED_KHR`
    VideoProfileFormatNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PICTURE_LAYOUT_NOT_SUPPORTED_KHR`
    VideoPictureLayoutNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_CODEC_NOT_SUPPORTED_KHR`
    VideoProfileCodecNotSupportedKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceToolProperties`
pub const GetPhysicalDeviceToolPropertiesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceToolProperties`
pub const GetPhysicalDeviceToolPropertiesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceToolProperties`
pub const GetPhysicalDeviceToolPropertiesResult = struct {
    value: []raw.PhysicalDeviceToolProperties,
    status: GetPhysicalDeviceToolPropertiesStatus,
};

/// `vkGetPhysicalDeviceSurfaceSupportKHR`
pub const GetPhysicalDeviceSurfaceSupportKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceSurfaceCapabilitiesKHR`
pub const GetPhysicalDeviceSurfaceCapabilitiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceSurfaceFormatsKHR`
pub const GetPhysicalDeviceSurfaceFormatsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceSurfaceFormatsKHR`
pub const GetPhysicalDeviceSurfaceFormatsKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceSurfaceFormatsKHR`
pub const GetPhysicalDeviceSurfaceFormatsKHRResult = struct {
    value: []raw.SurfaceFormatKHR,
    status: GetPhysicalDeviceSurfaceFormatsKHRStatus,
};

/// `vkGetPhysicalDeviceSurfacePresentModesKHR`
pub const GetPhysicalDeviceSurfacePresentModesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceSurfacePresentModesKHR`
pub const GetPhysicalDeviceSurfacePresentModesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceSurfacePresentModesKHR`
pub const GetPhysicalDeviceSurfacePresentModesKHRResult = struct {
    value: []raw.PresentModeKHR,
    status: GetPhysicalDeviceSurfacePresentModesKHRStatus,
};

/// `vkGetPhysicalDevicePresentRectanglesKHR`
pub const GetPhysicalDevicePresentRectanglesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDevicePresentRectanglesKHR`
pub const GetPhysicalDevicePresentRectanglesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDevicePresentRectanglesKHR`
pub const GetPhysicalDevicePresentRectanglesKHRResult = struct {
    value: []raw.Rect2D,
    status: GetPhysicalDevicePresentRectanglesKHRStatus,
};

/// `vkGetPhysicalDeviceDisplayPropertiesKHR`
pub const GetPhysicalDeviceDisplayPropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceDisplayPropertiesKHR`
pub const GetPhysicalDeviceDisplayPropertiesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceDisplayPropertiesKHR`
pub const GetPhysicalDeviceDisplayPropertiesKHRResult = struct {
    value: []raw.DisplayPropertiesKHR,
    status: GetPhysicalDeviceDisplayPropertiesKHRStatus,
};

/// `vkGetPhysicalDeviceDisplayPlanePropertiesKHR`
pub const GetPhysicalDeviceDisplayPlanePropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceDisplayPlanePropertiesKHR`
pub const GetPhysicalDeviceDisplayPlanePropertiesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceDisplayPlanePropertiesKHR`
pub const GetPhysicalDeviceDisplayPlanePropertiesKHRResult = struct {
    value: []raw.DisplayPlanePropertiesKHR,
    status: GetPhysicalDeviceDisplayPlanePropertiesKHRStatus,
};

/// `vkGetDisplayPlaneSupportedDisplaysKHR`
pub const GetDisplayPlaneSupportedDisplaysKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDisplayPlaneSupportedDisplaysKHR`
pub const GetDisplayPlaneSupportedDisplaysKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetDisplayPlaneSupportedDisplaysKHR`
pub const GetDisplayPlaneSupportedDisplaysKHRResult = struct {
    value: []raw.DisplayKHR,
    status: GetDisplayPlaneSupportedDisplaysKHRStatus,
};

/// `vkGetDisplayModePropertiesKHR`
pub const GetDisplayModePropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDisplayModePropertiesKHR`
pub const GetDisplayModePropertiesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetDisplayModePropertiesKHR`
pub const GetDisplayModePropertiesKHRResult = struct {
    value: []raw.DisplayModePropertiesKHR,
    status: GetDisplayModePropertiesKHRStatus,
};

/// `vkCreateDisplayModeKHR`
pub const CreateDisplayModeKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDisplayPlaneCapabilitiesKHR`
pub const GetDisplayPlaneCapabilitiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceVideoCapabilitiesKHR`
pub const GetPhysicalDeviceVideoCapabilitiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_VIDEO_PROFILE_OPERATION_NOT_SUPPORTED_KHR`
    VideoProfileOperationNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_FORMAT_NOT_SUPPORTED_KHR`
    VideoProfileFormatNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PICTURE_LAYOUT_NOT_SUPPORTED_KHR`
    VideoPictureLayoutNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_CODEC_NOT_SUPPORTED_KHR`
    VideoProfileCodecNotSupportedKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceVideoFormatPropertiesKHR`
pub const GetPhysicalDeviceVideoFormatPropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_IMAGE_USAGE_NOT_SUPPORTED_KHR`
    ImageUsageNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_OPERATION_NOT_SUPPORTED_KHR`
    VideoProfileOperationNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_FORMAT_NOT_SUPPORTED_KHR`
    VideoProfileFormatNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PICTURE_LAYOUT_NOT_SUPPORTED_KHR`
    VideoPictureLayoutNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_CODEC_NOT_SUPPORTED_KHR`
    VideoProfileCodecNotSupportedKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceVideoFormatPropertiesKHR`
pub const GetPhysicalDeviceVideoFormatPropertiesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceVideoFormatPropertiesKHR`
pub const GetPhysicalDeviceVideoFormatPropertiesKHRResult = struct {
    value: []raw.VideoFormatPropertiesKHR,
    status: GetPhysicalDeviceVideoFormatPropertiesKHRStatus,
};

/// `vkGetPhysicalDeviceExternalImageFormatPropertiesNV`
pub const GetPhysicalDeviceExternalImageFormatPropertiesNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceImageFormatProperties2KHR`
pub const GetPhysicalDeviceImageFormatProperties2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_IMAGE_USAGE_NOT_SUPPORTED_KHR`
    ImageUsageNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_OPERATION_NOT_SUPPORTED_KHR`
    VideoProfileOperationNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_FORMAT_NOT_SUPPORTED_KHR`
    VideoProfileFormatNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PICTURE_LAYOUT_NOT_SUPPORTED_KHR`
    VideoPictureLayoutNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_CODEC_NOT_SUPPORTED_KHR`
    VideoProfileCodecNotSupportedKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkReleaseDisplayEXT`
pub const ReleaseDisplayEXTError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAcquireXlibDisplayEXT`
pub const AcquireXlibDisplayEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetRandROutputDisplayEXT`
pub const GetRandROutputDisplayEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceSurfaceCapabilities2EXT`
pub const GetPhysicalDeviceSurfaceCapabilities2EXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRResult = struct {
    value: u32,
    status: EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRStatus,
};
/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRArrays = struct {
    counters: []raw.PerformanceCounterKHR,
    counter_descriptions: []raw.PerformanceCounterDescriptionKHR,
};

/// `vkGetPhysicalDeviceSurfaceCapabilities2KHR`
pub const GetPhysicalDeviceSurfaceCapabilities2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceSurfaceFormats2KHR`
pub const GetPhysicalDeviceSurfaceFormats2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceSurfaceFormats2KHR`
pub const GetPhysicalDeviceSurfaceFormats2KHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceSurfaceFormats2KHR`
pub const GetPhysicalDeviceSurfaceFormats2KHRResult = struct {
    value: []raw.SurfaceFormat2KHR,
    status: GetPhysicalDeviceSurfaceFormats2KHRStatus,
};

/// `vkGetPhysicalDeviceDisplayProperties2KHR`
pub const GetPhysicalDeviceDisplayProperties2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceDisplayProperties2KHR`
pub const GetPhysicalDeviceDisplayProperties2KHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceDisplayProperties2KHR`
pub const GetPhysicalDeviceDisplayProperties2KHRResult = struct {
    value: []raw.DisplayProperties2KHR,
    status: GetPhysicalDeviceDisplayProperties2KHRStatus,
};

/// `vkGetPhysicalDeviceDisplayPlaneProperties2KHR`
pub const GetPhysicalDeviceDisplayPlaneProperties2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceDisplayPlaneProperties2KHR`
pub const GetPhysicalDeviceDisplayPlaneProperties2KHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceDisplayPlaneProperties2KHR`
pub const GetPhysicalDeviceDisplayPlaneProperties2KHRResult = struct {
    value: []raw.DisplayPlaneProperties2KHR,
    status: GetPhysicalDeviceDisplayPlaneProperties2KHRStatus,
};

/// `vkGetDisplayModeProperties2KHR`
pub const GetDisplayModeProperties2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDisplayModeProperties2KHR`
pub const GetDisplayModeProperties2KHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetDisplayModeProperties2KHR`
pub const GetDisplayModeProperties2KHRResult = struct {
    value: []raw.DisplayModeProperties2KHR,
    status: GetDisplayModeProperties2KHRStatus,
};

/// `vkGetDisplayPlaneCapabilities2KHR`
pub const GetDisplayPlaneCapabilities2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceCalibrateableTimeDomainsEXT`
pub const GetPhysicalDeviceCalibrateableTimeDomainsEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceCalibrateableTimeDomainsEXT`
pub const GetPhysicalDeviceCalibrateableTimeDomainsEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceCalibrateableTimeDomainsEXT`
pub const GetPhysicalDeviceCalibrateableTimeDomainsEXTResult = struct {
    value: []raw.TimeDomainKHR,
    status: GetPhysicalDeviceCalibrateableTimeDomainsEXTStatus,
};

/// `vkGetPhysicalDeviceFragmentShadingRatesKHR`
pub const GetPhysicalDeviceFragmentShadingRatesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceFragmentShadingRatesKHR`
pub const GetPhysicalDeviceFragmentShadingRatesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceFragmentShadingRatesKHR`
pub const GetPhysicalDeviceFragmentShadingRatesKHRResult = struct {
    value: []raw.PhysicalDeviceFragmentShadingRateKHR,
    status: GetPhysicalDeviceFragmentShadingRatesKHRStatus,
};

/// `vkGetPhysicalDeviceToolPropertiesEXT`
pub const GetPhysicalDeviceToolPropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceToolPropertiesEXT`
pub const GetPhysicalDeviceToolPropertiesEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceToolPropertiesEXT`
pub const GetPhysicalDeviceToolPropertiesEXTResult = struct {
    value: []raw.PhysicalDeviceToolProperties,
    status: GetPhysicalDeviceToolPropertiesEXTStatus,
};

/// `vkGetPhysicalDeviceCooperativeMatrixPropertiesNV`
pub const GetPhysicalDeviceCooperativeMatrixPropertiesNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceCooperativeMatrixPropertiesNV`
pub const GetPhysicalDeviceCooperativeMatrixPropertiesNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceCooperativeMatrixPropertiesNV`
pub const GetPhysicalDeviceCooperativeMatrixPropertiesNVResult = struct {
    value: []raw.CooperativeMatrixPropertiesNV,
    status: GetPhysicalDeviceCooperativeMatrixPropertiesNVStatus,
};

/// `vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV`
pub const GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV`
pub const GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV`
pub const GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVResult = struct {
    value: []raw.FramebufferMixedSamplesCombinationNV,
    status: GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVStatus,
};

/// `vkGetPhysicalDeviceSurfacePresentModes2EXT`
pub const GetPhysicalDeviceSurfacePresentModes2EXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceSurfacePresentModes2EXT`
pub const GetPhysicalDeviceSurfacePresentModes2EXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceSurfacePresentModes2EXT`
pub const GetPhysicalDeviceSurfacePresentModes2EXTResult = struct {
    value: []raw.PresentModeKHR,
    status: GetPhysicalDeviceSurfacePresentModes2EXTStatus,
};

/// `vkAcquireDrmDisplayEXT`
pub const AcquireDrmDisplayEXTError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDrmDisplayEXT`
pub const GetDrmDisplayEXTError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR`
pub const GetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_VIDEO_PROFILE_OPERATION_NOT_SUPPORTED_KHR`
    VideoProfileOperationNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_FORMAT_NOT_SUPPORTED_KHR`
    VideoProfileFormatNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PICTURE_LAYOUT_NOT_SUPPORTED_KHR`
    VideoPictureLayoutNotSupportedKHR,
    /// `VK_ERROR_VIDEO_PROFILE_CODEC_NOT_SUPPORTED_KHR`
    VideoProfileCodecNotSupportedKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAcquireWinrtDisplayNV`
pub const AcquireWinrtDisplayNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetWinrtDisplayNV`
pub const GetWinrtDisplayNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceOpticalFlowImageFormatsNV`
pub const GetPhysicalDeviceOpticalFlowImageFormatsNVError = error{
    /// `VK_ERROR_EXTENSION_NOT_PRESENT`
    ExtensionNotPresent,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceOpticalFlowImageFormatsNV`
pub const GetPhysicalDeviceOpticalFlowImageFormatsNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceOpticalFlowImageFormatsNV`
pub const GetPhysicalDeviceOpticalFlowImageFormatsNVResult = struct {
    value: []raw.OpticalFlowImageFormatPropertiesNV,
    status: GetPhysicalDeviceOpticalFlowImageFormatsNVStatus,
};

/// `vkGetPhysicalDeviceCooperativeVectorPropertiesNV`
pub const GetPhysicalDeviceCooperativeVectorPropertiesNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceCooperativeVectorPropertiesNV`
pub const GetPhysicalDeviceCooperativeVectorPropertiesNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceCooperativeVectorPropertiesNV`
pub const GetPhysicalDeviceCooperativeVectorPropertiesNVResult = struct {
    value: []raw.CooperativeVectorPropertiesNV,
    status: GetPhysicalDeviceCooperativeVectorPropertiesNVStatus,
};

/// `vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR`
pub const GetPhysicalDeviceCooperativeMatrixPropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR`
pub const GetPhysicalDeviceCooperativeMatrixPropertiesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR`
pub const GetPhysicalDeviceCooperativeMatrixPropertiesKHRResult = struct {
    value: []raw.CooperativeMatrixPropertiesKHR,
    status: GetPhysicalDeviceCooperativeMatrixPropertiesKHRStatus,
};

/// `vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM`
pub const GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM`
pub const GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM`
pub const GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMResult = struct {
    value: []raw.QueueFamilyDataGraphPropertiesARM,
    status: GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMStatus,
};

/// `vkGetPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM`
pub const GetPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPhysicalDeviceCalibrateableTimeDomainsKHR`
pub const GetPhysicalDeviceCalibrateableTimeDomainsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceCalibrateableTimeDomainsKHR`
pub const GetPhysicalDeviceCalibrateableTimeDomainsKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceCalibrateableTimeDomainsKHR`
pub const GetPhysicalDeviceCalibrateableTimeDomainsKHRResult = struct {
    value: []raw.TimeDomainKHR,
    status: GetPhysicalDeviceCalibrateableTimeDomainsKHRStatus,
};

/// `vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV`
pub const GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV`
pub const GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV`
pub const GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVResult = struct {
    value: []raw.CooperativeMatrixFlexibleDimensionsPropertiesNV,
    status: GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVStatus,
};

/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMResult = struct {
    value: u32,
    status: EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMStatus,
};
/// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM`
pub const EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMArrays = struct {
    counters: []raw.PerformanceCounterARM,
    counter_descriptions: []raw.PerformanceCounterDescriptionARM,
};

/// `vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM`
pub const EnumeratePhysicalDeviceShaderInstrumentationMetricsARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM`
pub const EnumeratePhysicalDeviceShaderInstrumentationMetricsARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM`
pub const EnumeratePhysicalDeviceShaderInstrumentationMetricsARMResult = struct {
    value: []raw.ShaderInstrumentationMetricDescriptionARM,
    status: EnumeratePhysicalDeviceShaderInstrumentationMetricsARMStatus,
};

/// `vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM`
pub const GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMError = error{
    /// `VK_ERROR_EXTENSION_NOT_PRESENT`
    ExtensionNotPresent,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM`
pub const GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM`
pub const GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMResult = struct {
    value: []raw.DataGraphOpticalFlowImageFormatPropertiesARM,
    status: GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMStatus,
};

/// `vkDeviceWaitIdle`
pub const DeviceWaitIdleError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAllocateMemory`
pub const AllocateMemoryError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkMapMemory`
pub const MapMemoryError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkFlushMappedMemoryRanges`
pub const FlushMappedMemoryRangesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkInvalidateMappedMemoryRanges`
pub const InvalidateMappedMemoryRangesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindBufferMemory`
pub const BindBufferMemoryError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindImageMemory`
pub const BindImageMemoryError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateFence`
pub const CreateFenceError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkResetFences`
pub const ResetFencesError = error{
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetFenceStatus`
pub const GetFenceStatusError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetFenceStatus`
pub const GetFenceStatusStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_NOT_READY`
    not_ready,
};

/// `vkWaitForFences`
pub const WaitForFencesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkWaitForFences`
pub const WaitForFencesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_TIMEOUT`
    timeout,
};

/// `vkCreateSemaphore`
pub const CreateSemaphoreError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateQueryPool`
pub const CreateQueryPoolError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetQueryPoolResults`
pub const GetQueryPoolResultsError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetQueryPoolResults`
pub const GetQueryPoolResultsStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_NOT_READY`
    not_ready,
};

/// `vkCreateBuffer`
pub const CreateBufferError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateImage`
pub const CreateImageError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_COMPRESSION_EXHAUSTED_EXT`
    CompressionExhaustedEXT,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateImageView`
pub const CreateImageViewError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateCommandPool`
pub const CreateCommandPoolError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkResetCommandPool`
pub const ResetCommandPoolError = error{
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAllocateCommandBuffers`
pub const AllocateCommandBuffersError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateEvent`
pub const CreateEventError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetEventStatus`
pub const GetEventStatusError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetEventStatus`
pub const GetEventStatusStatus = enum {
    /// `VK_EVENT_SET`
    event_set,
    /// `VK_EVENT_RESET`
    event_reset,
};

/// `vkSetEvent`
pub const SetEventError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkResetEvent`
pub const ResetEventError = error{
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateBufferView`
pub const CreateBufferViewError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateShaderModule`
pub const CreateShaderModuleError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_SHADER_NV`
    InvalidShaderNV,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreatePipelineCache`
pub const CreatePipelineCacheError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPipelineCacheData`
pub const GetPipelineCacheDataError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPipelineCacheData`
pub const GetPipelineCacheDataStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPipelineCacheData`
pub const GetPipelineCacheDataResult = struct {
    value: []u8,
    status: GetPipelineCacheDataStatus,
};

/// `vkMergePipelineCaches`
pub const MergePipelineCachesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateComputePipelines`
pub const CreateComputePipelinesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_SHADER_NV`
    InvalidShaderNV,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreateComputePipelines`
pub const CreateComputePipelinesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_PIPELINE_COMPILE_REQUIRED`
    pipeline_compile_required,
};

/// `vkCreatePipelineLayout`
pub const CreatePipelineLayoutError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateSampler`
pub const CreateSamplerError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDescriptorSetLayout`
pub const CreateDescriptorSetLayoutError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDescriptorPool`
pub const CreateDescriptorPoolError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_FRAGMENTATION`
    Fragmentation,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkResetDescriptorPool`
pub const ResetDescriptorPoolError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAllocateDescriptorSets`
pub const AllocateDescriptorSetsError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_FRAGMENTED_POOL`
    FragmentedPool,
    /// `VK_ERROR_OUT_OF_POOL_MEMORY`
    OutOfPoolMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkFreeDescriptorSets`
pub const FreeDescriptorSetsError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateGraphicsPipelines`
pub const CreateGraphicsPipelinesError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_SHADER_NV`
    InvalidShaderNV,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreateGraphicsPipelines`
pub const CreateGraphicsPipelinesStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_PIPELINE_COMPILE_REQUIRED`
    pipeline_compile_required,
};

/// `vkCreateFramebuffer`
pub const CreateFramebufferError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateRenderPass`
pub const CreateRenderPassError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindBufferMemory2`
pub const BindBufferMemory2Error = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindImageMemory2`
pub const BindImageMemory2Error = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDescriptorUpdateTemplate`
pub const CreateDescriptorUpdateTemplateError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateSamplerYcbcrConversion`
pub const CreateSamplerYcbcrConversionError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSemaphoreCounterValue`
pub const GetSemaphoreCounterValueError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkWaitSemaphores`
pub const WaitSemaphoresError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkWaitSemaphores`
pub const WaitSemaphoresStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_TIMEOUT`
    timeout,
};

/// `vkSignalSemaphore`
pub const SignalSemaphoreError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateRenderPass2`
pub const CreateRenderPass2Error = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreatePrivateDataSlot`
pub const CreatePrivateDataSlotError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetPrivateData`
pub const SetPrivateDataError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkMapMemory2`
pub const MapMemory2Error = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkUnmapMemory2`
pub const UnmapMemory2Error = error{
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCopyMemoryToImage`
pub const CopyMemoryToImageError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCopyImageToMemory`
pub const CopyImageToMemoryError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCopyImageToImage`
pub const CopyImageToImageError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkTransitionImageLayout`
pub const TransitionImageLayoutError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateSwapchainKHR`
pub const CreateSwapchainKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`
    NativeWindowInUseKHR,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_COMPRESSION_EXHAUSTED_EXT`
    CompressionExhaustedEXT,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSwapchainImagesKHR`
pub const GetSwapchainImagesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetSwapchainImagesKHR`
pub const GetSwapchainImagesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetSwapchainImagesKHR`
pub const GetSwapchainImagesKHRResult = struct {
    value: []raw.Image,
    status: GetSwapchainImagesKHRStatus,
};

/// `vkAcquireNextImageKHR`
pub const AcquireNextImageKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT`
    FullScreenExclusiveModeLostEXT,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkAcquireNextImageKHR`
pub const AcquireNextImageKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_TIMEOUT`
    timeout,
    /// `VK_NOT_READY`
    not_ready,
    /// `VK_SUBOPTIMAL_KHR`
    suboptimal_khr,
};
/// `vkAcquireNextImageKHR`
pub const AcquireNextImageKHRResult = struct {
    value: u32,
    status: AcquireNextImageKHRStatus,
};

/// `vkGetDeviceGroupPresentCapabilitiesKHR`
pub const GetDeviceGroupPresentCapabilitiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDeviceGroupSurfacePresentModesKHR`
pub const GetDeviceGroupSurfacePresentModesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAcquireNextImage2KHR`
pub const AcquireNextImage2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT`
    FullScreenExclusiveModeLostEXT,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkAcquireNextImage2KHR`
pub const AcquireNextImage2KHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_TIMEOUT`
    timeout,
    /// `VK_NOT_READY`
    not_ready,
    /// `VK_SUBOPTIMAL_KHR`
    suboptimal_khr,
};
/// `vkAcquireNextImage2KHR`
pub const AcquireNextImage2KHRResult = struct {
    value: u32,
    status: AcquireNextImage2KHRStatus,
};

/// `vkCreateSharedSwapchainsKHR`
pub const CreateSharedSwapchainsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INCOMPATIBLE_DISPLAY_KHR`
    IncompatibleDisplayKHR,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkDebugMarkerSetObjectTagEXT`
pub const DebugMarkerSetObjectTagEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkDebugMarkerSetObjectNameEXT`
pub const DebugMarkerSetObjectNameEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateVideoSessionKHR`
pub const CreateVideoSessionKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_VIDEO_STD_VERSION_NOT_SUPPORTED_KHR`
    VideoStdVersionNotSupportedKHR,
    /// `VK_ERROR_INVALID_VIDEO_STD_PARAMETERS_KHR`
    InvalidVideoStdParametersKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetVideoSessionMemoryRequirementsKHR`
pub const GetVideoSessionMemoryRequirementsKHRError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetVideoSessionMemoryRequirementsKHR`
pub const GetVideoSessionMemoryRequirementsKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetVideoSessionMemoryRequirementsKHR`
pub const GetVideoSessionMemoryRequirementsKHRResult = struct {
    value: []raw.VideoSessionMemoryRequirementsKHR,
    status: GetVideoSessionMemoryRequirementsKHRStatus,
};

/// `vkBindVideoSessionMemoryKHR`
pub const BindVideoSessionMemoryKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateVideoSessionParametersKHR`
pub const CreateVideoSessionParametersKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_INVALID_VIDEO_STD_PARAMETERS_KHR`
    InvalidVideoStdParametersKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkUpdateVideoSessionParametersKHR`
pub const UpdateVideoSessionParametersKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_VIDEO_STD_PARAMETERS_KHR`
    InvalidVideoStdParametersKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateCuModuleNVX`
pub const CreateCuModuleNVXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateCuFunctionNVX`
pub const CreateCuFunctionNVXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetImageViewAddressNVX`
pub const GetImageViewAddressNVXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetShaderInfoAMD`
pub const GetShaderInfoAMDError = error{
    /// `VK_ERROR_FEATURE_NOT_PRESENT`
    FeatureNotPresent,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetShaderInfoAMD`
pub const GetShaderInfoAMDStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetShaderInfoAMD`
pub const GetShaderInfoAMDResult = struct {
    value: []u8,
    status: GetShaderInfoAMDStatus,
};

/// `vkGetMemoryWin32HandleNV`
pub const GetMemoryWin32HandleNVError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryWin32HandleKHR`
pub const GetMemoryWin32HandleKHRError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryWin32HandlePropertiesKHR`
pub const GetMemoryWin32HandlePropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryFdKHR`
pub const GetMemoryFdKHRError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryFdPropertiesKHR`
pub const GetMemoryFdPropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkImportSemaphoreWin32HandleKHR`
pub const ImportSemaphoreWin32HandleKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSemaphoreWin32HandleKHR`
pub const GetSemaphoreWin32HandleKHRError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkImportSemaphoreFdKHR`
pub const ImportSemaphoreFdKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSemaphoreFdKHR`
pub const GetSemaphoreFdKHRError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDescriptorUpdateTemplateKHR`
pub const CreateDescriptorUpdateTemplateKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkDisplayPowerControlEXT`
pub const DisplayPowerControlEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkRegisterDeviceEventEXT`
pub const RegisterDeviceEventEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkRegisterDisplayEventEXT`
pub const RegisterDisplayEventEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSwapchainCounterEXT`
pub const GetSwapchainCounterEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetRefreshCycleDurationGOOGLE`
pub const GetRefreshCycleDurationGOOGLEError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPastPresentationTimingGOOGLE`
pub const GetPastPresentationTimingGOOGLEError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPastPresentationTimingGOOGLE`
pub const GetPastPresentationTimingGOOGLEStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPastPresentationTimingGOOGLE`
pub const GetPastPresentationTimingGOOGLEResult = struct {
    value: []raw.PastPresentationTimingGOOGLE,
    status: GetPastPresentationTimingGOOGLEStatus,
};

/// `vkCreateRenderPass2KHR`
pub const CreateRenderPass2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSwapchainStatusKHR`
pub const GetSwapchainStatusKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT`
    FullScreenExclusiveModeLostEXT,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetSwapchainStatusKHR`
pub const GetSwapchainStatusKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_SUBOPTIMAL_KHR`
    suboptimal_khr,
};

/// `vkImportFenceWin32HandleKHR`
pub const ImportFenceWin32HandleKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetFenceWin32HandleKHR`
pub const GetFenceWin32HandleKHRError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkImportFenceFdKHR`
pub const ImportFenceFdKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetFenceFdKHR`
pub const GetFenceFdKHRError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAcquireProfilingLockKHR`
pub const AcquireProfilingLockKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_TIMEOUT`
    Timeout,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetDebugUtilsObjectNameEXT`
pub const SetDebugUtilsObjectNameEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetDebugUtilsObjectTagEXT`
pub const SetDebugUtilsObjectTagEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetAndroidHardwareBufferPropertiesANDROID`
pub const GetAndroidHardwareBufferPropertiesANDROIDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryAndroidHardwareBufferANDROID`
pub const GetMemoryAndroidHardwareBufferANDROIDError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateGpaSessionAMD`
pub const CreateGpaSessionAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetGpaDeviceClockModeAMD`
pub const SetGpaDeviceClockModeAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetGpaDeviceClockInfoAMD`
pub const GetGpaDeviceClockInfoAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetGpaSessionStatusAMD`
pub const GetGpaSessionStatusAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetGpaSessionResultsAMD`
pub const GetGpaSessionResultsAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkResetGpaSessionAMD`
pub const ResetGpaSessionAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateExecutionGraphPipelinesAMDX`
pub const CreateExecutionGraphPipelinesAMDXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreateExecutionGraphPipelinesAMDX`
pub const CreateExecutionGraphPipelinesAMDXStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_PIPELINE_COMPILE_REQUIRED`
    pipeline_compile_required,
};

/// `vkGetExecutionGraphPipelineScratchSizeAMDX`
pub const GetExecutionGraphPipelineScratchSizeAMDXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetExecutionGraphPipelineNodeIndexAMDX`
pub const GetExecutionGraphPipelineNodeIndexAMDXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkWriteSamplerDescriptorsEXT`
pub const WriteSamplerDescriptorsEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkWriteResourceDescriptorsEXT`
pub const WriteResourceDescriptorsEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetImageOpaqueCaptureDataEXT`
pub const GetImageOpaqueCaptureDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkRegisterCustomBorderColorEXT`
pub const RegisterCustomBorderColorEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetTensorOpaqueCaptureDataARM`
pub const GetTensorOpaqueCaptureDataARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateAccelerationStructureKHR`
pub const CreateAccelerationStructureKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBuildAccelerationStructuresKHR`
pub const BuildAccelerationStructuresKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkBuildAccelerationStructuresKHR`
pub const BuildAccelerationStructuresKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkCopyAccelerationStructureKHR`
pub const CopyAccelerationStructureKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCopyAccelerationStructureKHR`
pub const CopyAccelerationStructureKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkCopyAccelerationStructureToMemoryKHR`
pub const CopyAccelerationStructureToMemoryKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCopyAccelerationStructureToMemoryKHR`
pub const CopyAccelerationStructureToMemoryKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkCopyMemoryToAccelerationStructureKHR`
pub const CopyMemoryToAccelerationStructureKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCopyMemoryToAccelerationStructureKHR`
pub const CopyMemoryToAccelerationStructureKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkWriteAccelerationStructuresPropertiesKHR`
pub const WriteAccelerationStructuresPropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateRayTracingPipelinesKHR`
pub const CreateRayTracingPipelinesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreateRayTracingPipelinesKHR`
pub const CreateRayTracingPipelinesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
    /// `VK_PIPELINE_COMPILE_REQUIRED`
    pipeline_compile_required,
};

/// `vkGetRayTracingShaderGroupHandlesKHR`
pub const GetRayTracingShaderGroupHandlesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetRayTracingCaptureReplayShaderGroupHandlesKHR`
pub const GetRayTracingCaptureReplayShaderGroupHandlesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateSamplerYcbcrConversionKHR`
pub const CreateSamplerYcbcrConversionKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindBufferMemory2KHR`
pub const BindBufferMemory2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindImageMemory2KHR`
pub const BindImageMemory2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetImageDrmFormatModifierPropertiesEXT`
pub const GetImageDrmFormatModifierPropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateValidationCacheEXT`
pub const CreateValidationCacheEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkMergeValidationCachesEXT`
pub const MergeValidationCachesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetValidationCacheDataEXT`
pub const GetValidationCacheDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetValidationCacheDataEXT`
pub const GetValidationCacheDataEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetValidationCacheDataEXT`
pub const GetValidationCacheDataEXTResult = struct {
    value: []u8,
    status: GetValidationCacheDataEXTStatus,
};

/// `vkCreateAccelerationStructureNV`
pub const CreateAccelerationStructureNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindAccelerationStructureMemoryNV`
pub const BindAccelerationStructureMemoryNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateRayTracingPipelinesNV`
pub const CreateRayTracingPipelinesNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_SHADER_NV`
    InvalidShaderNV,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreateRayTracingPipelinesNV`
pub const CreateRayTracingPipelinesNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_PIPELINE_COMPILE_REQUIRED`
    pipeline_compile_required,
};

/// `vkGetRayTracingShaderGroupHandlesNV`
pub const GetRayTracingShaderGroupHandlesNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetAccelerationStructureHandleNV`
pub const GetAccelerationStructureHandleNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCompileDeferredNV`
pub const CompileDeferredNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryHostPointerPropertiesEXT`
pub const GetMemoryHostPointerPropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetCalibratedTimestampsEXT`
pub const GetCalibratedTimestampsEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSemaphoreCounterValueKHR`
pub const GetSemaphoreCounterValueKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkWaitSemaphoresKHR`
pub const WaitSemaphoresKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkWaitSemaphoresKHR`
pub const WaitSemaphoresKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_TIMEOUT`
    timeout,
};

/// `vkSignalSemaphoreKHR`
pub const SignalSemaphoreKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetSwapchainPresentTimingQueueSizeEXT`
pub const SetSwapchainPresentTimingQueueSizeEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkSetSwapchainPresentTimingQueueSizeEXT`
pub const SetSwapchainPresentTimingQueueSizeEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_NOT_READY`
    not_ready,
};

/// `vkGetSwapchainTimingPropertiesEXT`
pub const GetSwapchainTimingPropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetSwapchainTimingPropertiesEXT`
pub const GetSwapchainTimingPropertiesEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_NOT_READY`
    not_ready,
};

/// `vkGetSwapchainTimeDomainPropertiesEXT`
pub const GetSwapchainTimeDomainPropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetSwapchainTimeDomainPropertiesEXT`
pub const GetSwapchainTimeDomainPropertiesEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};

/// `vkGetPastPresentationTimingEXT`
pub const GetPastPresentationTimingEXTError = error{
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPastPresentationTimingEXT`
pub const GetPastPresentationTimingEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPastPresentationTimingEXT`
pub const GetPastPresentationTimingEXTResult = struct {
    value: raw.PastPresentationTimingPropertiesEXT,
    status: GetPastPresentationTimingEXTStatus,
};

/// `vkInitializePerformanceApiINTEL`
pub const InitializePerformanceApiINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkAcquirePerformanceConfigurationINTEL`
pub const AcquirePerformanceConfigurationINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkReleasePerformanceConfigurationINTEL`
pub const ReleasePerformanceConfigurationINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPerformanceParameterINTEL`
pub const GetPerformanceParameterINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkWaitForPresentKHR`
pub const WaitForPresentKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT`
    FullScreenExclusiveModeLostEXT,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkWaitForPresentKHR`
pub const WaitForPresentKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_TIMEOUT`
    timeout,
    /// `VK_SUBOPTIMAL_KHR`
    suboptimal_khr,
};

/// `vkAcquireFullScreenExclusiveModeEXT`
pub const AcquireFullScreenExclusiveModeEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkReleaseFullScreenExclusiveModeEXT`
pub const ReleaseFullScreenExclusiveModeEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDeviceGroupSurfacePresentModes2EXT`
pub const GetDeviceGroupSurfacePresentModes2EXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDeferredOperationKHR`
pub const CreateDeferredOperationKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDeferredOperationResultKHR`
pub const GetDeferredOperationResultKHRError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDeferredOperationResultKHR`
pub const GetDeferredOperationResultKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_NOT_READY`
    not_ready,
};

/// `vkDeferredOperationJoinKHR`
pub const DeferredOperationJoinKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkDeferredOperationJoinKHR`
pub const DeferredOperationJoinKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_THREAD_DONE_KHR`
    thread_done_khr,
    /// `VK_THREAD_IDLE_KHR`
    thread_idle_khr,
};

/// `vkGetPipelineExecutablePropertiesKHR`
pub const GetPipelineExecutablePropertiesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPipelineExecutablePropertiesKHR`
pub const GetPipelineExecutablePropertiesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPipelineExecutablePropertiesKHR`
pub const GetPipelineExecutablePropertiesKHRResult = struct {
    value: []raw.PipelineExecutablePropertiesKHR,
    status: GetPipelineExecutablePropertiesKHRStatus,
};

/// `vkGetPipelineExecutableStatisticsKHR`
pub const GetPipelineExecutableStatisticsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPipelineExecutableStatisticsKHR`
pub const GetPipelineExecutableStatisticsKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPipelineExecutableStatisticsKHR`
pub const GetPipelineExecutableStatisticsKHRResult = struct {
    value: []raw.PipelineExecutableStatisticKHR,
    status: GetPipelineExecutableStatisticsKHRStatus,
};

/// `vkGetPipelineExecutableInternalRepresentationsKHR`
pub const GetPipelineExecutableInternalRepresentationsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetPipelineExecutableInternalRepresentationsKHR`
pub const GetPipelineExecutableInternalRepresentationsKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetPipelineExecutableInternalRepresentationsKHR`
pub const GetPipelineExecutableInternalRepresentationsKHRResult = struct {
    value: []raw.PipelineExecutableInternalRepresentationKHR,
    status: GetPipelineExecutableInternalRepresentationsKHRStatus,
};

/// `vkCopyMemoryToImageEXT`
pub const CopyMemoryToImageEXTError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCopyImageToMemoryEXT`
pub const CopyImageToMemoryEXTError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCopyImageToImageEXT`
pub const CopyImageToImageEXTError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkTransitionImageLayoutEXT`
pub const TransitionImageLayoutEXTError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkMapMemory2KHR`
pub const MapMemory2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkUnmapMemory2KHR`
pub const UnmapMemory2KHRError = error{
    /// `VK_ERROR_MEMORY_MAP_FAILED`
    MemoryMapFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkReleaseSwapchainImagesEXT`
pub const ReleaseSwapchainImagesEXTError = error{
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateIndirectCommandsLayoutNV`
pub const CreateIndirectCommandsLayoutNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreatePrivateDataSlotEXT`
pub const CreatePrivateDataSlotEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetPrivateDataEXT`
pub const SetPrivateDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetEncodedVideoSessionParametersKHR`
pub const GetEncodedVideoSessionParametersKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetEncodedVideoSessionParametersKHR`
pub const GetEncodedVideoSessionParametersKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetEncodedVideoSessionParametersKHR`
pub const GetEncodedVideoSessionParametersKHRResult = struct {
    value: []u8,
    status: GetEncodedVideoSessionParametersKHRStatus,
};

/// `vkCreateCudaModuleNV`
pub const CreateCudaModuleNVError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetCudaModuleCacheNV`
pub const GetCudaModuleCacheNVError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetCudaModuleCacheNV`
pub const GetCudaModuleCacheNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetCudaModuleCacheNV`
pub const GetCudaModuleCacheNVResult = struct {
    value: []u8,
    status: GetCudaModuleCacheNVStatus,
};

/// `vkCreateCudaFunctionNV`
pub const CreateCudaFunctionNVError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetBufferOpaqueCaptureDescriptorDataEXT`
pub const GetBufferOpaqueCaptureDescriptorDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetImageOpaqueCaptureDescriptorDataEXT`
pub const GetImageOpaqueCaptureDescriptorDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetImageViewOpaqueCaptureDescriptorDataEXT`
pub const GetImageViewOpaqueCaptureDescriptorDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSamplerOpaqueCaptureDescriptorDataEXT`
pub const GetSamplerOpaqueCaptureDescriptorDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetAccelerationStructureOpaqueCaptureDescriptorDataEXT`
pub const GetAccelerationStructureOpaqueCaptureDescriptorDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateAccelerationStructure2KHR`
pub const CreateAccelerationStructure2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    CommandNotLoaded,
};

/// `vkGetDeviceFaultInfoEXT`
pub const GetDeviceFaultInfoEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDeviceFaultInfoEXT`
pub const GetDeviceFaultInfoEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};

/// `vkGetMemoryZirconHandleFUCHSIA`
pub const GetMemoryZirconHandleFUCHSIAError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryZirconHandlePropertiesFUCHSIA`
pub const GetMemoryZirconHandlePropertiesFUCHSIAError = error{
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkImportSemaphoreZirconHandleFUCHSIA`
pub const ImportSemaphoreZirconHandleFUCHSIAError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetSemaphoreZirconHandleFUCHSIA`
pub const GetSemaphoreZirconHandleFUCHSIAError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateBufferCollectionFUCHSIA`
pub const CreateBufferCollectionFUCHSIAError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetBufferCollectionImageConstraintsFUCHSIA`
pub const SetBufferCollectionImageConstraintsFUCHSIAError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkSetBufferCollectionBufferConstraintsFUCHSIA`
pub const SetBufferCollectionBufferConstraintsFUCHSIAError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_FORMAT_NOT_SUPPORTED`
    FormatNotSupported,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetBufferCollectionPropertiesFUCHSIA`
pub const GetBufferCollectionPropertiesFUCHSIAError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDeviceSubpassShadingMaxWorkgroupSizeHUAWEI`
pub const GetDeviceSubpassShadingMaxWorkgroupSizeHUAWEIError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryRemoteAddressNV`
pub const GetMemoryRemoteAddressNVError = error{
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPipelinePropertiesEXT`
pub const GetPipelinePropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateMicromapEXT`
pub const CreateMicromapEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS`
    InvalidOpaqueCaptureAddress,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBuildMicromapsEXT`
pub const BuildMicromapsEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkBuildMicromapsEXT`
pub const BuildMicromapsEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkCopyMicromapEXT`
pub const CopyMicromapEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCopyMicromapEXT`
pub const CopyMicromapEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkCopyMicromapToMemoryEXT`
pub const CopyMicromapToMemoryEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCopyMicromapToMemoryEXT`
pub const CopyMicromapToMemoryEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkCopyMemoryToMicromapEXT`
pub const CopyMemoryToMicromapEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCopyMemoryToMicromapEXT`
pub const CopyMemoryToMicromapEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_OPERATION_DEFERRED_KHR`
    operation_deferred_khr,
    /// `VK_OPERATION_NOT_DEFERRED_KHR`
    operation_not_deferred_khr,
};

/// `vkWriteMicromapsPropertiesEXT`
pub const WriteMicromapsPropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetNativeBufferPropertiesOHOS`
pub const GetNativeBufferPropertiesOHOSError = error{
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryNativeBufferOHOS`
pub const GetMemoryNativeBufferOHOSError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateTensorARM`
pub const CreateTensorARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateTensorViewARM`
pub const CreateTensorViewARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindTensorMemoryARM`
pub const BindTensorMemoryARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetTensorOpaqueCaptureDescriptorDataARM`
pub const GetTensorOpaqueCaptureDescriptorDataARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetTensorViewOpaqueCaptureDescriptorDataARM`
pub const GetTensorViewOpaqueCaptureDescriptorDataARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateOpticalFlowSessionNV`
pub const CreateOpticalFlowSessionNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBindOpticalFlowSessionImageNV`
pub const BindOpticalFlowSessionImageNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkWaitForPresent2KHR`
pub const WaitForPresent2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT`
    FullScreenExclusiveModeLostEXT,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkWaitForPresent2KHR`
pub const WaitForPresent2KHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_TIMEOUT`
    timeout,
    /// `VK_SUBOPTIMAL_KHR`
    suboptimal_khr,
};

/// `vkCreateShadersEXT`
pub const CreateShadersEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreateShadersEXT`
pub const CreateShadersEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPATIBLE_SHADER_BINARY_EXT`
    incompatible_shader_binary_ext,
};

/// `vkGetShaderBinaryDataEXT`
pub const GetShaderBinaryDataEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetShaderBinaryDataEXT`
pub const GetShaderBinaryDataEXTStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetShaderBinaryDataEXT`
pub const GetShaderBinaryDataEXTResult = struct {
    value: []u8,
    status: GetShaderBinaryDataEXTStatus,
};

/// `vkCreatePipelineBinariesKHR`
pub const CreatePipelineBinariesKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreatePipelineBinariesKHR`
pub const CreatePipelineBinariesKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
    /// `VK_PIPELINE_BINARY_MISSING_KHR`
    pipeline_binary_missing_khr,
};
/// `vkCreatePipelineBinariesKHR`
pub const CreatePipelineBinariesKHRResult = struct {
    value: raw.PipelineBinaryHandlesInfoKHR,
    status: CreatePipelineBinariesKHRStatus,
};

/// `vkGetPipelineKeyKHR`
pub const GetPipelineKeyKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetPipelineBinaryDataKHR`
pub const GetPipelineBinaryDataKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_NOT_ENOUGH_SPACE_KHR`
    NotEnoughSpaceKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkReleaseCapturedPipelineDataKHR`
pub const ReleaseCapturedPipelineDataKHRError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetFramebufferTilePropertiesQCOM`
pub const GetFramebufferTilePropertiesQCOMError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetFramebufferTilePropertiesQCOM`
pub const GetFramebufferTilePropertiesQCOMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetFramebufferTilePropertiesQCOM`
pub const GetFramebufferTilePropertiesQCOMResult = struct {
    value: []raw.TilePropertiesQCOM,
    status: GetFramebufferTilePropertiesQCOMStatus,
};

/// `vkGetDynamicRenderingTilePropertiesQCOM`
pub const GetDynamicRenderingTilePropertiesQCOMError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkReleaseSwapchainImagesKHR`
pub const ReleaseSwapchainImagesKHRError = error{
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkConvertCooperativeVectorMatrixNV`
pub const ConvertCooperativeVectorMatrixNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkConvertCooperativeVectorMatrixNV`
pub const ConvertCooperativeVectorMatrixNVStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};

/// `vkSetLatencySleepModeNV`
pub const SetLatencySleepModeNVError = error{
    /// `VK_ERROR_INITIALIZATION_FAILED`
    InitializationFailed,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkLatencySleepNV`
pub const LatencySleepNVError = error{
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateDataGraphPipelinesARM`
pub const CreateDataGraphPipelinesARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkCreateDataGraphPipelinesARM`
pub const CreateDataGraphPipelinesARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_PIPELINE_COMPILE_REQUIRED`
    pipeline_compile_required,
};

/// `vkCreateDataGraphPipelineSessionARM`
pub const CreateDataGraphPipelineSessionARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDataGraphPipelineSessionBindPointRequirementsARM`
pub const GetDataGraphPipelineSessionBindPointRequirementsARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDataGraphPipelineSessionBindPointRequirementsARM`
pub const GetDataGraphPipelineSessionBindPointRequirementsARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetDataGraphPipelineSessionBindPointRequirementsARM`
pub const GetDataGraphPipelineSessionBindPointRequirementsARMResult = struct {
    value: []raw.DataGraphPipelineSessionBindPointRequirementARM,
    status: GetDataGraphPipelineSessionBindPointRequirementsARMStatus,
};

/// `vkBindDataGraphPipelineSessionMemoryARM`
pub const BindDataGraphPipelineSessionMemoryARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDataGraphPipelineAvailablePropertiesARM`
pub const GetDataGraphPipelineAvailablePropertiesARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDataGraphPipelineAvailablePropertiesARM`
pub const GetDataGraphPipelineAvailablePropertiesARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetDataGraphPipelineAvailablePropertiesARM`
pub const GetDataGraphPipelineAvailablePropertiesARMResult = struct {
    value: []raw.DataGraphPipelinePropertyARM,
    status: GetDataGraphPipelineAvailablePropertiesARMStatus,
};

/// `vkGetDataGraphPipelinePropertiesARM`
pub const GetDataGraphPipelinePropertiesARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDataGraphPipelinePropertiesARM`
pub const GetDataGraphPipelinePropertiesARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};

/// `vkGetScreenBufferPropertiesQNX`
pub const GetScreenBufferPropertiesQNXError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetCalibratedTimestampsKHR`
pub const GetCalibratedTimestampsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateExternalComputeQueueNV`
pub const CreateExternalComputeQueueNVError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateIndirectCommandsLayoutEXT`
pub const CreateIndirectCommandsLayoutEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateIndirectExecutionSetEXT`
pub const CreateIndirectExecutionSetEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetDeviceFaultReportsKHR`
pub const GetDeviceFaultReportsKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDeviceFaultReportsKHR`
pub const GetDeviceFaultReportsKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
    /// `VK_TIMEOUT`
    timeout,
};

/// `vkGetDeviceFaultDebugInfoKHR`
pub const GetDeviceFaultDebugInfoKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_NOT_ENOUGH_SPACE_KHR`
    NotEnoughSpaceKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetDeviceFaultDebugInfoKHR`
pub const GetDeviceFaultDebugInfoKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};
/// `vkGetDeviceFaultDebugInfoKHR`
pub const GetDeviceFaultDebugInfoKHRResult = struct {
    value: raw.DeviceFaultDebugInfoKHR,
    status: GetDeviceFaultDebugInfoKHRStatus,
};

/// `vkGetMemoryMetalHandleEXT`
pub const GetMemoryMetalHandleEXTError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetMemoryMetalHandlePropertiesEXT`
pub const GetMemoryMetalHandlePropertiesEXTError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_INVALID_EXTERNAL_HANDLE`
    InvalidExternalHandle,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCreateShaderInstrumentationARM`
pub const CreateShaderInstrumentationARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkGetShaderInstrumentationValuesARM`
pub const GetShaderInstrumentationValuesARMError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};
/// `vkGetShaderInstrumentationValuesARM`
pub const GetShaderInstrumentationValuesARMStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_INCOMPLETE`
    incomplete,
};

/// `vkQueueSubmit`
pub const QueueSubmitError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkQueueWaitIdle`
pub const QueueWaitIdleError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkQueueBindSparse`
pub const QueueBindSparseError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkQueueSubmit2`
pub const QueueSubmit2Error = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkQueuePresentKHR`
pub const QueuePresentKHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_OUT_OF_DATE_KHR`
    OutOfDateKHR,
    /// `VK_ERROR_SURFACE_LOST_KHR`
    SurfaceLostKHR,
    /// `VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT`
    FullScreenExclusiveModeLostEXT,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    /// `VK_ERROR_PRESENT_TIMING_QUEUE_FULL_EXT`
    PresentTimingQueueFullEXT,
    CommandNotLoaded,
};
/// `vkQueuePresentKHR`
pub const QueuePresentKHRStatus = enum {
    /// `VK_SUCCESS`
    success,
    /// `VK_SUBOPTIMAL_KHR`
    suboptimal_khr,
};

/// `vkQueueSetPerformanceConfigurationINTEL`
pub const QueueSetPerformanceConfigurationINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkQueueSetPerfHintQCOM`
pub const QueueSetPerfHintQCOMError = error{
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkQueueSubmit2KHR`
pub const QueueSubmit2KHRError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_DEVICE_LOST`
    DeviceLost,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkBeginCommandBuffer`
pub const BeginCommandBufferError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkEndCommandBuffer`
pub const EndCommandBufferError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_INVALID_VIDEO_STD_PARAMETERS_KHR`
    InvalidVideoStdParametersKHR,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkResetCommandBuffer`
pub const ResetCommandBufferError = error{
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCmdBeginGpaSessionAMD`
pub const CmdBeginGpaSessionAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCmdEndGpaSessionAMD`
pub const CmdEndGpaSessionAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCmdBeginGpaSampleAMD`
pub const CmdBeginGpaSampleAMDError = error{
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_OUT_OF_DEVICE_MEMORY`
    OutOfDeviceMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCmdSetPerformanceMarkerINTEL`
pub const CmdSetPerformanceMarkerINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCmdSetPerformanceStreamMarkerINTEL`
pub const CmdSetPerformanceStreamMarkerINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

/// `vkCmdSetPerformanceOverrideINTEL`
pub const CmdSetPerformanceOverrideINTELError = error{
    /// `VK_ERROR_TOO_MANY_OBJECTS`
    TooManyObjects,
    /// `VK_ERROR_OUT_OF_HOST_MEMORY`
    OutOfHostMemory,
    /// `VK_ERROR_UNKNOWN`
    Unknown,
    /// `VK_ERROR_VALIDATION_FAILED`
    ValidationFailed,
    CommandNotLoaded,
};

pub fn BaseWrapper(comptime cfg: Config) type {
    return struct {
        dispatch: *const features.BaseDispatch(cfg),

        pub const Dispatch = features.BaseDispatch(cfg);
        pub const config = cfg;

        pub fn init(dispatch: *const Dispatch) @This() {
            return .{ .dispatch = dispatch };
        }

        /// `vkCreateInstance`
        pub fn createInstance(self: @This(), create_info: *const raw.InstanceCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateInstanceError!raw.Instance {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createInstance", "vkCreateInstance");
            const pfn = tbl(self.dispatch).createInstance orelse return error.CommandNotLoaded;
            var out: raw.Instance = undefined;
            const result = pfn(create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_layer_not_present => return error.LayerNotPresent,
                .error_extension_not_present => return error.ExtensionNotPresent,
                .error_incompatible_driver => return error.IncompatibleDriver,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkEnumerateInstanceExtensionProperties`
        pub fn enumerateInstanceExtensionProperties(self: @This(), layer_name: ?[:0]const u8, properties: []raw.ExtensionProperties) EnumerateInstanceExtensionPropertiesError!EnumerateInstanceExtensionPropertiesResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateInstanceExtensionProperties", "vkEnumerateInstanceExtensionProperties");
            const pfn = tbl(self.dispatch).enumerateInstanceExtensionProperties orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(if (layer_name) |v| v.ptr else null, &count, properties.ptr);
            const status: EnumerateInstanceExtensionPropertiesStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_layer_not_present => return error.LayerNotPresent,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkEnumerateInstanceExtensionProperties`
        pub fn enumerateInstanceExtensionPropertiesAlloc(self: @This(), gpa: Allocator, layer_name: ?[:0]const u8) (EnumerateInstanceExtensionPropertiesError || Allocator.Error)![]raw.ExtensionProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateInstanceExtensionProperties", "vkEnumerateInstanceExtensionProperties");
            const pfn = tbl(self.dispatch).enumerateInstanceExtensionProperties orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(if (layer_name) |v| v.ptr else null, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_layer_not_present => return error.LayerNotPresent,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.ExtensionProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(if (layer_name) |v| v.ptr else null, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_layer_not_present => return error.LayerNotPresent,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkEnumerateInstanceLayerProperties`
        pub fn enumerateInstanceLayerProperties(self: @This(), properties: []raw.LayerProperties) EnumerateInstanceLayerPropertiesError!EnumerateInstanceLayerPropertiesResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateInstanceLayerProperties", "vkEnumerateInstanceLayerProperties");
            const pfn = tbl(self.dispatch).enumerateInstanceLayerProperties orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(&count, properties.ptr);
            const status: EnumerateInstanceLayerPropertiesStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkEnumerateInstanceLayerProperties`
        pub fn enumerateInstanceLayerPropertiesAlloc(self: @This(), gpa: Allocator) (EnumerateInstanceLayerPropertiesError || Allocator.Error)![]raw.LayerProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateInstanceLayerProperties", "vkEnumerateInstanceLayerProperties");
            const pfn = tbl(self.dispatch).enumerateInstanceLayerProperties orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(&count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.LayerProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(&n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkEnumerateInstanceVersion`
        pub fn enumerateInstanceVersion(self: @This()) EnumerateInstanceVersionError!u32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateInstanceVersion", "vkEnumerateInstanceVersion");
            const pfn = tbl(self.dispatch).enumerateInstanceVersion orelse return error.CommandNotLoaded;
            var out: u32 = undefined;
            const result = pfn(&out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }
    };
}

pub fn Instance(comptime cfg: Config) type {
    return struct {
        handle: raw.Instance,
        dispatch: *const features.InstanceDispatch(cfg),

        pub const Dispatch = features.InstanceDispatch(cfg);
        pub const config = cfg;

        pub fn init(handle: raw.Instance, dispatch: *const Dispatch) @This() {
            return .{ .handle = handle, .dispatch = dispatch };
        }

        pub inline fn physicalDeviceProxy(self: @This(), handle: raw.PhysicalDevice) PhysicalDevice(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        /// `vkDestroyInstance`
        pub inline fn destroyInstance(self: @This(), allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyInstance", "vkDestroyInstance");
            const pfn = tbl(self.dispatch).destroyInstance.?;
            pfn(self.handle, allocator);
        }

        /// `vkEnumeratePhysicalDevices`
        pub fn enumeratePhysicalDevices(self: @This(), physical_devices: []raw.PhysicalDevice) EnumeratePhysicalDevicesError!EnumeratePhysicalDevicesResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDevices", "vkEnumeratePhysicalDevices");
            const pfn = tbl(self.dispatch).enumeratePhysicalDevices orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(physical_devices.len);
            const result = pfn(self.handle, &count, physical_devices.ptr);
            const status: EnumeratePhysicalDevicesStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = physical_devices[0..count], .status = status };
        }

        /// `vkEnumeratePhysicalDevices`
        pub fn enumeratePhysicalDevicesAlloc(self: @This(), gpa: Allocator) (EnumeratePhysicalDevicesError || Allocator.Error)![]raw.PhysicalDevice {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDevices", "vkEnumeratePhysicalDevices");
            const pfn = tbl(self.dispatch).enumeratePhysicalDevices orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PhysicalDevice, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetInstanceProcAddr`
        pub inline fn getInstanceProcAddr(self: @This(), name: [:0]const u8) ?raw.PfnVoidFunction {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getInstanceProcAddr", "vkGetInstanceProcAddr");
            const pfn = tbl(self.dispatch).getInstanceProcAddr.?;
            return pfn(self.handle, name.ptr);
        }

        /// `vkGetDeviceProcAddr`
        pub inline fn getDeviceProcAddr(self: @This(), device: raw.Device, name: [:0]const u8) ?raw.PfnVoidFunction {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceProcAddr", "vkGetDeviceProcAddr");
            const pfn = tbl(self.dispatch).getDeviceProcAddr.?;
            return pfn(device, name.ptr);
        }

        /// `vkEnumeratePhysicalDeviceGroups`
        pub fn enumeratePhysicalDeviceGroups(self: @This(), physical_device_group_properties: []raw.PhysicalDeviceGroupProperties) EnumeratePhysicalDeviceGroupsError!EnumeratePhysicalDeviceGroupsResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceGroups", "vkEnumeratePhysicalDeviceGroups");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceGroups orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(physical_device_group_properties.len);
            const result = pfn(self.handle, &count, physical_device_group_properties.ptr);
            const status: EnumeratePhysicalDeviceGroupsStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = physical_device_group_properties[0..count], .status = status };
        }

        /// `vkEnumeratePhysicalDeviceGroups`
        pub fn enumeratePhysicalDeviceGroupsAlloc(self: @This(), gpa: Allocator) (EnumeratePhysicalDeviceGroupsError || Allocator.Error)![]raw.PhysicalDeviceGroupProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceGroups", "vkEnumeratePhysicalDeviceGroups");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceGroups orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PhysicalDeviceGroupProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkDestroySurfaceKHR`
        pub inline fn destroySurfaceKHR(self: @This(), surface: raw.SurfaceKHR, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroySurfaceKHR", "vkDestroySurfaceKHR");
            const pfn = tbl(self.dispatch).destroySurfaceKHR.?;
            pfn(self.handle, surface, allocator);
        }

        /// `vkCreateDisplayPlaneSurfaceKHR`
        pub fn createDisplayPlaneSurfaceKHR(self: @This(), create_info: *const raw.DisplaySurfaceCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateDisplayPlaneSurfaceKHRError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDisplayPlaneSurfaceKHR", "vkCreateDisplayPlaneSurfaceKHR");
            const pfn = tbl(self.dispatch).createDisplayPlaneSurfaceKHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateXlibSurfaceKHR`
        pub fn createXlibSurfaceKHR(self: @This(), create_info: *const raw.XlibSurfaceCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateXlibSurfaceKHRError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createXlibSurfaceKHR", "vkCreateXlibSurfaceKHR");
            const pfn = tbl(self.dispatch).createXlibSurfaceKHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateXcbSurfaceKHR`
        pub fn createXcbSurfaceKHR(self: @This(), create_info: *const raw.XcbSurfaceCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateXcbSurfaceKHRError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createXcbSurfaceKHR", "vkCreateXcbSurfaceKHR");
            const pfn = tbl(self.dispatch).createXcbSurfaceKHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateWaylandSurfaceKHR`
        pub fn createWaylandSurfaceKHR(self: @This(), create_info: *const raw.WaylandSurfaceCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateWaylandSurfaceKHRError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createWaylandSurfaceKHR", "vkCreateWaylandSurfaceKHR");
            const pfn = tbl(self.dispatch).createWaylandSurfaceKHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateAndroidSurfaceKHR`
        pub fn createAndroidSurfaceKHR(self: @This(), create_info: *const raw.AndroidSurfaceCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateAndroidSurfaceKHRError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createAndroidSurfaceKHR", "vkCreateAndroidSurfaceKHR");
            const pfn = tbl(self.dispatch).createAndroidSurfaceKHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_native_window_in_use_khr => return error.NativeWindowInUseKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateWin32SurfaceKHR`
        pub fn createWin32SurfaceKHR(self: @This(), create_info: *const raw.Win32SurfaceCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateWin32SurfaceKHRError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createWin32SurfaceKHR", "vkCreateWin32SurfaceKHR");
            const pfn = tbl(self.dispatch).createWin32SurfaceKHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateDebugReportCallbackEXT`
        pub fn createDebugReportCallbackEXT(self: @This(), create_info: *const raw.DebugReportCallbackCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateDebugReportCallbackEXTError!raw.DebugReportCallbackEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDebugReportCallbackEXT", "vkCreateDebugReportCallbackEXT");
            const pfn = tbl(self.dispatch).createDebugReportCallbackEXT orelse return error.CommandNotLoaded;
            var out: raw.DebugReportCallbackEXT = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyDebugReportCallbackEXT`
        pub inline fn destroyDebugReportCallbackEXT(self: @This(), callback: raw.DebugReportCallbackEXT, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDebugReportCallbackEXT", "vkDestroyDebugReportCallbackEXT");
            const pfn = tbl(self.dispatch).destroyDebugReportCallbackEXT.?;
            pfn(self.handle, callback, allocator);
        }

        /// `vkDebugReportMessageEXT`
        pub inline fn debugReportMessageEXT(self: @This(), flags: raw.DebugReportFlagsEXT, object_type: raw.DebugReportObjectTypeEXT, object: u64, location: usize, message_code: i32, layer_prefix: [:0]const u8, message: [:0]const u8) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "debugReportMessageEXT", "vkDebugReportMessageEXT");
            const pfn = tbl(self.dispatch).debugReportMessageEXT.?;
            pfn(self.handle, flags, object_type, object, location, message_code, layer_prefix.ptr, message.ptr);
        }

        /// `vkCreateStreamDescriptorSurfaceGGP`
        pub fn createStreamDescriptorSurfaceGGP(self: @This(), create_info: *const raw.StreamDescriptorSurfaceCreateInfoGGP, allocator: ?*const raw.AllocationCallbacks) CreateStreamDescriptorSurfaceGGPError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createStreamDescriptorSurfaceGGP", "vkCreateStreamDescriptorSurfaceGGP");
            const pfn = tbl(self.dispatch).createStreamDescriptorSurfaceGGP orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_native_window_in_use_khr => return error.NativeWindowInUseKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateViSurfaceNN`
        pub fn createViSurfaceNN(self: @This(), create_info: *const raw.ViSurfaceCreateInfoNN, allocator: ?*const raw.AllocationCallbacks) CreateViSurfaceNNError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createViSurfaceNN", "vkCreateViSurfaceNN");
            const pfn = tbl(self.dispatch).createViSurfaceNN orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_native_window_in_use_khr => return error.NativeWindowInUseKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkEnumeratePhysicalDeviceGroupsKHR`
        pub fn enumeratePhysicalDeviceGroupsKHR(self: @This(), physical_device_group_properties: []raw.PhysicalDeviceGroupProperties) EnumeratePhysicalDeviceGroupsKHRError!EnumeratePhysicalDeviceGroupsKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceGroupsKHR", "vkEnumeratePhysicalDeviceGroupsKHR");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceGroupsKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(physical_device_group_properties.len);
            const result = pfn(self.handle, &count, physical_device_group_properties.ptr);
            const status: EnumeratePhysicalDeviceGroupsKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = physical_device_group_properties[0..count], .status = status };
        }

        /// `vkEnumeratePhysicalDeviceGroupsKHR`
        pub fn enumeratePhysicalDeviceGroupsKHRAlloc(self: @This(), gpa: Allocator) (EnumeratePhysicalDeviceGroupsKHRError || Allocator.Error)![]raw.PhysicalDeviceGroupProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceGroupsKHR", "vkEnumeratePhysicalDeviceGroupsKHR");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceGroupsKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PhysicalDeviceGroupProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkCreateIOSSurfaceMVK`
        pub fn createIOSSurfaceMVK(self: @This(), create_info: *const raw.IOSSurfaceCreateInfoMVK, allocator: ?*const raw.AllocationCallbacks) CreateIOSSurfaceMVKError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createIOSSurfaceMVK", "vkCreateIOSSurfaceMVK");
            const pfn = tbl(self.dispatch).createIOSSurfaceMVK orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_native_window_in_use_khr => return error.NativeWindowInUseKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateMacOSSurfaceMVK`
        pub fn createMacOSSurfaceMVK(self: @This(), create_info: *const raw.MacOSSurfaceCreateInfoMVK, allocator: ?*const raw.AllocationCallbacks) CreateMacOSSurfaceMVKError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createMacOSSurfaceMVK", "vkCreateMacOSSurfaceMVK");
            const pfn = tbl(self.dispatch).createMacOSSurfaceMVK orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_native_window_in_use_khr => return error.NativeWindowInUseKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateDebugUtilsMessengerEXT`
        pub fn createDebugUtilsMessengerEXT(self: @This(), create_info: *const raw.DebugUtilsMessengerCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateDebugUtilsMessengerEXTError!raw.DebugUtilsMessengerEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDebugUtilsMessengerEXT", "vkCreateDebugUtilsMessengerEXT");
            const pfn = tbl(self.dispatch).createDebugUtilsMessengerEXT orelse return error.CommandNotLoaded;
            var out: raw.DebugUtilsMessengerEXT = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyDebugUtilsMessengerEXT`
        pub inline fn destroyDebugUtilsMessengerEXT(self: @This(), messenger: raw.DebugUtilsMessengerEXT, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDebugUtilsMessengerEXT", "vkDestroyDebugUtilsMessengerEXT");
            const pfn = tbl(self.dispatch).destroyDebugUtilsMessengerEXT.?;
            pfn(self.handle, messenger, allocator);
        }

        /// `vkSubmitDebugUtilsMessageEXT`
        pub inline fn submitDebugUtilsMessageEXT(self: @This(), message_severity: raw.DebugUtilsMessageSeverityFlagBitsEXT, message_types: raw.DebugUtilsMessageTypeFlagsEXT, callback_data: *const raw.DebugUtilsMessengerCallbackDataEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "submitDebugUtilsMessageEXT", "vkSubmitDebugUtilsMessageEXT");
            const pfn = tbl(self.dispatch).submitDebugUtilsMessageEXT.?;
            pfn(self.handle, message_severity, message_types, callback_data);
        }

        /// `vkCreateImagePipeSurfaceFUCHSIA`
        pub fn createImagePipeSurfaceFUCHSIA(self: @This(), create_info: *const raw.ImagePipeSurfaceCreateInfoFUCHSIA, allocator: ?*const raw.AllocationCallbacks) CreateImagePipeSurfaceFUCHSIAError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createImagePipeSurfaceFUCHSIA", "vkCreateImagePipeSurfaceFUCHSIA");
            const pfn = tbl(self.dispatch).createImagePipeSurfaceFUCHSIA orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateMetalSurfaceEXT`
        pub fn createMetalSurfaceEXT(self: @This(), create_info: *const raw.MetalSurfaceCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateMetalSurfaceEXTError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createMetalSurfaceEXT", "vkCreateMetalSurfaceEXT");
            const pfn = tbl(self.dispatch).createMetalSurfaceEXT orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_native_window_in_use_khr => return error.NativeWindowInUseKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateHeadlessSurfaceEXT`
        pub fn createHeadlessSurfaceEXT(self: @This(), create_info: *const raw.HeadlessSurfaceCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateHeadlessSurfaceEXTError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createHeadlessSurfaceEXT", "vkCreateHeadlessSurfaceEXT");
            const pfn = tbl(self.dispatch).createHeadlessSurfaceEXT orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateDirectFBSurfaceEXT`
        pub fn createDirectFBSurfaceEXT(self: @This(), create_info: *const raw.DirectFBSurfaceCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateDirectFBSurfaceEXTError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDirectFBSurfaceEXT", "vkCreateDirectFBSurfaceEXT");
            const pfn = tbl(self.dispatch).createDirectFBSurfaceEXT orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateScreenSurfaceQNX`
        pub fn createScreenSurfaceQNX(self: @This(), create_info: *const raw.ScreenSurfaceCreateInfoQNX, allocator: ?*const raw.AllocationCallbacks) CreateScreenSurfaceQNXError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createScreenSurfaceQNX", "vkCreateScreenSurfaceQNX");
            const pfn = tbl(self.dispatch).createScreenSurfaceQNX orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateSurfaceOHOS`
        pub fn createSurfaceOHOS(self: @This(), create_info: *const raw.SurfaceCreateInfoOHOS, allocator: ?*const raw.AllocationCallbacks) CreateSurfaceOHOSError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createSurfaceOHOS", "vkCreateSurfaceOHOS");
            const pfn = tbl(self.dispatch).createSurfaceOHOS orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateUbmSurfaceSEC`
        pub fn createUbmSurfaceSEC(self: @This(), create_info: *const raw.UbmSurfaceCreateInfoSEC, allocator: ?*const raw.AllocationCallbacks) CreateUbmSurfaceSECError!raw.SurfaceKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createUbmSurfaceSEC", "vkCreateUbmSurfaceSEC");
            const pfn = tbl(self.dispatch).createUbmSurfaceSEC orelse return error.CommandNotLoaded;
            var out: raw.SurfaceKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }
    };
}

pub fn PhysicalDevice(comptime cfg: Config) type {
    return struct {
        handle: raw.PhysicalDevice,
        dispatch: *const features.InstanceDispatch(cfg),

        pub const Dispatch = features.InstanceDispatch(cfg);
        pub const config = cfg;

        pub fn init(handle: raw.PhysicalDevice, dispatch: *const Dispatch) @This() {
            return .{ .handle = handle, .dispatch = dispatch };
        }

        pub inline fn instanceProxy(self: @This(), handle: raw.Instance) Instance(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        /// `vkGetPhysicalDeviceFeatures`
        pub fn getPhysicalDeviceFeatures(self: @This()) raw.PhysicalDeviceFeatures {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFeatures", "vkGetPhysicalDeviceFeatures");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFeatures.?;
            var out: raw.PhysicalDeviceFeatures = undefined;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceFormatProperties`
        pub fn getPhysicalDeviceFormatProperties(self: @This(), format: raw.Format) raw.FormatProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFormatProperties", "vkGetPhysicalDeviceFormatProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFormatProperties.?;
            var out: raw.FormatProperties = undefined;
            pfn(self.handle, format, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceImageFormatProperties`
        pub fn getPhysicalDeviceImageFormatProperties(self: @This(), format: raw.Format, @"type": raw.ImageType, tiling: raw.ImageTiling, usage: raw.ImageUsageFlags, flags: raw.ImageCreateFlags) GetPhysicalDeviceImageFormatPropertiesError!raw.ImageFormatProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceImageFormatProperties", "vkGetPhysicalDeviceImageFormatProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceImageFormatProperties orelse return error.CommandNotLoaded;
            var out: raw.ImageFormatProperties = undefined;
            const result = pfn(self.handle, format, @"type", tiling, usage, flags, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceProperties`
        pub fn getPhysicalDeviceProperties(self: @This()) raw.PhysicalDeviceProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceProperties", "vkGetPhysicalDeviceProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceProperties.?;
            var out: raw.PhysicalDeviceProperties = undefined;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceQueueFamilyProperties`
        pub fn getPhysicalDeviceQueueFamilyProperties(self: @This(), queue_family_properties: []raw.QueueFamilyProperties) []raw.QueueFamilyProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyProperties", "vkGetPhysicalDeviceQueueFamilyProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyProperties.?;
            var count: u32 = @intCast(queue_family_properties.len);
            pfn(self.handle, &count, queue_family_properties.ptr);
            return queue_family_properties[0..count];
        }

        /// `vkGetPhysicalDeviceQueueFamilyProperties`
        pub fn getPhysicalDeviceQueueFamilyPropertiesAlloc(self: @This(), gpa: Allocator) Allocator.Error![]raw.QueueFamilyProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyProperties", "vkGetPhysicalDeviceQueueFamilyProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyProperties.?;
            var count: u32 = 0;
            pfn(self.handle, &count, null);
            const buf = try gpa.alloc(raw.QueueFamilyProperties, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetPhysicalDeviceMemoryProperties`
        pub fn getPhysicalDeviceMemoryProperties(self: @This()) raw.PhysicalDeviceMemoryProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceMemoryProperties", "vkGetPhysicalDeviceMemoryProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceMemoryProperties.?;
            var out: raw.PhysicalDeviceMemoryProperties = undefined;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkCreateDevice`
        pub fn createDevice(self: @This(), create_info: *const raw.DeviceCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateDeviceError!raw.Device {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDevice", "vkCreateDevice");
            const pfn = tbl(self.dispatch).createDevice orelse return error.CommandNotLoaded;
            var out: raw.Device = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_extension_not_present => return error.ExtensionNotPresent,
                .error_feature_not_present => return error.FeatureNotPresent,
                .error_too_many_objects => return error.TooManyObjects,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkEnumerateDeviceExtensionProperties`
        pub fn enumerateDeviceExtensionProperties(self: @This(), layer_name: ?[:0]const u8, properties: []raw.ExtensionProperties) EnumerateDeviceExtensionPropertiesError!EnumerateDeviceExtensionPropertiesResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateDeviceExtensionProperties", "vkEnumerateDeviceExtensionProperties");
            const pfn = tbl(self.dispatch).enumerateDeviceExtensionProperties orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, if (layer_name) |v| v.ptr else null, &count, properties.ptr);
            const status: EnumerateDeviceExtensionPropertiesStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_layer_not_present => return error.LayerNotPresent,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkEnumerateDeviceExtensionProperties`
        pub fn enumerateDeviceExtensionPropertiesAlloc(self: @This(), gpa: Allocator, layer_name: ?[:0]const u8) (EnumerateDeviceExtensionPropertiesError || Allocator.Error)![]raw.ExtensionProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateDeviceExtensionProperties", "vkEnumerateDeviceExtensionProperties");
            const pfn = tbl(self.dispatch).enumerateDeviceExtensionProperties orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, if (layer_name) |v| v.ptr else null, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_layer_not_present => return error.LayerNotPresent,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.ExtensionProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, if (layer_name) |v| v.ptr else null, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_layer_not_present => return error.LayerNotPresent,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkEnumerateDeviceLayerProperties`
        pub fn enumerateDeviceLayerProperties(self: @This(), properties: []raw.LayerProperties) EnumerateDeviceLayerPropertiesError!EnumerateDeviceLayerPropertiesResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateDeviceLayerProperties", "vkEnumerateDeviceLayerProperties");
            const pfn = tbl(self.dispatch).enumerateDeviceLayerProperties orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: EnumerateDeviceLayerPropertiesStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkEnumerateDeviceLayerProperties`
        pub fn enumerateDeviceLayerPropertiesAlloc(self: @This(), gpa: Allocator) (EnumerateDeviceLayerPropertiesError || Allocator.Error)![]raw.LayerProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumerateDeviceLayerProperties", "vkEnumerateDeviceLayerProperties");
            const pfn = tbl(self.dispatch).enumerateDeviceLayerProperties orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.LayerProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceSparseImageFormatProperties`
        pub fn getPhysicalDeviceSparseImageFormatProperties(self: @This(), format: raw.Format, @"type": raw.ImageType, samples: raw.SampleCountFlagBits, usage: raw.ImageUsageFlags, tiling: raw.ImageTiling, properties: []raw.SparseImageFormatProperties) []raw.SparseImageFormatProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSparseImageFormatProperties", "vkGetPhysicalDeviceSparseImageFormatProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSparseImageFormatProperties.?;
            var count: u32 = @intCast(properties.len);
            pfn(self.handle, format, @"type", samples, usage, tiling, &count, properties.ptr);
            return properties[0..count];
        }

        /// `vkGetPhysicalDeviceSparseImageFormatProperties`
        pub fn getPhysicalDeviceSparseImageFormatPropertiesAlloc(self: @This(), gpa: Allocator, format: raw.Format, @"type": raw.ImageType, samples: raw.SampleCountFlagBits, usage: raw.ImageUsageFlags, tiling: raw.ImageTiling) Allocator.Error![]raw.SparseImageFormatProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSparseImageFormatProperties", "vkGetPhysicalDeviceSparseImageFormatProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSparseImageFormatProperties.?;
            var count: u32 = 0;
            pfn(self.handle, format, @"type", samples, usage, tiling, &count, null);
            const buf = try gpa.alloc(raw.SparseImageFormatProperties, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, format, @"type", samples, usage, tiling, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetPhysicalDeviceFeatures2`
        pub fn getPhysicalDeviceFeatures2(self: @This()) raw.PhysicalDeviceFeatures2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFeatures2", "vkGetPhysicalDeviceFeatures2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFeatures2.?;
            var out: raw.PhysicalDeviceFeatures2 = undefined;
            out.s_type = .physical_device_features_2;
            out.p_next = null;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceFeatures2`
        pub fn getPhysicalDeviceFeatures2Into(self: @This(), out: *raw.PhysicalDeviceFeatures2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFeatures2", "vkGetPhysicalDeviceFeatures2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFeatures2.?;
            pfn(self.handle, out);
        }
        /// `vkGetPhysicalDeviceProperties2`
        pub fn getPhysicalDeviceProperties2(self: @This()) raw.PhysicalDeviceProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceProperties2", "vkGetPhysicalDeviceProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceProperties2.?;
            var out: raw.PhysicalDeviceProperties2 = undefined;
            out.s_type = .physical_device_properties_2;
            out.p_next = null;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceProperties2`
        pub fn getPhysicalDeviceProperties2Into(self: @This(), out: *raw.PhysicalDeviceProperties2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceProperties2", "vkGetPhysicalDeviceProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceProperties2.?;
            pfn(self.handle, out);
        }
        /// `vkGetPhysicalDeviceFormatProperties2`
        pub fn getPhysicalDeviceFormatProperties2(self: @This(), format: raw.Format) raw.FormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFormatProperties2", "vkGetPhysicalDeviceFormatProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFormatProperties2.?;
            var out: raw.FormatProperties2 = undefined;
            out.s_type = .format_properties_2;
            out.p_next = null;
            pfn(self.handle, format, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceFormatProperties2`
        pub fn getPhysicalDeviceFormatProperties2Into(self: @This(), format: raw.Format, out: *raw.FormatProperties2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFormatProperties2", "vkGetPhysicalDeviceFormatProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFormatProperties2.?;
            pfn(self.handle, format, out);
        }
        /// `vkGetPhysicalDeviceImageFormatProperties2`
        pub fn getPhysicalDeviceImageFormatProperties2(self: @This(), image_format_info: *const raw.PhysicalDeviceImageFormatInfo2) GetPhysicalDeviceImageFormatProperties2Error!raw.ImageFormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceImageFormatProperties2", "vkGetPhysicalDeviceImageFormatProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceImageFormatProperties2 orelse return error.CommandNotLoaded;
            var out: raw.ImageFormatProperties2 = undefined;
            out.s_type = .image_format_properties_2;
            out.p_next = null;
            const result = pfn(self.handle, image_format_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_image_usage_not_supported_khr => return error.ImageUsageNotSupportedKHR,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceImageFormatProperties2`
        pub fn getPhysicalDeviceImageFormatProperties2Into(self: @This(), image_format_info: *const raw.PhysicalDeviceImageFormatInfo2, out: *raw.ImageFormatProperties2) GetPhysicalDeviceImageFormatProperties2Error!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceImageFormatProperties2", "vkGetPhysicalDeviceImageFormatProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceImageFormatProperties2 orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, image_format_info, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_image_usage_not_supported_khr => return error.ImageUsageNotSupportedKHR,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetPhysicalDeviceQueueFamilyProperties2`
        pub fn getPhysicalDeviceQueueFamilyProperties2(self: @This(), queue_family_properties: []raw.QueueFamilyProperties2) []raw.QueueFamilyProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyProperties2", "vkGetPhysicalDeviceQueueFamilyProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyProperties2.?;
            var count: u32 = @intCast(queue_family_properties.len);
            pfn(self.handle, &count, queue_family_properties.ptr);
            return queue_family_properties[0..count];
        }

        /// `vkGetPhysicalDeviceQueueFamilyProperties2`
        pub fn getPhysicalDeviceQueueFamilyProperties2Alloc(self: @This(), gpa: Allocator) Allocator.Error![]raw.QueueFamilyProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyProperties2", "vkGetPhysicalDeviceQueueFamilyProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyProperties2.?;
            var count: u32 = 0;
            pfn(self.handle, &count, null);
            const buf = try gpa.alloc(raw.QueueFamilyProperties2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetPhysicalDeviceMemoryProperties2`
        pub fn getPhysicalDeviceMemoryProperties2(self: @This()) raw.PhysicalDeviceMemoryProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceMemoryProperties2", "vkGetPhysicalDeviceMemoryProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceMemoryProperties2.?;
            var out: raw.PhysicalDeviceMemoryProperties2 = undefined;
            out.s_type = .physical_device_memory_properties_2;
            out.p_next = null;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceMemoryProperties2`
        pub fn getPhysicalDeviceMemoryProperties2Into(self: @This(), out: *raw.PhysicalDeviceMemoryProperties2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceMemoryProperties2", "vkGetPhysicalDeviceMemoryProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceMemoryProperties2.?;
            pfn(self.handle, out);
        }
        /// `vkGetPhysicalDeviceSparseImageFormatProperties2`
        pub fn getPhysicalDeviceSparseImageFormatProperties2(self: @This(), format_info: *const raw.PhysicalDeviceSparseImageFormatInfo2, properties: []raw.SparseImageFormatProperties2) []raw.SparseImageFormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSparseImageFormatProperties2", "vkGetPhysicalDeviceSparseImageFormatProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSparseImageFormatProperties2.?;
            var count: u32 = @intCast(properties.len);
            pfn(self.handle, format_info, &count, properties.ptr);
            return properties[0..count];
        }

        /// `vkGetPhysicalDeviceSparseImageFormatProperties2`
        pub fn getPhysicalDeviceSparseImageFormatProperties2Alloc(self: @This(), gpa: Allocator, format_info: *const raw.PhysicalDeviceSparseImageFormatInfo2) Allocator.Error![]raw.SparseImageFormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSparseImageFormatProperties2", "vkGetPhysicalDeviceSparseImageFormatProperties2");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSparseImageFormatProperties2.?;
            var count: u32 = 0;
            pfn(self.handle, format_info, &count, null);
            const buf = try gpa.alloc(raw.SparseImageFormatProperties2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, format_info, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetPhysicalDeviceExternalBufferProperties`
        pub fn getPhysicalDeviceExternalBufferProperties(self: @This(), external_buffer_info: *const raw.PhysicalDeviceExternalBufferInfo) raw.ExternalBufferProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalBufferProperties", "vkGetPhysicalDeviceExternalBufferProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalBufferProperties.?;
            var out: raw.ExternalBufferProperties = undefined;
            out.s_type = .external_buffer_properties;
            out.p_next = null;
            pfn(self.handle, external_buffer_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceExternalBufferProperties`
        pub fn getPhysicalDeviceExternalBufferPropertiesInto(self: @This(), external_buffer_info: *const raw.PhysicalDeviceExternalBufferInfo, out: *raw.ExternalBufferProperties) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalBufferProperties", "vkGetPhysicalDeviceExternalBufferProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalBufferProperties.?;
            pfn(self.handle, external_buffer_info, out);
        }
        /// `vkGetPhysicalDeviceExternalFenceProperties`
        pub fn getPhysicalDeviceExternalFenceProperties(self: @This(), external_fence_info: *const raw.PhysicalDeviceExternalFenceInfo) raw.ExternalFenceProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalFenceProperties", "vkGetPhysicalDeviceExternalFenceProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalFenceProperties.?;
            var out: raw.ExternalFenceProperties = undefined;
            out.s_type = .external_fence_properties;
            out.p_next = null;
            pfn(self.handle, external_fence_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceExternalFenceProperties`
        pub fn getPhysicalDeviceExternalFencePropertiesInto(self: @This(), external_fence_info: *const raw.PhysicalDeviceExternalFenceInfo, out: *raw.ExternalFenceProperties) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalFenceProperties", "vkGetPhysicalDeviceExternalFenceProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalFenceProperties.?;
            pfn(self.handle, external_fence_info, out);
        }
        /// `vkGetPhysicalDeviceExternalSemaphoreProperties`
        pub fn getPhysicalDeviceExternalSemaphoreProperties(self: @This(), external_semaphore_info: *const raw.PhysicalDeviceExternalSemaphoreInfo) raw.ExternalSemaphoreProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalSemaphoreProperties", "vkGetPhysicalDeviceExternalSemaphoreProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalSemaphoreProperties.?;
            var out: raw.ExternalSemaphoreProperties = undefined;
            out.s_type = .external_semaphore_properties;
            out.p_next = null;
            pfn(self.handle, external_semaphore_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceExternalSemaphoreProperties`
        pub fn getPhysicalDeviceExternalSemaphorePropertiesInto(self: @This(), external_semaphore_info: *const raw.PhysicalDeviceExternalSemaphoreInfo, out: *raw.ExternalSemaphoreProperties) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalSemaphoreProperties", "vkGetPhysicalDeviceExternalSemaphoreProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalSemaphoreProperties.?;
            pfn(self.handle, external_semaphore_info, out);
        }
        /// `vkGetPhysicalDeviceToolProperties`
        pub fn getPhysicalDeviceToolProperties(self: @This(), tool_properties: []raw.PhysicalDeviceToolProperties) GetPhysicalDeviceToolPropertiesError!GetPhysicalDeviceToolPropertiesResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceToolProperties", "vkGetPhysicalDeviceToolProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceToolProperties orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(tool_properties.len);
            const result = pfn(self.handle, &count, tool_properties.ptr);
            const status: GetPhysicalDeviceToolPropertiesStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = tool_properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceToolProperties`
        pub fn getPhysicalDeviceToolPropertiesAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceToolPropertiesError || Allocator.Error)![]raw.PhysicalDeviceToolProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceToolProperties", "vkGetPhysicalDeviceToolProperties");
            const pfn = tbl(self.dispatch).getPhysicalDeviceToolProperties orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PhysicalDeviceToolProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceSurfaceSupportKHR`
        pub fn getPhysicalDeviceSurfaceSupportKHR(self: @This(), queue_family_index: u32, surface: raw.SurfaceKHR) GetPhysicalDeviceSurfaceSupportKHRError!raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceSupportKHR", "vkGetPhysicalDeviceSurfaceSupportKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceSupportKHR orelse return error.CommandNotLoaded;
            var out: raw.Bool32 = undefined;
            const result = pfn(self.handle, queue_family_index, surface, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceSurfaceCapabilitiesKHR`
        pub fn getPhysicalDeviceSurfaceCapabilitiesKHR(self: @This(), surface: raw.SurfaceKHR) GetPhysicalDeviceSurfaceCapabilitiesKHRError!raw.SurfaceCapabilitiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceCapabilitiesKHR", "vkGetPhysicalDeviceSurfaceCapabilitiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceCapabilitiesKHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceCapabilitiesKHR = undefined;
            const result = pfn(self.handle, surface, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceSurfaceFormatsKHR`
        pub fn getPhysicalDeviceSurfaceFormatsKHR(self: @This(), surface: raw.SurfaceKHR, surface_formats: []raw.SurfaceFormatKHR) GetPhysicalDeviceSurfaceFormatsKHRError!GetPhysicalDeviceSurfaceFormatsKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceFormatsKHR", "vkGetPhysicalDeviceSurfaceFormatsKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceFormatsKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(surface_formats.len);
            const result = pfn(self.handle, surface, &count, surface_formats.ptr);
            const status: GetPhysicalDeviceSurfaceFormatsKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = surface_formats[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceSurfaceFormatsKHR`
        pub fn getPhysicalDeviceSurfaceFormatsKHRAlloc(self: @This(), gpa: Allocator, surface: raw.SurfaceKHR) (GetPhysicalDeviceSurfaceFormatsKHRError || Allocator.Error)![]raw.SurfaceFormatKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceFormatsKHR", "vkGetPhysicalDeviceSurfaceFormatsKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceFormatsKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, surface, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.SurfaceFormatKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, surface, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceSurfacePresentModesKHR`
        pub fn getPhysicalDeviceSurfacePresentModesKHR(self: @This(), surface: raw.SurfaceKHR, present_modes: []raw.PresentModeKHR) GetPhysicalDeviceSurfacePresentModesKHRError!GetPhysicalDeviceSurfacePresentModesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfacePresentModesKHR", "vkGetPhysicalDeviceSurfacePresentModesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfacePresentModesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(present_modes.len);
            const result = pfn(self.handle, surface, &count, present_modes.ptr);
            const status: GetPhysicalDeviceSurfacePresentModesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = present_modes[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceSurfacePresentModesKHR`
        pub fn getPhysicalDeviceSurfacePresentModesKHRAlloc(self: @This(), gpa: Allocator, surface: raw.SurfaceKHR) (GetPhysicalDeviceSurfacePresentModesKHRError || Allocator.Error)![]raw.PresentModeKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfacePresentModesKHR", "vkGetPhysicalDeviceSurfacePresentModesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfacePresentModesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, surface, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PresentModeKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, surface, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDevicePresentRectanglesKHR`
        pub fn getPhysicalDevicePresentRectanglesKHR(self: @This(), surface: raw.SurfaceKHR, rects: []raw.Rect2D) GetPhysicalDevicePresentRectanglesKHRError!GetPhysicalDevicePresentRectanglesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDevicePresentRectanglesKHR", "vkGetPhysicalDevicePresentRectanglesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDevicePresentRectanglesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(rects.len);
            const result = pfn(self.handle, surface, &count, rects.ptr);
            const status: GetPhysicalDevicePresentRectanglesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = rects[0..count], .status = status };
        }

        /// `vkGetPhysicalDevicePresentRectanglesKHR`
        pub fn getPhysicalDevicePresentRectanglesKHRAlloc(self: @This(), gpa: Allocator, surface: raw.SurfaceKHR) (GetPhysicalDevicePresentRectanglesKHRError || Allocator.Error)![]raw.Rect2D {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDevicePresentRectanglesKHR", "vkGetPhysicalDevicePresentRectanglesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDevicePresentRectanglesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, surface, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.Rect2D, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, surface, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceDisplayPropertiesKHR`
        pub fn getPhysicalDeviceDisplayPropertiesKHR(self: @This(), properties: []raw.DisplayPropertiesKHR) GetPhysicalDeviceDisplayPropertiesKHRError!GetPhysicalDeviceDisplayPropertiesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayPropertiesKHR", "vkGetPhysicalDeviceDisplayPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayPropertiesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceDisplayPropertiesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceDisplayPropertiesKHR`
        pub fn getPhysicalDeviceDisplayPropertiesKHRAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceDisplayPropertiesKHRError || Allocator.Error)![]raw.DisplayPropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayPropertiesKHR", "vkGetPhysicalDeviceDisplayPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayPropertiesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DisplayPropertiesKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceDisplayPlanePropertiesKHR`
        pub fn getPhysicalDeviceDisplayPlanePropertiesKHR(self: @This(), properties: []raw.DisplayPlanePropertiesKHR) GetPhysicalDeviceDisplayPlanePropertiesKHRError!GetPhysicalDeviceDisplayPlanePropertiesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayPlanePropertiesKHR", "vkGetPhysicalDeviceDisplayPlanePropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayPlanePropertiesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceDisplayPlanePropertiesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceDisplayPlanePropertiesKHR`
        pub fn getPhysicalDeviceDisplayPlanePropertiesKHRAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceDisplayPlanePropertiesKHRError || Allocator.Error)![]raw.DisplayPlanePropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayPlanePropertiesKHR", "vkGetPhysicalDeviceDisplayPlanePropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayPlanePropertiesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DisplayPlanePropertiesKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetDisplayPlaneSupportedDisplaysKHR`
        pub fn getDisplayPlaneSupportedDisplaysKHR(self: @This(), plane_index: u32, displays: []raw.DisplayKHR) GetDisplayPlaneSupportedDisplaysKHRError!GetDisplayPlaneSupportedDisplaysKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayPlaneSupportedDisplaysKHR", "vkGetDisplayPlaneSupportedDisplaysKHR");
            const pfn = tbl(self.dispatch).getDisplayPlaneSupportedDisplaysKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(displays.len);
            const result = pfn(self.handle, plane_index, &count, displays.ptr);
            const status: GetDisplayPlaneSupportedDisplaysKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = displays[0..count], .status = status };
        }

        /// `vkGetDisplayPlaneSupportedDisplaysKHR`
        pub fn getDisplayPlaneSupportedDisplaysKHRAlloc(self: @This(), gpa: Allocator, plane_index: u32) (GetDisplayPlaneSupportedDisplaysKHRError || Allocator.Error)![]raw.DisplayKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayPlaneSupportedDisplaysKHR", "vkGetDisplayPlaneSupportedDisplaysKHR");
            const pfn = tbl(self.dispatch).getDisplayPlaneSupportedDisplaysKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, plane_index, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DisplayKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, plane_index, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetDisplayModePropertiesKHR`
        pub fn getDisplayModePropertiesKHR(self: @This(), display: raw.DisplayKHR, properties: []raw.DisplayModePropertiesKHR) GetDisplayModePropertiesKHRError!GetDisplayModePropertiesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayModePropertiesKHR", "vkGetDisplayModePropertiesKHR");
            const pfn = tbl(self.dispatch).getDisplayModePropertiesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, display, &count, properties.ptr);
            const status: GetDisplayModePropertiesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetDisplayModePropertiesKHR`
        pub fn getDisplayModePropertiesKHRAlloc(self: @This(), gpa: Allocator, display: raw.DisplayKHR) (GetDisplayModePropertiesKHRError || Allocator.Error)![]raw.DisplayModePropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayModePropertiesKHR", "vkGetDisplayModePropertiesKHR");
            const pfn = tbl(self.dispatch).getDisplayModePropertiesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, display, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DisplayModePropertiesKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, display, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkCreateDisplayModeKHR`
        pub fn createDisplayModeKHR(self: @This(), display: raw.DisplayKHR, create_info: *const raw.DisplayModeCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateDisplayModeKHRError!raw.DisplayModeKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDisplayModeKHR", "vkCreateDisplayModeKHR");
            const pfn = tbl(self.dispatch).createDisplayModeKHR orelse return error.CommandNotLoaded;
            var out: raw.DisplayModeKHR = undefined;
            const result = pfn(self.handle, display, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetDisplayPlaneCapabilitiesKHR`
        pub fn getDisplayPlaneCapabilitiesKHR(self: @This(), mode: raw.DisplayModeKHR, plane_index: u32) GetDisplayPlaneCapabilitiesKHRError!raw.DisplayPlaneCapabilitiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayPlaneCapabilitiesKHR", "vkGetDisplayPlaneCapabilitiesKHR");
            const pfn = tbl(self.dispatch).getDisplayPlaneCapabilitiesKHR orelse return error.CommandNotLoaded;
            var out: raw.DisplayPlaneCapabilitiesKHR = undefined;
            const result = pfn(self.handle, mode, plane_index, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceXlibPresentationSupportKHR`
        pub inline fn getPhysicalDeviceXlibPresentationSupportKHR(self: @This(), queue_family_index: u32, dpy: *platform.Display, visual_id: platform.VisualID) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceXlibPresentationSupportKHR", "vkGetPhysicalDeviceXlibPresentationSupportKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceXlibPresentationSupportKHR.?;
            return pfn(self.handle, queue_family_index, dpy, visual_id);
        }

        /// `vkGetPhysicalDeviceXcbPresentationSupportKHR`
        pub inline fn getPhysicalDeviceXcbPresentationSupportKHR(self: @This(), queue_family_index: u32, connection: *platform.xcb_connection_t, visual_id: platform.xcb_visualid_t) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceXcbPresentationSupportKHR", "vkGetPhysicalDeviceXcbPresentationSupportKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceXcbPresentationSupportKHR.?;
            return pfn(self.handle, queue_family_index, connection, visual_id);
        }

        /// `vkGetPhysicalDeviceWaylandPresentationSupportKHR`
        pub inline fn getPhysicalDeviceWaylandPresentationSupportKHR(self: @This(), queue_family_index: u32, display: *platform.wl_display) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceWaylandPresentationSupportKHR", "vkGetPhysicalDeviceWaylandPresentationSupportKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceWaylandPresentationSupportKHR.?;
            return pfn(self.handle, queue_family_index, display);
        }

        /// `vkGetPhysicalDeviceWin32PresentationSupportKHR`
        pub inline fn getPhysicalDeviceWin32PresentationSupportKHR(self: @This(), queue_family_index: u32) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceWin32PresentationSupportKHR", "vkGetPhysicalDeviceWin32PresentationSupportKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceWin32PresentationSupportKHR.?;
            return pfn(self.handle, queue_family_index);
        }

        /// `vkGetPhysicalDeviceVideoCapabilitiesKHR`
        pub fn getPhysicalDeviceVideoCapabilitiesKHR(self: @This(), video_profile: *const raw.VideoProfileInfoKHR) GetPhysicalDeviceVideoCapabilitiesKHRError!raw.VideoCapabilitiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceVideoCapabilitiesKHR", "vkGetPhysicalDeviceVideoCapabilitiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceVideoCapabilitiesKHR orelse return error.CommandNotLoaded;
            var out: raw.VideoCapabilitiesKHR = undefined;
            out.s_type = .video_capabilities_khr;
            out.p_next = null;
            const result = pfn(self.handle, video_profile, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceVideoCapabilitiesKHR`
        pub fn getPhysicalDeviceVideoCapabilitiesKHRInto(self: @This(), video_profile: *const raw.VideoProfileInfoKHR, out: *raw.VideoCapabilitiesKHR) GetPhysicalDeviceVideoCapabilitiesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceVideoCapabilitiesKHR", "vkGetPhysicalDeviceVideoCapabilitiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceVideoCapabilitiesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, video_profile, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetPhysicalDeviceVideoFormatPropertiesKHR`
        pub fn getPhysicalDeviceVideoFormatPropertiesKHR(self: @This(), video_format_info: *const raw.PhysicalDeviceVideoFormatInfoKHR, video_format_properties: []raw.VideoFormatPropertiesKHR) GetPhysicalDeviceVideoFormatPropertiesKHRError!GetPhysicalDeviceVideoFormatPropertiesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceVideoFormatPropertiesKHR", "vkGetPhysicalDeviceVideoFormatPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceVideoFormatPropertiesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(video_format_properties.len);
            const result = pfn(self.handle, video_format_info, &count, video_format_properties.ptr);
            const status: GetPhysicalDeviceVideoFormatPropertiesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_image_usage_not_supported_khr => return error.ImageUsageNotSupportedKHR,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = video_format_properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceVideoFormatPropertiesKHR`
        pub fn getPhysicalDeviceVideoFormatPropertiesKHRAlloc(self: @This(), gpa: Allocator, video_format_info: *const raw.PhysicalDeviceVideoFormatInfoKHR) (GetPhysicalDeviceVideoFormatPropertiesKHRError || Allocator.Error)![]raw.VideoFormatPropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceVideoFormatPropertiesKHR", "vkGetPhysicalDeviceVideoFormatPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceVideoFormatPropertiesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, video_format_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_image_usage_not_supported_khr => return error.ImageUsageNotSupportedKHR,
                    .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                    .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                    .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                    .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.VideoFormatPropertiesKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, video_format_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_image_usage_not_supported_khr => return error.ImageUsageNotSupportedKHR,
                    .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                    .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                    .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                    .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceExternalImageFormatPropertiesNV`
        pub fn getPhysicalDeviceExternalImageFormatPropertiesNV(self: @This(), format: raw.Format, @"type": raw.ImageType, tiling: raw.ImageTiling, usage: raw.ImageUsageFlags, flags: raw.ImageCreateFlags, external_handle_type: raw.ExternalMemoryHandleTypeFlagsNV) GetPhysicalDeviceExternalImageFormatPropertiesNVError!raw.ExternalImageFormatPropertiesNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalImageFormatPropertiesNV", "vkGetPhysicalDeviceExternalImageFormatPropertiesNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalImageFormatPropertiesNV orelse return error.CommandNotLoaded;
            var out: raw.ExternalImageFormatPropertiesNV = undefined;
            const result = pfn(self.handle, format, @"type", tiling, usage, flags, external_handle_type, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceFeatures2KHR`
        pub fn getPhysicalDeviceFeatures2KHR(self: @This()) raw.PhysicalDeviceFeatures2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFeatures2KHR", "vkGetPhysicalDeviceFeatures2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFeatures2KHR.?;
            var out: raw.PhysicalDeviceFeatures2 = undefined;
            out.s_type = .physical_device_features_2;
            out.p_next = null;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceFeatures2KHR`
        pub fn getPhysicalDeviceFeatures2KHRInto(self: @This(), out: *raw.PhysicalDeviceFeatures2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFeatures2KHR", "vkGetPhysicalDeviceFeatures2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFeatures2KHR.?;
            pfn(self.handle, out);
        }
        /// `vkGetPhysicalDeviceProperties2KHR`
        pub fn getPhysicalDeviceProperties2KHR(self: @This()) raw.PhysicalDeviceProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceProperties2KHR", "vkGetPhysicalDeviceProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceProperties2KHR.?;
            var out: raw.PhysicalDeviceProperties2 = undefined;
            out.s_type = .physical_device_properties_2;
            out.p_next = null;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceProperties2KHR`
        pub fn getPhysicalDeviceProperties2KHRInto(self: @This(), out: *raw.PhysicalDeviceProperties2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceProperties2KHR", "vkGetPhysicalDeviceProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceProperties2KHR.?;
            pfn(self.handle, out);
        }
        /// `vkGetPhysicalDeviceFormatProperties2KHR`
        pub fn getPhysicalDeviceFormatProperties2KHR(self: @This(), format: raw.Format) raw.FormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFormatProperties2KHR", "vkGetPhysicalDeviceFormatProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFormatProperties2KHR.?;
            var out: raw.FormatProperties2 = undefined;
            out.s_type = .format_properties_2;
            out.p_next = null;
            pfn(self.handle, format, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceFormatProperties2KHR`
        pub fn getPhysicalDeviceFormatProperties2KHRInto(self: @This(), format: raw.Format, out: *raw.FormatProperties2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFormatProperties2KHR", "vkGetPhysicalDeviceFormatProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFormatProperties2KHR.?;
            pfn(self.handle, format, out);
        }
        /// `vkGetPhysicalDeviceImageFormatProperties2KHR`
        pub fn getPhysicalDeviceImageFormatProperties2KHR(self: @This(), image_format_info: *const raw.PhysicalDeviceImageFormatInfo2) GetPhysicalDeviceImageFormatProperties2KHRError!raw.ImageFormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceImageFormatProperties2KHR", "vkGetPhysicalDeviceImageFormatProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceImageFormatProperties2KHR orelse return error.CommandNotLoaded;
            var out: raw.ImageFormatProperties2 = undefined;
            out.s_type = .image_format_properties_2;
            out.p_next = null;
            const result = pfn(self.handle, image_format_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_image_usage_not_supported_khr => return error.ImageUsageNotSupportedKHR,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceImageFormatProperties2KHR`
        pub fn getPhysicalDeviceImageFormatProperties2KHRInto(self: @This(), image_format_info: *const raw.PhysicalDeviceImageFormatInfo2, out: *raw.ImageFormatProperties2) GetPhysicalDeviceImageFormatProperties2KHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceImageFormatProperties2KHR", "vkGetPhysicalDeviceImageFormatProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceImageFormatProperties2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, image_format_info, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_image_usage_not_supported_khr => return error.ImageUsageNotSupportedKHR,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetPhysicalDeviceQueueFamilyProperties2KHR`
        pub fn getPhysicalDeviceQueueFamilyProperties2KHR(self: @This(), queue_family_properties: []raw.QueueFamilyProperties2) []raw.QueueFamilyProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyProperties2KHR", "vkGetPhysicalDeviceQueueFamilyProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyProperties2KHR.?;
            var count: u32 = @intCast(queue_family_properties.len);
            pfn(self.handle, &count, queue_family_properties.ptr);
            return queue_family_properties[0..count];
        }

        /// `vkGetPhysicalDeviceQueueFamilyProperties2KHR`
        pub fn getPhysicalDeviceQueueFamilyProperties2KHRAlloc(self: @This(), gpa: Allocator) Allocator.Error![]raw.QueueFamilyProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyProperties2KHR", "vkGetPhysicalDeviceQueueFamilyProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyProperties2KHR.?;
            var count: u32 = 0;
            pfn(self.handle, &count, null);
            const buf = try gpa.alloc(raw.QueueFamilyProperties2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetPhysicalDeviceMemoryProperties2KHR`
        pub fn getPhysicalDeviceMemoryProperties2KHR(self: @This()) raw.PhysicalDeviceMemoryProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceMemoryProperties2KHR", "vkGetPhysicalDeviceMemoryProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceMemoryProperties2KHR.?;
            var out: raw.PhysicalDeviceMemoryProperties2 = undefined;
            out.s_type = .physical_device_memory_properties_2;
            out.p_next = null;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceMemoryProperties2KHR`
        pub fn getPhysicalDeviceMemoryProperties2KHRInto(self: @This(), out: *raw.PhysicalDeviceMemoryProperties2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceMemoryProperties2KHR", "vkGetPhysicalDeviceMemoryProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceMemoryProperties2KHR.?;
            pfn(self.handle, out);
        }
        /// `vkGetPhysicalDeviceSparseImageFormatProperties2KHR`
        pub fn getPhysicalDeviceSparseImageFormatProperties2KHR(self: @This(), format_info: *const raw.PhysicalDeviceSparseImageFormatInfo2, properties: []raw.SparseImageFormatProperties2) []raw.SparseImageFormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSparseImageFormatProperties2KHR", "vkGetPhysicalDeviceSparseImageFormatProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSparseImageFormatProperties2KHR.?;
            var count: u32 = @intCast(properties.len);
            pfn(self.handle, format_info, &count, properties.ptr);
            return properties[0..count];
        }

        /// `vkGetPhysicalDeviceSparseImageFormatProperties2KHR`
        pub fn getPhysicalDeviceSparseImageFormatProperties2KHRAlloc(self: @This(), gpa: Allocator, format_info: *const raw.PhysicalDeviceSparseImageFormatInfo2) Allocator.Error![]raw.SparseImageFormatProperties2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSparseImageFormatProperties2KHR", "vkGetPhysicalDeviceSparseImageFormatProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSparseImageFormatProperties2KHR.?;
            var count: u32 = 0;
            pfn(self.handle, format_info, &count, null);
            const buf = try gpa.alloc(raw.SparseImageFormatProperties2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, format_info, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetPhysicalDeviceExternalBufferPropertiesKHR`
        pub fn getPhysicalDeviceExternalBufferPropertiesKHR(self: @This(), external_buffer_info: *const raw.PhysicalDeviceExternalBufferInfo) raw.ExternalBufferProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalBufferPropertiesKHR", "vkGetPhysicalDeviceExternalBufferPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalBufferPropertiesKHR.?;
            var out: raw.ExternalBufferProperties = undefined;
            out.s_type = .external_buffer_properties;
            out.p_next = null;
            pfn(self.handle, external_buffer_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceExternalBufferPropertiesKHR`
        pub fn getPhysicalDeviceExternalBufferPropertiesKHRInto(self: @This(), external_buffer_info: *const raw.PhysicalDeviceExternalBufferInfo, out: *raw.ExternalBufferProperties) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalBufferPropertiesKHR", "vkGetPhysicalDeviceExternalBufferPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalBufferPropertiesKHR.?;
            pfn(self.handle, external_buffer_info, out);
        }
        /// `vkGetPhysicalDeviceExternalSemaphorePropertiesKHR`
        pub fn getPhysicalDeviceExternalSemaphorePropertiesKHR(self: @This(), external_semaphore_info: *const raw.PhysicalDeviceExternalSemaphoreInfo) raw.ExternalSemaphoreProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalSemaphorePropertiesKHR", "vkGetPhysicalDeviceExternalSemaphorePropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalSemaphorePropertiesKHR.?;
            var out: raw.ExternalSemaphoreProperties = undefined;
            out.s_type = .external_semaphore_properties;
            out.p_next = null;
            pfn(self.handle, external_semaphore_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceExternalSemaphorePropertiesKHR`
        pub fn getPhysicalDeviceExternalSemaphorePropertiesKHRInto(self: @This(), external_semaphore_info: *const raw.PhysicalDeviceExternalSemaphoreInfo, out: *raw.ExternalSemaphoreProperties) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalSemaphorePropertiesKHR", "vkGetPhysicalDeviceExternalSemaphorePropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalSemaphorePropertiesKHR.?;
            pfn(self.handle, external_semaphore_info, out);
        }
        /// `vkReleaseDisplayEXT`
        pub fn releaseDisplayEXT(self: @This(), display: raw.DisplayKHR) ReleaseDisplayEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "releaseDisplayEXT", "vkReleaseDisplayEXT");
            const pfn = tbl(self.dispatch).releaseDisplayEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, display);
            switch (result) {
                .success => {},
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkAcquireXlibDisplayEXT`
        pub fn acquireXlibDisplayEXT(self: @This(), dpy: *platform.Display, display: raw.DisplayKHR) AcquireXlibDisplayEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquireXlibDisplayEXT", "vkAcquireXlibDisplayEXT");
            const pfn = tbl(self.dispatch).acquireXlibDisplayEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, dpy, display);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetRandROutputDisplayEXT`
        pub fn getRandROutputDisplayEXT(self: @This(), dpy: *platform.Display, rr_output: platform.RROutput) GetRandROutputDisplayEXTError!raw.DisplayKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRandROutputDisplayEXT", "vkGetRandROutputDisplayEXT");
            const pfn = tbl(self.dispatch).getRandROutputDisplayEXT orelse return error.CommandNotLoaded;
            var out: raw.DisplayKHR = undefined;
            const result = pfn(self.handle, dpy, rr_output, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceSurfaceCapabilities2EXT`
        pub fn getPhysicalDeviceSurfaceCapabilities2EXT(self: @This(), surface: raw.SurfaceKHR) GetPhysicalDeviceSurfaceCapabilities2EXTError!raw.SurfaceCapabilities2EXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceCapabilities2EXT", "vkGetPhysicalDeviceSurfaceCapabilities2EXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceCapabilities2EXT orelse return error.CommandNotLoaded;
            var out: raw.SurfaceCapabilities2EXT = undefined;
            out.s_type = .surface_capabilities_2_ext;
            out.p_next = null;
            const result = pfn(self.handle, surface, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceSurfaceCapabilities2EXT`
        pub fn getPhysicalDeviceSurfaceCapabilities2EXTInto(self: @This(), surface: raw.SurfaceKHR, out: *raw.SurfaceCapabilities2EXT) GetPhysicalDeviceSurfaceCapabilities2EXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceCapabilities2EXT", "vkGetPhysicalDeviceSurfaceCapabilities2EXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceCapabilities2EXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, surface, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetPhysicalDeviceExternalFencePropertiesKHR`
        pub fn getPhysicalDeviceExternalFencePropertiesKHR(self: @This(), external_fence_info: *const raw.PhysicalDeviceExternalFenceInfo) raw.ExternalFenceProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalFencePropertiesKHR", "vkGetPhysicalDeviceExternalFencePropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalFencePropertiesKHR.?;
            var out: raw.ExternalFenceProperties = undefined;
            out.s_type = .external_fence_properties;
            out.p_next = null;
            pfn(self.handle, external_fence_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceExternalFencePropertiesKHR`
        pub fn getPhysicalDeviceExternalFencePropertiesKHRInto(self: @This(), external_fence_info: *const raw.PhysicalDeviceExternalFenceInfo, out: *raw.ExternalFenceProperties) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalFencePropertiesKHR", "vkGetPhysicalDeviceExternalFencePropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalFencePropertiesKHR.?;
            pfn(self.handle, external_fence_info, out);
        }
        /// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR`
        pub fn enumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR(self: @This(), queue_family_index: u32, counters: ?[]raw.PerformanceCounterKHR, counter_descriptions: ?[]raw.PerformanceCounterDescriptionKHR) EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRError!EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR", "vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR orelse return error.CommandNotLoaded;
            var count: u32 = 0;
            const ptr0: ?[*]raw.PerformanceCounterKHR = if (counters) |v| v.ptr else null;
            if (counters) |v| {
                if (count == 0) count = @intCast(v.len) else std.debug.assert(v.len == count);
            }
            const ptr1: ?[*]raw.PerformanceCounterDescriptionKHR = if (counter_descriptions) |v| v.ptr else null;
            if (counter_descriptions) |v| {
                if (count == 0) count = @intCast(v.len) else std.debug.assert(v.len == count);
            }
            const result = pfn(self.handle, queue_family_index, &count, ptr0, ptr1);
            const status: EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = count, .status = status };
        }

        /// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR`
        pub fn enumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRAlloc(self: @This(), gpa: Allocator, queue_family_index: u32) (EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRError || Allocator.Error)!EnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHRArrays {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR", "vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, queue_family_index, &count, null, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf3 = try gpa.alloc(raw.PerformanceCounterKHR, count);
                errdefer gpa.free(buf3);
                const buf4 = try gpa.alloc(raw.PerformanceCounterDescriptionKHR, count);
                errdefer gpa.free(buf4);
                var n: u32 = count;
                switch (pfn(self.handle, queue_family_index, &n, buf3.ptr, buf4.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf3);
                        gpa.free(buf4);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf3_out = if (n == buf3.len) buf3 else try gpa.realloc(buf3, n);
                const buf4_out = if (n == buf4.len) buf4 else try gpa.realloc(buf4, n);
                return .{
                    .counters = buf3_out,
                    .counter_descriptions = buf4_out,
                };
            }
        }

        /// `vkGetPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR`
        pub fn getPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR(self: @This(), performance_query_create_info: *const raw.QueryPoolPerformanceCreateInfoKHR) u32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR", "vkGetPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR.?;
            var out: u32 = undefined;
            pfn(self.handle, performance_query_create_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceSurfaceCapabilities2KHR`
        pub fn getPhysicalDeviceSurfaceCapabilities2KHR(self: @This(), surface_info: *const raw.PhysicalDeviceSurfaceInfo2KHR) GetPhysicalDeviceSurfaceCapabilities2KHRError!raw.SurfaceCapabilities2KHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceCapabilities2KHR", "vkGetPhysicalDeviceSurfaceCapabilities2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceCapabilities2KHR orelse return error.CommandNotLoaded;
            var out: raw.SurfaceCapabilities2KHR = undefined;
            out.s_type = .surface_capabilities_2_khr;
            out.p_next = null;
            const result = pfn(self.handle, surface_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceSurfaceCapabilities2KHR`
        pub fn getPhysicalDeviceSurfaceCapabilities2KHRInto(self: @This(), surface_info: *const raw.PhysicalDeviceSurfaceInfo2KHR, out: *raw.SurfaceCapabilities2KHR) GetPhysicalDeviceSurfaceCapabilities2KHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceCapabilities2KHR", "vkGetPhysicalDeviceSurfaceCapabilities2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceCapabilities2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, surface_info, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetPhysicalDeviceSurfaceFormats2KHR`
        pub fn getPhysicalDeviceSurfaceFormats2KHR(self: @This(), surface_info: *const raw.PhysicalDeviceSurfaceInfo2KHR, surface_formats: []raw.SurfaceFormat2KHR) GetPhysicalDeviceSurfaceFormats2KHRError!GetPhysicalDeviceSurfaceFormats2KHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceFormats2KHR", "vkGetPhysicalDeviceSurfaceFormats2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceFormats2KHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(surface_formats.len);
            const result = pfn(self.handle, surface_info, &count, surface_formats.ptr);
            const status: GetPhysicalDeviceSurfaceFormats2KHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = surface_formats[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceSurfaceFormats2KHR`
        pub fn getPhysicalDeviceSurfaceFormats2KHRAlloc(self: @This(), gpa: Allocator, surface_info: *const raw.PhysicalDeviceSurfaceInfo2KHR) (GetPhysicalDeviceSurfaceFormats2KHRError || Allocator.Error)![]raw.SurfaceFormat2KHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfaceFormats2KHR", "vkGetPhysicalDeviceSurfaceFormats2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfaceFormats2KHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, surface_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.SurfaceFormat2KHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, surface_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceDisplayProperties2KHR`
        pub fn getPhysicalDeviceDisplayProperties2KHR(self: @This(), properties: []raw.DisplayProperties2KHR) GetPhysicalDeviceDisplayProperties2KHRError!GetPhysicalDeviceDisplayProperties2KHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayProperties2KHR", "vkGetPhysicalDeviceDisplayProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayProperties2KHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceDisplayProperties2KHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceDisplayProperties2KHR`
        pub fn getPhysicalDeviceDisplayProperties2KHRAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceDisplayProperties2KHRError || Allocator.Error)![]raw.DisplayProperties2KHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayProperties2KHR", "vkGetPhysicalDeviceDisplayProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayProperties2KHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DisplayProperties2KHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceDisplayPlaneProperties2KHR`
        pub fn getPhysicalDeviceDisplayPlaneProperties2KHR(self: @This(), properties: []raw.DisplayPlaneProperties2KHR) GetPhysicalDeviceDisplayPlaneProperties2KHRError!GetPhysicalDeviceDisplayPlaneProperties2KHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayPlaneProperties2KHR", "vkGetPhysicalDeviceDisplayPlaneProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayPlaneProperties2KHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceDisplayPlaneProperties2KHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceDisplayPlaneProperties2KHR`
        pub fn getPhysicalDeviceDisplayPlaneProperties2KHRAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceDisplayPlaneProperties2KHRError || Allocator.Error)![]raw.DisplayPlaneProperties2KHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDisplayPlaneProperties2KHR", "vkGetPhysicalDeviceDisplayPlaneProperties2KHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDisplayPlaneProperties2KHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DisplayPlaneProperties2KHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetDisplayModeProperties2KHR`
        pub fn getDisplayModeProperties2KHR(self: @This(), display: raw.DisplayKHR, properties: []raw.DisplayModeProperties2KHR) GetDisplayModeProperties2KHRError!GetDisplayModeProperties2KHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayModeProperties2KHR", "vkGetDisplayModeProperties2KHR");
            const pfn = tbl(self.dispatch).getDisplayModeProperties2KHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, display, &count, properties.ptr);
            const status: GetDisplayModeProperties2KHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetDisplayModeProperties2KHR`
        pub fn getDisplayModeProperties2KHRAlloc(self: @This(), gpa: Allocator, display: raw.DisplayKHR) (GetDisplayModeProperties2KHRError || Allocator.Error)![]raw.DisplayModeProperties2KHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayModeProperties2KHR", "vkGetDisplayModeProperties2KHR");
            const pfn = tbl(self.dispatch).getDisplayModeProperties2KHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, display, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DisplayModeProperties2KHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, display, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetDisplayPlaneCapabilities2KHR`
        pub fn getDisplayPlaneCapabilities2KHR(self: @This(), display_plane_info: *const raw.DisplayPlaneInfo2KHR) GetDisplayPlaneCapabilities2KHRError!raw.DisplayPlaneCapabilities2KHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayPlaneCapabilities2KHR", "vkGetDisplayPlaneCapabilities2KHR");
            const pfn = tbl(self.dispatch).getDisplayPlaneCapabilities2KHR orelse return error.CommandNotLoaded;
            var out: raw.DisplayPlaneCapabilities2KHR = undefined;
            out.s_type = .display_plane_capabilities_2_khr;
            out.p_next = null;
            const result = pfn(self.handle, display_plane_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetDisplayPlaneCapabilities2KHR`
        pub fn getDisplayPlaneCapabilities2KHRInto(self: @This(), display_plane_info: *const raw.DisplayPlaneInfo2KHR, out: *raw.DisplayPlaneCapabilities2KHR) GetDisplayPlaneCapabilities2KHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDisplayPlaneCapabilities2KHR", "vkGetDisplayPlaneCapabilities2KHR");
            const pfn = tbl(self.dispatch).getDisplayPlaneCapabilities2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, display_plane_info, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetPhysicalDeviceDescriptorSizeEXT`
        pub inline fn getPhysicalDeviceDescriptorSizeEXT(self: @This(), descriptor_type: raw.DescriptorType) raw.DeviceSize {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDescriptorSizeEXT", "vkGetPhysicalDeviceDescriptorSizeEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDescriptorSizeEXT.?;
            return pfn(self.handle, descriptor_type);
        }

        /// `vkGetPhysicalDeviceMultisamplePropertiesEXT`
        pub fn getPhysicalDeviceMultisamplePropertiesEXT(self: @This(), samples: raw.SampleCountFlagBits) raw.MultisamplePropertiesEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceMultisamplePropertiesEXT", "vkGetPhysicalDeviceMultisamplePropertiesEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceMultisamplePropertiesEXT.?;
            var out: raw.MultisamplePropertiesEXT = undefined;
            out.s_type = .multisample_properties_ext;
            out.p_next = null;
            pfn(self.handle, samples, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceMultisamplePropertiesEXT`
        pub fn getPhysicalDeviceMultisamplePropertiesEXTInto(self: @This(), samples: raw.SampleCountFlagBits, out: *raw.MultisamplePropertiesEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceMultisamplePropertiesEXT", "vkGetPhysicalDeviceMultisamplePropertiesEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceMultisamplePropertiesEXT.?;
            pfn(self.handle, samples, out);
        }
        /// `vkGetPhysicalDeviceCalibrateableTimeDomainsEXT`
        pub fn getPhysicalDeviceCalibrateableTimeDomainsEXT(self: @This(), time_domains: []raw.TimeDomainKHR) GetPhysicalDeviceCalibrateableTimeDomainsEXTError!GetPhysicalDeviceCalibrateableTimeDomainsEXTResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCalibrateableTimeDomainsEXT", "vkGetPhysicalDeviceCalibrateableTimeDomainsEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCalibrateableTimeDomainsEXT orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(time_domains.len);
            const result = pfn(self.handle, &count, time_domains.ptr);
            const status: GetPhysicalDeviceCalibrateableTimeDomainsEXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = time_domains[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceCalibrateableTimeDomainsEXT`
        pub fn getPhysicalDeviceCalibrateableTimeDomainsEXTAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceCalibrateableTimeDomainsEXTError || Allocator.Error)![]raw.TimeDomainKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCalibrateableTimeDomainsEXT", "vkGetPhysicalDeviceCalibrateableTimeDomainsEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCalibrateableTimeDomainsEXT orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.TimeDomainKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceFragmentShadingRatesKHR`
        pub fn getPhysicalDeviceFragmentShadingRatesKHR(self: @This(), fragment_shading_rates: []raw.PhysicalDeviceFragmentShadingRateKHR) GetPhysicalDeviceFragmentShadingRatesKHRError!GetPhysicalDeviceFragmentShadingRatesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFragmentShadingRatesKHR", "vkGetPhysicalDeviceFragmentShadingRatesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFragmentShadingRatesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(fragment_shading_rates.len);
            const result = pfn(self.handle, &count, fragment_shading_rates.ptr);
            const status: GetPhysicalDeviceFragmentShadingRatesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = fragment_shading_rates[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceFragmentShadingRatesKHR`
        pub fn getPhysicalDeviceFragmentShadingRatesKHRAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceFragmentShadingRatesKHRError || Allocator.Error)![]raw.PhysicalDeviceFragmentShadingRateKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceFragmentShadingRatesKHR", "vkGetPhysicalDeviceFragmentShadingRatesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceFragmentShadingRatesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PhysicalDeviceFragmentShadingRateKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceToolPropertiesEXT`
        pub fn getPhysicalDeviceToolPropertiesEXT(self: @This(), tool_properties: []raw.PhysicalDeviceToolProperties) GetPhysicalDeviceToolPropertiesEXTError!GetPhysicalDeviceToolPropertiesEXTResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceToolPropertiesEXT", "vkGetPhysicalDeviceToolPropertiesEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceToolPropertiesEXT orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(tool_properties.len);
            const result = pfn(self.handle, &count, tool_properties.ptr);
            const status: GetPhysicalDeviceToolPropertiesEXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = tool_properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceToolPropertiesEXT`
        pub fn getPhysicalDeviceToolPropertiesEXTAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceToolPropertiesEXTError || Allocator.Error)![]raw.PhysicalDeviceToolProperties {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceToolPropertiesEXT", "vkGetPhysicalDeviceToolPropertiesEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceToolPropertiesEXT orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PhysicalDeviceToolProperties, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceCooperativeMatrixPropertiesNV`
        pub fn getPhysicalDeviceCooperativeMatrixPropertiesNV(self: @This(), properties: []raw.CooperativeMatrixPropertiesNV) GetPhysicalDeviceCooperativeMatrixPropertiesNVError!GetPhysicalDeviceCooperativeMatrixPropertiesNVResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeMatrixPropertiesNV", "vkGetPhysicalDeviceCooperativeMatrixPropertiesNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeMatrixPropertiesNV orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceCooperativeMatrixPropertiesNVStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceCooperativeMatrixPropertiesNV`
        pub fn getPhysicalDeviceCooperativeMatrixPropertiesNVAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceCooperativeMatrixPropertiesNVError || Allocator.Error)![]raw.CooperativeMatrixPropertiesNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeMatrixPropertiesNV", "vkGetPhysicalDeviceCooperativeMatrixPropertiesNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeMatrixPropertiesNV orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.CooperativeMatrixPropertiesNV, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV`
        pub fn getPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV(self: @This(), combinations: []raw.FramebufferMixedSamplesCombinationNV) GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVError!GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV", "vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(combinations.len);
            const result = pfn(self.handle, &count, combinations.ptr);
            const status: GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = combinations[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV`
        pub fn getPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNVError || Allocator.Error)![]raw.FramebufferMixedSamplesCombinationNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV", "vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.FramebufferMixedSamplesCombinationNV, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceSurfacePresentModes2EXT`
        pub fn getPhysicalDeviceSurfacePresentModes2EXT(self: @This(), surface_info: *const raw.PhysicalDeviceSurfaceInfo2KHR, present_modes: []raw.PresentModeKHR) GetPhysicalDeviceSurfacePresentModes2EXTError!GetPhysicalDeviceSurfacePresentModes2EXTResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfacePresentModes2EXT", "vkGetPhysicalDeviceSurfacePresentModes2EXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfacePresentModes2EXT orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(present_modes.len);
            const result = pfn(self.handle, surface_info, &count, present_modes.ptr);
            const status: GetPhysicalDeviceSurfacePresentModes2EXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = present_modes[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceSurfacePresentModes2EXT`
        pub fn getPhysicalDeviceSurfacePresentModes2EXTAlloc(self: @This(), gpa: Allocator, surface_info: *const raw.PhysicalDeviceSurfaceInfo2KHR) (GetPhysicalDeviceSurfacePresentModes2EXTError || Allocator.Error)![]raw.PresentModeKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceSurfacePresentModes2EXT", "vkGetPhysicalDeviceSurfacePresentModes2EXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceSurfacePresentModes2EXT orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, surface_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PresentModeKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, surface_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkAcquireDrmDisplayEXT`
        pub fn acquireDrmDisplayEXT(self: @This(), drm_fd: i32, display: raw.DisplayKHR) AcquireDrmDisplayEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquireDrmDisplayEXT", "vkAcquireDrmDisplayEXT");
            const pfn = tbl(self.dispatch).acquireDrmDisplayEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, drm_fd, display);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDrmDisplayEXT`
        pub fn getDrmDisplayEXT(self: @This(), drm_fd: i32, connector_id: u32) GetDrmDisplayEXTError!raw.DisplayKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDrmDisplayEXT", "vkGetDrmDisplayEXT");
            const pfn = tbl(self.dispatch).getDrmDisplayEXT orelse return error.CommandNotLoaded;
            var out: raw.DisplayKHR = undefined;
            const result = pfn(self.handle, drm_fd, connector_id, &out);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR`
        pub fn getPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR(self: @This(), quality_level_info: *const raw.PhysicalDeviceVideoEncodeQualityLevelInfoKHR) GetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHRError!raw.VideoEncodeQualityLevelPropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR", "vkGetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR orelse return error.CommandNotLoaded;
            var out: raw.VideoEncodeQualityLevelPropertiesKHR = undefined;
            out.s_type = .video_encode_quality_level_properties_khr;
            out.p_next = null;
            const result = pfn(self.handle, quality_level_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR`
        pub fn getPhysicalDeviceVideoEncodeQualityLevelPropertiesKHRInto(self: @This(), quality_level_info: *const raw.PhysicalDeviceVideoEncodeQualityLevelInfoKHR, out: *raw.VideoEncodeQualityLevelPropertiesKHR) GetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR", "vkGetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, quality_level_info, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_video_profile_operation_not_supported_khr => return error.VideoProfileOperationNotSupportedKHR,
                .error_video_profile_format_not_supported_khr => return error.VideoProfileFormatNotSupportedKHR,
                .error_video_picture_layout_not_supported_khr => return error.VideoPictureLayoutNotSupportedKHR,
                .error_video_profile_codec_not_supported_khr => return error.VideoProfileCodecNotSupportedKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkAcquireWinrtDisplayNV`
        pub fn acquireWinrtDisplayNV(self: @This(), display: raw.DisplayKHR) AcquireWinrtDisplayNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquireWinrtDisplayNV", "vkAcquireWinrtDisplayNV");
            const pfn = tbl(self.dispatch).acquireWinrtDisplayNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, display);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_device_lost => return error.DeviceLost,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetWinrtDisplayNV`
        pub fn getWinrtDisplayNV(self: @This(), device_relative_id: u32) GetWinrtDisplayNVError!raw.DisplayKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getWinrtDisplayNV", "vkGetWinrtDisplayNV");
            const pfn = tbl(self.dispatch).getWinrtDisplayNV orelse return error.CommandNotLoaded;
            var out: raw.DisplayKHR = undefined;
            const result = pfn(self.handle, device_relative_id, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_device_lost => return error.DeviceLost,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceDirectFBPresentationSupportEXT`
        pub inline fn getPhysicalDeviceDirectFBPresentationSupportEXT(self: @This(), queue_family_index: u32, dfb: *platform.IDirectFB) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceDirectFBPresentationSupportEXT", "vkGetPhysicalDeviceDirectFBPresentationSupportEXT");
            const pfn = tbl(self.dispatch).getPhysicalDeviceDirectFBPresentationSupportEXT.?;
            return pfn(self.handle, queue_family_index, dfb);
        }

        /// `vkGetPhysicalDeviceScreenPresentationSupportQNX`
        pub inline fn getPhysicalDeviceScreenPresentationSupportQNX(self: @This(), queue_family_index: u32, window: *platform._screen_window) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceScreenPresentationSupportQNX", "vkGetPhysicalDeviceScreenPresentationSupportQNX");
            const pfn = tbl(self.dispatch).getPhysicalDeviceScreenPresentationSupportQNX.?;
            return pfn(self.handle, queue_family_index, window);
        }

        /// `vkGetPhysicalDeviceExternalTensorPropertiesARM`
        pub fn getPhysicalDeviceExternalTensorPropertiesARM(self: @This(), external_tensor_info: *const raw.PhysicalDeviceExternalTensorInfoARM) raw.ExternalTensorPropertiesARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalTensorPropertiesARM", "vkGetPhysicalDeviceExternalTensorPropertiesARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalTensorPropertiesARM.?;
            var out: raw.ExternalTensorPropertiesARM = undefined;
            out.s_type = .external_tensor_properties_arm;
            out.p_next = null;
            pfn(self.handle, external_tensor_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceExternalTensorPropertiesARM`
        pub fn getPhysicalDeviceExternalTensorPropertiesARMInto(self: @This(), external_tensor_info: *const raw.PhysicalDeviceExternalTensorInfoARM, out: *raw.ExternalTensorPropertiesARM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceExternalTensorPropertiesARM", "vkGetPhysicalDeviceExternalTensorPropertiesARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceExternalTensorPropertiesARM.?;
            pfn(self.handle, external_tensor_info, out);
        }
        /// `vkGetPhysicalDeviceOpticalFlowImageFormatsNV`
        pub fn getPhysicalDeviceOpticalFlowImageFormatsNV(self: @This(), optical_flow_image_format_info: *const raw.OpticalFlowImageFormatInfoNV, image_format_properties: []raw.OpticalFlowImageFormatPropertiesNV) GetPhysicalDeviceOpticalFlowImageFormatsNVError!GetPhysicalDeviceOpticalFlowImageFormatsNVResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceOpticalFlowImageFormatsNV", "vkGetPhysicalDeviceOpticalFlowImageFormatsNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceOpticalFlowImageFormatsNV orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(image_format_properties.len);
            const result = pfn(self.handle, optical_flow_image_format_info, &count, image_format_properties.ptr);
            const status: GetPhysicalDeviceOpticalFlowImageFormatsNVStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_extension_not_present => return error.ExtensionNotPresent,
                .error_initialization_failed => return error.InitializationFailed,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = image_format_properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceOpticalFlowImageFormatsNV`
        pub fn getPhysicalDeviceOpticalFlowImageFormatsNVAlloc(self: @This(), gpa: Allocator, optical_flow_image_format_info: *const raw.OpticalFlowImageFormatInfoNV) (GetPhysicalDeviceOpticalFlowImageFormatsNVError || Allocator.Error)![]raw.OpticalFlowImageFormatPropertiesNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceOpticalFlowImageFormatsNV", "vkGetPhysicalDeviceOpticalFlowImageFormatsNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceOpticalFlowImageFormatsNV orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, optical_flow_image_format_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_extension_not_present => return error.ExtensionNotPresent,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_format_not_supported => return error.FormatNotSupported,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.OpticalFlowImageFormatPropertiesNV, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, optical_flow_image_format_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_extension_not_present => return error.ExtensionNotPresent,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_format_not_supported => return error.FormatNotSupported,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceCooperativeVectorPropertiesNV`
        pub fn getPhysicalDeviceCooperativeVectorPropertiesNV(self: @This(), properties: []raw.CooperativeVectorPropertiesNV) GetPhysicalDeviceCooperativeVectorPropertiesNVError!GetPhysicalDeviceCooperativeVectorPropertiesNVResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeVectorPropertiesNV", "vkGetPhysicalDeviceCooperativeVectorPropertiesNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeVectorPropertiesNV orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceCooperativeVectorPropertiesNVStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceCooperativeVectorPropertiesNV`
        pub fn getPhysicalDeviceCooperativeVectorPropertiesNVAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceCooperativeVectorPropertiesNVError || Allocator.Error)![]raw.CooperativeVectorPropertiesNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeVectorPropertiesNV", "vkGetPhysicalDeviceCooperativeVectorPropertiesNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeVectorPropertiesNV orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.CooperativeVectorPropertiesNV, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR`
        pub fn getPhysicalDeviceCooperativeMatrixPropertiesKHR(self: @This(), properties: []raw.CooperativeMatrixPropertiesKHR) GetPhysicalDeviceCooperativeMatrixPropertiesKHRError!GetPhysicalDeviceCooperativeMatrixPropertiesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeMatrixPropertiesKHR", "vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeMatrixPropertiesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceCooperativeMatrixPropertiesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR`
        pub fn getPhysicalDeviceCooperativeMatrixPropertiesKHRAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceCooperativeMatrixPropertiesKHRError || Allocator.Error)![]raw.CooperativeMatrixPropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeMatrixPropertiesKHR", "vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeMatrixPropertiesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.CooperativeMatrixPropertiesKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM`
        pub fn getPhysicalDeviceQueueFamilyDataGraphPropertiesARM(self: @This(), queue_family_index: u32, queue_family_data_graph_properties: []raw.QueueFamilyDataGraphPropertiesARM) GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMError!GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyDataGraphPropertiesARM", "vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyDataGraphPropertiesARM orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(queue_family_data_graph_properties.len);
            const result = pfn(self.handle, queue_family_index, &count, queue_family_data_graph_properties.ptr);
            const status: GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = queue_family_data_graph_properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM`
        pub fn getPhysicalDeviceQueueFamilyDataGraphPropertiesARMAlloc(self: @This(), gpa: Allocator, queue_family_index: u32) (GetPhysicalDeviceQueueFamilyDataGraphPropertiesARMError || Allocator.Error)![]raw.QueueFamilyDataGraphPropertiesARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyDataGraphPropertiesARM", "vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyDataGraphPropertiesARM orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, queue_family_index, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.QueueFamilyDataGraphPropertiesARM, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, queue_family_index, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM`
        pub fn getPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM(self: @This(), queue_family_data_graph_processing_engine_info: *const raw.PhysicalDeviceQueueFamilyDataGraphProcessingEngineInfoARM) raw.QueueFamilyDataGraphProcessingEnginePropertiesARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM", "vkGetPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM.?;
            var out: raw.QueueFamilyDataGraphProcessingEnginePropertiesARM = undefined;
            out.s_type = .queue_family_data_graph_processing_engine_properties_arm;
            out.p_next = null;
            pfn(self.handle, queue_family_data_graph_processing_engine_info, &out);
            return out;
        }

        /// `vkGetPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM`
        pub fn getPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARMInto(self: @This(), queue_family_data_graph_processing_engine_info: *const raw.PhysicalDeviceQueueFamilyDataGraphProcessingEngineInfoARM, out: *raw.QueueFamilyDataGraphProcessingEnginePropertiesARM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM", "vkGetPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM.?;
            pfn(self.handle, queue_family_data_graph_processing_engine_info, out);
        }
        /// `vkGetPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM`
        pub fn getPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM(self: @This(), queue_family_index: u32, queue_family_data_graph_properties: *const raw.QueueFamilyDataGraphPropertiesARM) GetPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARMError!raw.BaseOutStructure {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM", "vkGetPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM orelse return error.CommandNotLoaded;
            var out: raw.BaseOutStructure = undefined;
            const result = pfn(self.handle, queue_family_index, queue_family_data_graph_properties, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPhysicalDeviceCalibrateableTimeDomainsKHR`
        pub fn getPhysicalDeviceCalibrateableTimeDomainsKHR(self: @This(), time_domains: []raw.TimeDomainKHR) GetPhysicalDeviceCalibrateableTimeDomainsKHRError!GetPhysicalDeviceCalibrateableTimeDomainsKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCalibrateableTimeDomainsKHR", "vkGetPhysicalDeviceCalibrateableTimeDomainsKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCalibrateableTimeDomainsKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(time_domains.len);
            const result = pfn(self.handle, &count, time_domains.ptr);
            const status: GetPhysicalDeviceCalibrateableTimeDomainsKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = time_domains[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceCalibrateableTimeDomainsKHR`
        pub fn getPhysicalDeviceCalibrateableTimeDomainsKHRAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceCalibrateableTimeDomainsKHRError || Allocator.Error)![]raw.TimeDomainKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCalibrateableTimeDomainsKHR", "vkGetPhysicalDeviceCalibrateableTimeDomainsKHR");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCalibrateableTimeDomainsKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.TimeDomainKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV`
        pub fn getPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV(self: @This(), properties: []raw.CooperativeMatrixFlexibleDimensionsPropertiesNV) GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVError!GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV", "vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, &count, properties.ptr);
            const status: GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV`
        pub fn getPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVAlloc(self: @This(), gpa: Allocator) (GetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNVError || Allocator.Error)![]raw.CooperativeMatrixFlexibleDimensionsPropertiesNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV", "vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV");
            const pfn = tbl(self.dispatch).getPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.CooperativeMatrixFlexibleDimensionsPropertiesNV, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM`
        pub fn enumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM(self: @This(), queue_family_index: u32, counters: ?[]raw.PerformanceCounterARM, counter_descriptions: ?[]raw.PerformanceCounterDescriptionARM) EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMError!EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM", "vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM orelse return error.CommandNotLoaded;
            var count: u32 = 0;
            const ptr0: ?[*]raw.PerformanceCounterARM = if (counters) |v| v.ptr else null;
            if (counters) |v| {
                if (count == 0) count = @intCast(v.len) else std.debug.assert(v.len == count);
            }
            const ptr1: ?[*]raw.PerformanceCounterDescriptionARM = if (counter_descriptions) |v| v.ptr else null;
            if (counter_descriptions) |v| {
                if (count == 0) count = @intCast(v.len) else std.debug.assert(v.len == count);
            }
            const result = pfn(self.handle, queue_family_index, &count, ptr0, ptr1);
            const status: EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = count, .status = status };
        }

        /// `vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM`
        pub fn enumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMAlloc(self: @This(), gpa: Allocator, queue_family_index: u32) (EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMError || Allocator.Error)!EnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARMArrays {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM", "vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, queue_family_index, &count, null, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf3 = try gpa.alloc(raw.PerformanceCounterARM, count);
                errdefer gpa.free(buf3);
                const buf4 = try gpa.alloc(raw.PerformanceCounterDescriptionARM, count);
                errdefer gpa.free(buf4);
                var n: u32 = count;
                switch (pfn(self.handle, queue_family_index, &n, buf3.ptr, buf4.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf3);
                        gpa.free(buf4);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf3_out = if (n == buf3.len) buf3 else try gpa.realloc(buf3, n);
                const buf4_out = if (n == buf4.len) buf4 else try gpa.realloc(buf4, n);
                return .{
                    .counters = buf3_out,
                    .counter_descriptions = buf4_out,
                };
            }
        }

        /// `vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM`
        pub fn enumeratePhysicalDeviceShaderInstrumentationMetricsARM(self: @This(), descriptions: []raw.ShaderInstrumentationMetricDescriptionARM) EnumeratePhysicalDeviceShaderInstrumentationMetricsARMError!EnumeratePhysicalDeviceShaderInstrumentationMetricsARMResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceShaderInstrumentationMetricsARM", "vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceShaderInstrumentationMetricsARM orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(descriptions.len);
            const result = pfn(self.handle, &count, descriptions.ptr);
            const status: EnumeratePhysicalDeviceShaderInstrumentationMetricsARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = descriptions[0..count], .status = status };
        }

        /// `vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM`
        pub fn enumeratePhysicalDeviceShaderInstrumentationMetricsARMAlloc(self: @This(), gpa: Allocator) (EnumeratePhysicalDeviceShaderInstrumentationMetricsARMError || Allocator.Error)![]raw.ShaderInstrumentationMetricDescriptionARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "enumeratePhysicalDeviceShaderInstrumentationMetricsARM", "vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM");
            const pfn = tbl(self.dispatch).enumeratePhysicalDeviceShaderInstrumentationMetricsARM orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.ShaderInstrumentationMetricDescriptionARM, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM`
        pub fn getPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM(self: @This(), queue_family_index: u32, queue_family_data_graph_properties: *const raw.QueueFamilyDataGraphPropertiesARM, optical_flow_image_format_info: *const raw.DataGraphOpticalFlowImageFormatInfoARM, image_format_properties: []raw.DataGraphOpticalFlowImageFormatPropertiesARM) GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMError!GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM", "vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(image_format_properties.len);
            const result = pfn(self.handle, queue_family_index, queue_family_data_graph_properties, optical_flow_image_format_info, &count, image_format_properties.ptr);
            const status: GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_extension_not_present => return error.ExtensionNotPresent,
                .error_initialization_failed => return error.InitializationFailed,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = image_format_properties[0..count], .status = status };
        }

        /// `vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM`
        pub fn getPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMAlloc(self: @This(), gpa: Allocator, queue_family_index: u32, queue_family_data_graph_properties: *const raw.QueueFamilyDataGraphPropertiesARM, optical_flow_image_format_info: *const raw.DataGraphOpticalFlowImageFormatInfoARM) (GetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARMError || Allocator.Error)![]raw.DataGraphOpticalFlowImageFormatPropertiesARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM", "vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM");
            const pfn = tbl(self.dispatch).getPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, queue_family_index, queue_family_data_graph_properties, optical_flow_image_format_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_extension_not_present => return error.ExtensionNotPresent,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_format_not_supported => return error.FormatNotSupported,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DataGraphOpticalFlowImageFormatPropertiesARM, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, queue_family_index, queue_family_data_graph_properties, optical_flow_image_format_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_extension_not_present => return error.ExtensionNotPresent,
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_format_not_supported => return error.FormatNotSupported,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPhysicalDeviceUbmPresentationSupportSEC`
        pub inline fn getPhysicalDeviceUbmPresentationSupportSEC(self: @This(), queue_family_index: u32, device: *platform.ubm_device) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPhysicalDeviceUbmPresentationSupportSEC", "vkGetPhysicalDeviceUbmPresentationSupportSEC");
            const pfn = tbl(self.dispatch).getPhysicalDeviceUbmPresentationSupportSEC.?;
            return pfn(self.handle, queue_family_index, device);
        }
    };
}

pub fn Device(comptime cfg: Config) type {
    return struct {
        handle: raw.Device,
        dispatch: *const features.DeviceDispatch(cfg),

        pub const Dispatch = features.DeviceDispatch(cfg);
        pub const config = cfg;

        pub fn init(handle: raw.Device, dispatch: *const Dispatch) @This() {
            return .{ .handle = handle, .dispatch = dispatch };
        }

        pub inline fn queueProxy(self: @This(), handle: raw.Queue) Queue(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn commandBufferProxy(self: @This(), handle: raw.CommandBuffer) CommandBuffer(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn externalComputeQueueNVProxy(self: @This(), handle: raw.ExternalComputeQueueNV) ExternalComputeQueueNV(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        /// `vkDestroyDevice`
        pub inline fn destroyDevice(self: @This(), allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDevice", "vkDestroyDevice");
            const pfn = tbl(self.dispatch).destroyDevice.?;
            pfn(self.handle, allocator);
        }

        /// `vkGetDeviceQueue`
        pub fn getDeviceQueue(self: @This(), queue_family_index: u32, queue_index: u32) raw.Queue {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceQueue", "vkGetDeviceQueue");
            const pfn = tbl(self.dispatch).getDeviceQueue.?;
            var out: raw.Queue = undefined;
            pfn(self.handle, queue_family_index, queue_index, &out);
            return out;
        }

        /// `vkDeviceWaitIdle`
        pub fn deviceWaitIdle(self: @This()) DeviceWaitIdleError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "deviceWaitIdle", "vkDeviceWaitIdle");
            const pfn = tbl(self.dispatch).deviceWaitIdle orelse return error.CommandNotLoaded;
            const result = pfn(self.handle);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkAllocateMemory`
        pub fn allocateMemory(self: @This(), allocate_info: *const raw.MemoryAllocateInfo, allocator: ?*const raw.AllocationCallbacks) AllocateMemoryError!raw.DeviceMemory {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "allocateMemory", "vkAllocateMemory");
            const pfn = tbl(self.dispatch).allocateMemory orelse return error.CommandNotLoaded;
            var out: raw.DeviceMemory = undefined;
            const result = pfn(self.handle, allocate_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkFreeMemory`
        pub inline fn freeMemory(self: @This(), memory: raw.DeviceMemory, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "freeMemory", "vkFreeMemory");
            const pfn = tbl(self.dispatch).freeMemory.?;
            pfn(self.handle, memory, allocator);
        }

        /// `vkMapMemory`
        pub fn mapMemory(self: @This(), memory: raw.DeviceMemory, offset: raw.DeviceSize, size: raw.DeviceSize, flags: raw.MemoryMapFlags) MapMemoryError!*anyopaque {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "mapMemory", "vkMapMemory");
            const pfn = tbl(self.dispatch).mapMemory orelse return error.CommandNotLoaded;
            var out: *anyopaque = undefined;
            const result = pfn(self.handle, memory, offset, size, flags, @ptrCast(&out));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkUnmapMemory`
        pub inline fn unmapMemory(self: @This(), memory: raw.DeviceMemory) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "unmapMemory", "vkUnmapMemory");
            const pfn = tbl(self.dispatch).unmapMemory.?;
            pfn(self.handle, memory);
        }

        /// `vkFlushMappedMemoryRanges`
        pub fn flushMappedMemoryRanges(self: @This(), memory_ranges: []const raw.MappedMemoryRange) FlushMappedMemoryRangesError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "flushMappedMemoryRanges", "vkFlushMappedMemoryRanges");
            const pfn = tbl(self.dispatch).flushMappedMemoryRanges orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(memory_ranges.len), memory_ranges.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkInvalidateMappedMemoryRanges`
        pub fn invalidateMappedMemoryRanges(self: @This(), memory_ranges: []const raw.MappedMemoryRange) InvalidateMappedMemoryRangesError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "invalidateMappedMemoryRanges", "vkInvalidateMappedMemoryRanges");
            const pfn = tbl(self.dispatch).invalidateMappedMemoryRanges orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(memory_ranges.len), memory_ranges.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDeviceMemoryCommitment`
        pub fn getDeviceMemoryCommitment(self: @This(), memory: raw.DeviceMemory) raw.DeviceSize {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceMemoryCommitment", "vkGetDeviceMemoryCommitment");
            const pfn = tbl(self.dispatch).getDeviceMemoryCommitment.?;
            var out: raw.DeviceSize = undefined;
            pfn(self.handle, memory, &out);
            return out;
        }

        /// `vkBindBufferMemory`
        pub fn bindBufferMemory(self: @This(), buffer: raw.Buffer, memory: raw.DeviceMemory, memory_offset: raw.DeviceSize) BindBufferMemoryError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindBufferMemory", "vkBindBufferMemory");
            const pfn = tbl(self.dispatch).bindBufferMemory orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, buffer, memory, memory_offset);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkBindImageMemory`
        pub fn bindImageMemory(self: @This(), image: raw.Image, memory: raw.DeviceMemory, memory_offset: raw.DeviceSize) BindImageMemoryError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindImageMemory", "vkBindImageMemory");
            const pfn = tbl(self.dispatch).bindImageMemory orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, image, memory, memory_offset);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetBufferMemoryRequirements`
        pub fn getBufferMemoryRequirements(self: @This(), buffer: raw.Buffer) raw.MemoryRequirements {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferMemoryRequirements", "vkGetBufferMemoryRequirements");
            const pfn = tbl(self.dispatch).getBufferMemoryRequirements.?;
            var out: raw.MemoryRequirements = undefined;
            pfn(self.handle, buffer, &out);
            return out;
        }

        /// `vkGetImageMemoryRequirements`
        pub fn getImageMemoryRequirements(self: @This(), image: raw.Image) raw.MemoryRequirements {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageMemoryRequirements", "vkGetImageMemoryRequirements");
            const pfn = tbl(self.dispatch).getImageMemoryRequirements.?;
            var out: raw.MemoryRequirements = undefined;
            pfn(self.handle, image, &out);
            return out;
        }

        /// `vkGetImageSparseMemoryRequirements`
        pub fn getImageSparseMemoryRequirements(self: @This(), image: raw.Image, sparse_memory_requirements: []raw.SparseImageMemoryRequirements) []raw.SparseImageMemoryRequirements {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSparseMemoryRequirements", "vkGetImageSparseMemoryRequirements");
            const pfn = tbl(self.dispatch).getImageSparseMemoryRequirements.?;
            var count: u32 = @intCast(sparse_memory_requirements.len);
            pfn(self.handle, image, &count, sparse_memory_requirements.ptr);
            return sparse_memory_requirements[0..count];
        }

        /// `vkGetImageSparseMemoryRequirements`
        pub fn getImageSparseMemoryRequirementsAlloc(self: @This(), gpa: Allocator, image: raw.Image) Allocator.Error![]raw.SparseImageMemoryRequirements {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSparseMemoryRequirements", "vkGetImageSparseMemoryRequirements");
            const pfn = tbl(self.dispatch).getImageSparseMemoryRequirements.?;
            var count: u32 = 0;
            pfn(self.handle, image, &count, null);
            const buf = try gpa.alloc(raw.SparseImageMemoryRequirements, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, image, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkCreateFence`
        pub fn createFence(self: @This(), create_info: *const raw.FenceCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateFenceError!raw.Fence {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createFence", "vkCreateFence");
            const pfn = tbl(self.dispatch).createFence orelse return error.CommandNotLoaded;
            var out: raw.Fence = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyFence`
        pub inline fn destroyFence(self: @This(), fence: raw.Fence, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyFence", "vkDestroyFence");
            const pfn = tbl(self.dispatch).destroyFence.?;
            pfn(self.handle, fence, allocator);
        }

        /// `vkResetFences`
        pub fn resetFences(self: @This(), fences: []const raw.Fence) ResetFencesError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetFences", "vkResetFences");
            const pfn = tbl(self.dispatch).resetFences orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(fences.len), fences.ptr);
            switch (result) {
                .success => {},
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetFenceStatus`
        pub fn getFenceStatus(self: @This(), fence: raw.Fence) GetFenceStatusError!GetFenceStatusStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getFenceStatus", "vkGetFenceStatus");
            const pfn = tbl(self.dispatch).getFenceStatus orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, fence);
            const status: GetFenceStatusStatus = switch (result) {
                .success => .success,
                .not_ready => .not_ready,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkWaitForFences`
        pub fn waitForFences(self: @This(), fences: []const raw.Fence, wait_all: bool, timeout: u64) WaitForFencesError!WaitForFencesStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "waitForFences", "vkWaitForFences");
            const pfn = tbl(self.dispatch).waitForFences orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(fences.len), fences.ptr, @intFromBool(wait_all), timeout);
            const status: WaitForFencesStatus = switch (result) {
                .success => .success,
                .timeout => .timeout,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCreateSemaphore`
        pub fn createSemaphore(self: @This(), create_info: *const raw.SemaphoreCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateSemaphoreError!raw.Semaphore {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createSemaphore", "vkCreateSemaphore");
            const pfn = tbl(self.dispatch).createSemaphore orelse return error.CommandNotLoaded;
            var out: raw.Semaphore = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroySemaphore`
        pub inline fn destroySemaphore(self: @This(), semaphore: raw.Semaphore, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroySemaphore", "vkDestroySemaphore");
            const pfn = tbl(self.dispatch).destroySemaphore.?;
            pfn(self.handle, semaphore, allocator);
        }

        /// `vkCreateQueryPool`
        pub fn createQueryPool(self: @This(), create_info: *const raw.QueryPoolCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateQueryPoolError!raw.QueryPool {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createQueryPool", "vkCreateQueryPool");
            const pfn = tbl(self.dispatch).createQueryPool orelse return error.CommandNotLoaded;
            var out: raw.QueryPool = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyQueryPool`
        pub inline fn destroyQueryPool(self: @This(), query_pool: raw.QueryPool, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyQueryPool", "vkDestroyQueryPool");
            const pfn = tbl(self.dispatch).destroyQueryPool.?;
            pfn(self.handle, query_pool, allocator);
        }

        /// `vkGetQueryPoolResults`
        pub fn getQueryPoolResults(self: @This(), query_pool: raw.QueryPool, first_query: u32, query_count: u32, data: []u8, stride: raw.DeviceSize, flags: raw.QueryResultFlags) GetQueryPoolResultsError!GetQueryPoolResultsStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getQueryPoolResults", "vkGetQueryPoolResults");
            const pfn = tbl(self.dispatch).getQueryPoolResults orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, query_pool, first_query, query_count, @intCast(data.len), @ptrCast(data.ptr), stride, flags);
            const status: GetQueryPoolResultsStatus = switch (result) {
                .success => .success,
                .not_ready => .not_ready,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCreateBuffer`
        pub fn createBuffer(self: @This(), create_info: *const raw.BufferCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateBufferError!raw.Buffer {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createBuffer", "vkCreateBuffer");
            const pfn = tbl(self.dispatch).createBuffer orelse return error.CommandNotLoaded;
            var out: raw.Buffer = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyBuffer`
        pub inline fn destroyBuffer(self: @This(), buffer: raw.Buffer, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyBuffer", "vkDestroyBuffer");
            const pfn = tbl(self.dispatch).destroyBuffer.?;
            pfn(self.handle, buffer, allocator);
        }

        /// `vkCreateImage`
        pub fn createImage(self: @This(), create_info: *const raw.ImageCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateImageError!raw.Image {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createImage", "vkCreateImage");
            const pfn = tbl(self.dispatch).createImage orelse return error.CommandNotLoaded;
            var out: raw.Image = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_compression_exhausted_ext => return error.CompressionExhaustedEXT,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyImage`
        pub inline fn destroyImage(self: @This(), image: raw.Image, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyImage", "vkDestroyImage");
            const pfn = tbl(self.dispatch).destroyImage.?;
            pfn(self.handle, image, allocator);
        }

        /// `vkGetImageSubresourceLayout`
        pub fn getImageSubresourceLayout(self: @This(), image: raw.Image, subresource: *const raw.ImageSubresource) raw.SubresourceLayout {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSubresourceLayout", "vkGetImageSubresourceLayout");
            const pfn = tbl(self.dispatch).getImageSubresourceLayout.?;
            var out: raw.SubresourceLayout = undefined;
            pfn(self.handle, image, subresource, &out);
            return out;
        }

        /// `vkCreateImageView`
        pub fn createImageView(self: @This(), create_info: *const raw.ImageViewCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateImageViewError!raw.ImageView {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createImageView", "vkCreateImageView");
            const pfn = tbl(self.dispatch).createImageView orelse return error.CommandNotLoaded;
            var out: raw.ImageView = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyImageView`
        pub inline fn destroyImageView(self: @This(), image_view: raw.ImageView, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyImageView", "vkDestroyImageView");
            const pfn = tbl(self.dispatch).destroyImageView.?;
            pfn(self.handle, image_view, allocator);
        }

        /// `vkCreateCommandPool`
        pub fn createCommandPool(self: @This(), create_info: *const raw.CommandPoolCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateCommandPoolError!raw.CommandPool {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createCommandPool", "vkCreateCommandPool");
            const pfn = tbl(self.dispatch).createCommandPool orelse return error.CommandNotLoaded;
            var out: raw.CommandPool = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyCommandPool`
        pub inline fn destroyCommandPool(self: @This(), command_pool: raw.CommandPool, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyCommandPool", "vkDestroyCommandPool");
            const pfn = tbl(self.dispatch).destroyCommandPool.?;
            pfn(self.handle, command_pool, allocator);
        }

        /// `vkResetCommandPool`
        pub fn resetCommandPool(self: @This(), command_pool: raw.CommandPool, flags: raw.CommandPoolResetFlags) ResetCommandPoolError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetCommandPool", "vkResetCommandPool");
            const pfn = tbl(self.dispatch).resetCommandPool orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, command_pool, flags);
            switch (result) {
                .success => {},
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkAllocateCommandBuffers`
        pub fn allocateCommandBuffers(self: @This(), allocate_info: *const raw.CommandBufferAllocateInfo, command_buffers: []raw.CommandBuffer) AllocateCommandBuffersError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "allocateCommandBuffers", "vkAllocateCommandBuffers");
            const pfn = tbl(self.dispatch).allocateCommandBuffers orelse return error.CommandNotLoaded;
            std.debug.assert(command_buffers.len == allocate_info.command_buffer_count);
            const result = pfn(self.handle, allocate_info, command_buffers.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkFreeCommandBuffers`
        pub inline fn freeCommandBuffers(self: @This(), command_pool: raw.CommandPool, command_buffers: []const raw.CommandBuffer) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "freeCommandBuffers", "vkFreeCommandBuffers");
            const pfn = tbl(self.dispatch).freeCommandBuffers.?;
            pfn(self.handle, command_pool, @intCast(command_buffers.len), command_buffers.ptr);
        }

        /// `vkCreateEvent`
        pub fn createEvent(self: @This(), create_info: *const raw.EventCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateEventError!raw.Event {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createEvent", "vkCreateEvent");
            const pfn = tbl(self.dispatch).createEvent orelse return error.CommandNotLoaded;
            var out: raw.Event = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyEvent`
        pub inline fn destroyEvent(self: @This(), event: raw.Event, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyEvent", "vkDestroyEvent");
            const pfn = tbl(self.dispatch).destroyEvent.?;
            pfn(self.handle, event, allocator);
        }

        /// `vkGetEventStatus`
        pub fn getEventStatus(self: @This(), event: raw.Event) GetEventStatusError!GetEventStatusStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getEventStatus", "vkGetEventStatus");
            const pfn = tbl(self.dispatch).getEventStatus orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, event);
            const status: GetEventStatusStatus = switch (result) {
                .event_set => .event_set,
                .event_reset => .event_reset,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkSetEvent`
        pub fn setEvent(self: @This(), event: raw.Event) SetEventError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setEvent", "vkSetEvent");
            const pfn = tbl(self.dispatch).setEvent orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, event);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkResetEvent`
        pub fn resetEvent(self: @This(), event: raw.Event) ResetEventError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetEvent", "vkResetEvent");
            const pfn = tbl(self.dispatch).resetEvent orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, event);
            switch (result) {
                .success => {},
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateBufferView`
        pub fn createBufferView(self: @This(), create_info: *const raw.BufferViewCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateBufferViewError!raw.BufferView {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createBufferView", "vkCreateBufferView");
            const pfn = tbl(self.dispatch).createBufferView orelse return error.CommandNotLoaded;
            var out: raw.BufferView = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyBufferView`
        pub inline fn destroyBufferView(self: @This(), buffer_view: raw.BufferView, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyBufferView", "vkDestroyBufferView");
            const pfn = tbl(self.dispatch).destroyBufferView.?;
            pfn(self.handle, buffer_view, allocator);
        }

        /// `vkCreateShaderModule`
        pub fn createShaderModule(self: @This(), create_info: *const raw.ShaderModuleCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateShaderModuleError!raw.ShaderModule {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createShaderModule", "vkCreateShaderModule");
            const pfn = tbl(self.dispatch).createShaderModule orelse return error.CommandNotLoaded;
            var out: raw.ShaderModule = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_shader_nv => return error.InvalidShaderNV,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyShaderModule`
        pub inline fn destroyShaderModule(self: @This(), shader_module: raw.ShaderModule, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyShaderModule", "vkDestroyShaderModule");
            const pfn = tbl(self.dispatch).destroyShaderModule.?;
            pfn(self.handle, shader_module, allocator);
        }

        /// `vkCreatePipelineCache`
        pub fn createPipelineCache(self: @This(), create_info: *const raw.PipelineCacheCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreatePipelineCacheError!raw.PipelineCache {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createPipelineCache", "vkCreatePipelineCache");
            const pfn = tbl(self.dispatch).createPipelineCache orelse return error.CommandNotLoaded;
            var out: raw.PipelineCache = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyPipelineCache`
        pub inline fn destroyPipelineCache(self: @This(), pipeline_cache: raw.PipelineCache, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyPipelineCache", "vkDestroyPipelineCache");
            const pfn = tbl(self.dispatch).destroyPipelineCache.?;
            pfn(self.handle, pipeline_cache, allocator);
        }

        /// `vkGetPipelineCacheData`
        pub fn getPipelineCacheData(self: @This(), pipeline_cache: raw.PipelineCache, data: []u8) GetPipelineCacheDataError!GetPipelineCacheDataResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineCacheData", "vkGetPipelineCacheData");
            const pfn = tbl(self.dispatch).getPipelineCacheData orelse return error.CommandNotLoaded;
            var count: usize = @intCast(data.len);
            const result = pfn(self.handle, pipeline_cache, &count, @ptrCast(data.ptr));
            const status: GetPipelineCacheDataStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = data[0..count], .status = status };
        }

        /// `vkGetPipelineCacheData`
        pub fn getPipelineCacheDataAlloc(self: @This(), gpa: Allocator, pipeline_cache: raw.PipelineCache) (GetPipelineCacheDataError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineCacheData", "vkGetPipelineCacheData");
            const pfn = tbl(self.dispatch).getPipelineCacheData orelse return error.CommandNotLoaded;
            while (true) {
                var count: usize = 0;
                switch (pfn(self.handle, pipeline_cache, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(u8, count);
                errdefer gpa.free(buf);
                var n: usize = count;
                switch (pfn(self.handle, pipeline_cache, &n, @ptrCast(buf.ptr))) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkMergePipelineCaches`
        pub fn mergePipelineCaches(self: @This(), dst_cache: raw.PipelineCache, src_caches: []const raw.PipelineCache) MergePipelineCachesError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "mergePipelineCaches", "vkMergePipelineCaches");
            const pfn = tbl(self.dispatch).mergePipelineCaches orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, dst_cache, @intCast(src_caches.len), src_caches.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateComputePipelines`
        pub fn createComputePipelines(self: @This(), pipeline_cache: raw.PipelineCache, create_infos: []const raw.ComputePipelineCreateInfo, pipelines: []raw.Pipeline, allocator: ?*const raw.AllocationCallbacks) CreateComputePipelinesError!CreateComputePipelinesStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createComputePipelines", "vkCreateComputePipelines");
            const pfn = tbl(self.dispatch).createComputePipelines orelse return error.CommandNotLoaded;
            std.debug.assert(pipelines.len == create_infos.len);
            const result = pfn(self.handle, pipeline_cache, @intCast(create_infos.len), create_infos.ptr, allocator, pipelines.ptr);
            const status: CreateComputePipelinesStatus = switch (result) {
                .success => .success,
                .pipeline_compile_required => .pipeline_compile_required,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_shader_nv => return error.InvalidShaderNV,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkDestroyPipeline`
        pub inline fn destroyPipeline(self: @This(), pipeline: raw.Pipeline, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyPipeline", "vkDestroyPipeline");
            const pfn = tbl(self.dispatch).destroyPipeline.?;
            pfn(self.handle, pipeline, allocator);
        }

        /// `vkCreatePipelineLayout`
        pub fn createPipelineLayout(self: @This(), create_info: *const raw.PipelineLayoutCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreatePipelineLayoutError!raw.PipelineLayout {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createPipelineLayout", "vkCreatePipelineLayout");
            const pfn = tbl(self.dispatch).createPipelineLayout orelse return error.CommandNotLoaded;
            var out: raw.PipelineLayout = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyPipelineLayout`
        pub inline fn destroyPipelineLayout(self: @This(), pipeline_layout: raw.PipelineLayout, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyPipelineLayout", "vkDestroyPipelineLayout");
            const pfn = tbl(self.dispatch).destroyPipelineLayout.?;
            pfn(self.handle, pipeline_layout, allocator);
        }

        /// `vkCreateSampler`
        pub fn createSampler(self: @This(), create_info: *const raw.SamplerCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateSamplerError!raw.Sampler {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createSampler", "vkCreateSampler");
            const pfn = tbl(self.dispatch).createSampler orelse return error.CommandNotLoaded;
            var out: raw.Sampler = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroySampler`
        pub inline fn destroySampler(self: @This(), sampler: raw.Sampler, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroySampler", "vkDestroySampler");
            const pfn = tbl(self.dispatch).destroySampler.?;
            pfn(self.handle, sampler, allocator);
        }

        /// `vkCreateDescriptorSetLayout`
        pub fn createDescriptorSetLayout(self: @This(), create_info: *const raw.DescriptorSetLayoutCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateDescriptorSetLayoutError!raw.DescriptorSetLayout {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDescriptorSetLayout", "vkCreateDescriptorSetLayout");
            const pfn = tbl(self.dispatch).createDescriptorSetLayout orelse return error.CommandNotLoaded;
            var out: raw.DescriptorSetLayout = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyDescriptorSetLayout`
        pub inline fn destroyDescriptorSetLayout(self: @This(), descriptor_set_layout: raw.DescriptorSetLayout, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDescriptorSetLayout", "vkDestroyDescriptorSetLayout");
            const pfn = tbl(self.dispatch).destroyDescriptorSetLayout.?;
            pfn(self.handle, descriptor_set_layout, allocator);
        }

        /// `vkCreateDescriptorPool`
        pub fn createDescriptorPool(self: @This(), create_info: *const raw.DescriptorPoolCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateDescriptorPoolError!raw.DescriptorPool {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDescriptorPool", "vkCreateDescriptorPool");
            const pfn = tbl(self.dispatch).createDescriptorPool orelse return error.CommandNotLoaded;
            var out: raw.DescriptorPool = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_fragmentation => return error.Fragmentation,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyDescriptorPool`
        pub inline fn destroyDescriptorPool(self: @This(), descriptor_pool: raw.DescriptorPool, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDescriptorPool", "vkDestroyDescriptorPool");
            const pfn = tbl(self.dispatch).destroyDescriptorPool.?;
            pfn(self.handle, descriptor_pool, allocator);
        }

        /// `vkResetDescriptorPool`
        pub fn resetDescriptorPool(self: @This(), descriptor_pool: raw.DescriptorPool, flags: raw.DescriptorPoolResetFlags) ResetDescriptorPoolError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetDescriptorPool", "vkResetDescriptorPool");
            const pfn = tbl(self.dispatch).resetDescriptorPool orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, descriptor_pool, flags);
            switch (result) {
                .success => {},
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkAllocateDescriptorSets`
        pub fn allocateDescriptorSets(self: @This(), allocate_info: *const raw.DescriptorSetAllocateInfo, descriptor_sets: []raw.DescriptorSet) AllocateDescriptorSetsError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "allocateDescriptorSets", "vkAllocateDescriptorSets");
            const pfn = tbl(self.dispatch).allocateDescriptorSets orelse return error.CommandNotLoaded;
            std.debug.assert(descriptor_sets.len == allocate_info.descriptor_set_count);
            const result = pfn(self.handle, allocate_info, descriptor_sets.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_fragmented_pool => return error.FragmentedPool,
                .error_out_of_pool_memory => return error.OutOfPoolMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkFreeDescriptorSets`
        pub fn freeDescriptorSets(self: @This(), descriptor_pool: raw.DescriptorPool, descriptor_sets: []const raw.DescriptorSet) FreeDescriptorSetsError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "freeDescriptorSets", "vkFreeDescriptorSets");
            const pfn = tbl(self.dispatch).freeDescriptorSets orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, descriptor_pool, @intCast(descriptor_sets.len), descriptor_sets.ptr);
            switch (result) {
                .success => {},
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkUpdateDescriptorSets`
        pub inline fn updateDescriptorSets(self: @This(), descriptor_writes: []const raw.WriteDescriptorSet, descriptor_copies: []const raw.CopyDescriptorSet) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "updateDescriptorSets", "vkUpdateDescriptorSets");
            const pfn = tbl(self.dispatch).updateDescriptorSets.?;
            pfn(self.handle, @intCast(descriptor_writes.len), descriptor_writes.ptr, @intCast(descriptor_copies.len), descriptor_copies.ptr);
        }

        /// `vkCreateGraphicsPipelines`
        pub fn createGraphicsPipelines(self: @This(), pipeline_cache: raw.PipelineCache, create_infos: []const raw.GraphicsPipelineCreateInfo, pipelines: []raw.Pipeline, allocator: ?*const raw.AllocationCallbacks) CreateGraphicsPipelinesError!CreateGraphicsPipelinesStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createGraphicsPipelines", "vkCreateGraphicsPipelines");
            const pfn = tbl(self.dispatch).createGraphicsPipelines orelse return error.CommandNotLoaded;
            std.debug.assert(pipelines.len == create_infos.len);
            const result = pfn(self.handle, pipeline_cache, @intCast(create_infos.len), create_infos.ptr, allocator, pipelines.ptr);
            const status: CreateGraphicsPipelinesStatus = switch (result) {
                .success => .success,
                .pipeline_compile_required => .pipeline_compile_required,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_shader_nv => return error.InvalidShaderNV,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCreateFramebuffer`
        pub fn createFramebuffer(self: @This(), create_info: *const raw.FramebufferCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateFramebufferError!raw.Framebuffer {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createFramebuffer", "vkCreateFramebuffer");
            const pfn = tbl(self.dispatch).createFramebuffer orelse return error.CommandNotLoaded;
            var out: raw.Framebuffer = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyFramebuffer`
        pub inline fn destroyFramebuffer(self: @This(), framebuffer: raw.Framebuffer, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyFramebuffer", "vkDestroyFramebuffer");
            const pfn = tbl(self.dispatch).destroyFramebuffer.?;
            pfn(self.handle, framebuffer, allocator);
        }

        /// `vkCreateRenderPass`
        pub fn createRenderPass(self: @This(), create_info: *const raw.RenderPassCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateRenderPassError!raw.RenderPass {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createRenderPass", "vkCreateRenderPass");
            const pfn = tbl(self.dispatch).createRenderPass orelse return error.CommandNotLoaded;
            var out: raw.RenderPass = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyRenderPass`
        pub inline fn destroyRenderPass(self: @This(), render_pass: raw.RenderPass, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyRenderPass", "vkDestroyRenderPass");
            const pfn = tbl(self.dispatch).destroyRenderPass.?;
            pfn(self.handle, render_pass, allocator);
        }

        /// `vkGetRenderAreaGranularity`
        pub fn getRenderAreaGranularity(self: @This(), render_pass: raw.RenderPass) raw.Extent2D {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRenderAreaGranularity", "vkGetRenderAreaGranularity");
            const pfn = tbl(self.dispatch).getRenderAreaGranularity.?;
            var out: raw.Extent2D = undefined;
            pfn(self.handle, render_pass, &out);
            return out;
        }

        /// `vkBindBufferMemory2`
        pub fn bindBufferMemory2(self: @This(), bind_infos: []const raw.BindBufferMemoryInfo) BindBufferMemory2Error!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindBufferMemory2", "vkBindBufferMemory2");
            const pfn = tbl(self.dispatch).bindBufferMemory2 orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_infos.len), bind_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkBindImageMemory2`
        pub fn bindImageMemory2(self: @This(), bind_infos: []const raw.BindImageMemoryInfo) BindImageMemory2Error!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindImageMemory2", "vkBindImageMemory2");
            const pfn = tbl(self.dispatch).bindImageMemory2 orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_infos.len), bind_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDeviceGroupPeerMemoryFeatures`
        pub fn getDeviceGroupPeerMemoryFeatures(self: @This(), heap_index: u32, local_device_index: u32, remote_device_index: u32) raw.PeerMemoryFeatureFlags {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceGroupPeerMemoryFeatures", "vkGetDeviceGroupPeerMemoryFeatures");
            const pfn = tbl(self.dispatch).getDeviceGroupPeerMemoryFeatures.?;
            var out: raw.PeerMemoryFeatureFlags = undefined;
            pfn(self.handle, heap_index, local_device_index, remote_device_index, &out);
            return out;
        }

        /// `vkGetImageMemoryRequirements2`
        pub fn getImageMemoryRequirements2(self: @This(), info: *const raw.ImageMemoryRequirementsInfo2) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageMemoryRequirements2", "vkGetImageMemoryRequirements2");
            const pfn = tbl(self.dispatch).getImageMemoryRequirements2.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetImageMemoryRequirements2`
        pub fn getImageMemoryRequirements2Into(self: @This(), info: *const raw.ImageMemoryRequirementsInfo2, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageMemoryRequirements2", "vkGetImageMemoryRequirements2");
            const pfn = tbl(self.dispatch).getImageMemoryRequirements2.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetBufferMemoryRequirements2`
        pub fn getBufferMemoryRequirements2(self: @This(), info: *const raw.BufferMemoryRequirementsInfo2) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferMemoryRequirements2", "vkGetBufferMemoryRequirements2");
            const pfn = tbl(self.dispatch).getBufferMemoryRequirements2.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetBufferMemoryRequirements2`
        pub fn getBufferMemoryRequirements2Into(self: @This(), info: *const raw.BufferMemoryRequirementsInfo2, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferMemoryRequirements2", "vkGetBufferMemoryRequirements2");
            const pfn = tbl(self.dispatch).getBufferMemoryRequirements2.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetImageSparseMemoryRequirements2`
        pub fn getImageSparseMemoryRequirements2(self: @This(), info: *const raw.ImageSparseMemoryRequirementsInfo2, sparse_memory_requirements: []raw.SparseImageMemoryRequirements2) []raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSparseMemoryRequirements2", "vkGetImageSparseMemoryRequirements2");
            const pfn = tbl(self.dispatch).getImageSparseMemoryRequirements2.?;
            var count: u32 = @intCast(sparse_memory_requirements.len);
            pfn(self.handle, info, &count, sparse_memory_requirements.ptr);
            return sparse_memory_requirements[0..count];
        }

        /// `vkGetImageSparseMemoryRequirements2`
        pub fn getImageSparseMemoryRequirements2Alloc(self: @This(), gpa: Allocator, info: *const raw.ImageSparseMemoryRequirementsInfo2) Allocator.Error![]raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSparseMemoryRequirements2", "vkGetImageSparseMemoryRequirements2");
            const pfn = tbl(self.dispatch).getImageSparseMemoryRequirements2.?;
            var count: u32 = 0;
            pfn(self.handle, info, &count, null);
            const buf = try gpa.alloc(raw.SparseImageMemoryRequirements2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, info, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkTrimCommandPool`
        pub inline fn trimCommandPool(self: @This(), command_pool: raw.CommandPool, flags: raw.CommandPoolTrimFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "trimCommandPool", "vkTrimCommandPool");
            const pfn = tbl(self.dispatch).trimCommandPool.?;
            pfn(self.handle, command_pool, flags);
        }

        /// `vkGetDeviceQueue2`
        pub fn getDeviceQueue2(self: @This(), queue_info: *const raw.DeviceQueueInfo2) raw.Queue {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceQueue2", "vkGetDeviceQueue2");
            const pfn = tbl(self.dispatch).getDeviceQueue2.?;
            var out: raw.Queue = undefined;
            pfn(self.handle, queue_info, &out);
            return out;
        }

        /// `vkCreateDescriptorUpdateTemplate`
        pub fn createDescriptorUpdateTemplate(self: @This(), create_info: *const raw.DescriptorUpdateTemplateCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateDescriptorUpdateTemplateError!raw.DescriptorUpdateTemplate {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDescriptorUpdateTemplate", "vkCreateDescriptorUpdateTemplate");
            const pfn = tbl(self.dispatch).createDescriptorUpdateTemplate orelse return error.CommandNotLoaded;
            var out: raw.DescriptorUpdateTemplate = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyDescriptorUpdateTemplate`
        pub inline fn destroyDescriptorUpdateTemplate(self: @This(), descriptor_update_template: raw.DescriptorUpdateTemplate, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDescriptorUpdateTemplate", "vkDestroyDescriptorUpdateTemplate");
            const pfn = tbl(self.dispatch).destroyDescriptorUpdateTemplate.?;
            pfn(self.handle, descriptor_update_template, allocator);
        }

        /// `vkUpdateDescriptorSetWithTemplate`
        pub inline fn updateDescriptorSetWithTemplate(self: @This(), descriptor_set: raw.DescriptorSet, descriptor_update_template: raw.DescriptorUpdateTemplate, data: ?*const anyopaque) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "updateDescriptorSetWithTemplate", "vkUpdateDescriptorSetWithTemplate");
            const pfn = tbl(self.dispatch).updateDescriptorSetWithTemplate.?;
            pfn(self.handle, descriptor_set, descriptor_update_template, data);
        }

        /// `vkGetDescriptorSetLayoutSupport`
        pub fn getDescriptorSetLayoutSupport(self: @This(), create_info: *const raw.DescriptorSetLayoutCreateInfo) raw.DescriptorSetLayoutSupport {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutSupport", "vkGetDescriptorSetLayoutSupport");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutSupport.?;
            var out: raw.DescriptorSetLayoutSupport = undefined;
            out.s_type = .descriptor_set_layout_support;
            out.p_next = null;
            pfn(self.handle, create_info, &out);
            return out;
        }

        /// `vkGetDescriptorSetLayoutSupport`
        pub fn getDescriptorSetLayoutSupportInto(self: @This(), create_info: *const raw.DescriptorSetLayoutCreateInfo, out: *raw.DescriptorSetLayoutSupport) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutSupport", "vkGetDescriptorSetLayoutSupport");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutSupport.?;
            pfn(self.handle, create_info, out);
        }
        /// `vkCreateSamplerYcbcrConversion`
        pub fn createSamplerYcbcrConversion(self: @This(), create_info: *const raw.SamplerYcbcrConversionCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateSamplerYcbcrConversionError!raw.SamplerYcbcrConversion {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createSamplerYcbcrConversion", "vkCreateSamplerYcbcrConversion");
            const pfn = tbl(self.dispatch).createSamplerYcbcrConversion orelse return error.CommandNotLoaded;
            var out: raw.SamplerYcbcrConversion = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroySamplerYcbcrConversion`
        pub inline fn destroySamplerYcbcrConversion(self: @This(), ycbcr_conversion: raw.SamplerYcbcrConversion, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroySamplerYcbcrConversion", "vkDestroySamplerYcbcrConversion");
            const pfn = tbl(self.dispatch).destroySamplerYcbcrConversion.?;
            pfn(self.handle, ycbcr_conversion, allocator);
        }

        /// `vkResetQueryPool`
        pub inline fn resetQueryPool(self: @This(), query_pool: raw.QueryPool, first_query: u32, query_count: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetQueryPool", "vkResetQueryPool");
            const pfn = tbl(self.dispatch).resetQueryPool.?;
            pfn(self.handle, query_pool, first_query, query_count);
        }

        /// `vkGetSemaphoreCounterValue`
        pub fn getSemaphoreCounterValue(self: @This(), semaphore: raw.Semaphore) GetSemaphoreCounterValueError!u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSemaphoreCounterValue", "vkGetSemaphoreCounterValue");
            const pfn = tbl(self.dispatch).getSemaphoreCounterValue orelse return error.CommandNotLoaded;
            var out: u64 = undefined;
            const result = pfn(self.handle, semaphore, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkWaitSemaphores`
        pub fn waitSemaphores(self: @This(), wait_info: *const raw.SemaphoreWaitInfo, timeout: u64) WaitSemaphoresError!WaitSemaphoresStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "waitSemaphores", "vkWaitSemaphores");
            const pfn = tbl(self.dispatch).waitSemaphores orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, wait_info, timeout);
            const status: WaitSemaphoresStatus = switch (result) {
                .success => .success,
                .timeout => .timeout,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkSignalSemaphore`
        pub fn signalSemaphore(self: @This(), signal_info: *const raw.SemaphoreSignalInfo) SignalSemaphoreError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "signalSemaphore", "vkSignalSemaphore");
            const pfn = tbl(self.dispatch).signalSemaphore orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, signal_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetBufferDeviceAddress`
        pub inline fn getBufferDeviceAddress(self: @This(), info: *const raw.BufferDeviceAddressInfo) raw.DeviceAddress {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferDeviceAddress", "vkGetBufferDeviceAddress");
            const pfn = tbl(self.dispatch).getBufferDeviceAddress.?;
            return pfn(self.handle, info);
        }

        /// `vkGetBufferOpaqueCaptureAddress`
        pub inline fn getBufferOpaqueCaptureAddress(self: @This(), info: *const raw.BufferDeviceAddressInfo) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferOpaqueCaptureAddress", "vkGetBufferOpaqueCaptureAddress");
            const pfn = tbl(self.dispatch).getBufferOpaqueCaptureAddress.?;
            return pfn(self.handle, info);
        }

        /// `vkGetDeviceMemoryOpaqueCaptureAddress`
        pub inline fn getDeviceMemoryOpaqueCaptureAddress(self: @This(), info: *const raw.DeviceMemoryOpaqueCaptureAddressInfo) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceMemoryOpaqueCaptureAddress", "vkGetDeviceMemoryOpaqueCaptureAddress");
            const pfn = tbl(self.dispatch).getDeviceMemoryOpaqueCaptureAddress.?;
            return pfn(self.handle, info);
        }

        /// `vkCreateRenderPass2`
        pub fn createRenderPass2(self: @This(), create_info: *const raw.RenderPassCreateInfo2, allocator: ?*const raw.AllocationCallbacks) CreateRenderPass2Error!raw.RenderPass {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createRenderPass2", "vkCreateRenderPass2");
            const pfn = tbl(self.dispatch).createRenderPass2 orelse return error.CommandNotLoaded;
            var out: raw.RenderPass = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreatePrivateDataSlot`
        pub fn createPrivateDataSlot(self: @This(), create_info: *const raw.PrivateDataSlotCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreatePrivateDataSlotError!raw.PrivateDataSlot {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createPrivateDataSlot", "vkCreatePrivateDataSlot");
            const pfn = tbl(self.dispatch).createPrivateDataSlot orelse return error.CommandNotLoaded;
            var out: raw.PrivateDataSlot = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyPrivateDataSlot`
        pub inline fn destroyPrivateDataSlot(self: @This(), private_data_slot: raw.PrivateDataSlot, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyPrivateDataSlot", "vkDestroyPrivateDataSlot");
            const pfn = tbl(self.dispatch).destroyPrivateDataSlot.?;
            pfn(self.handle, private_data_slot, allocator);
        }

        /// `vkSetPrivateData`
        pub fn setPrivateData(self: @This(), object_type: raw.ObjectType, object_handle: u64, private_data_slot: raw.PrivateDataSlot, data: u64) SetPrivateDataError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setPrivateData", "vkSetPrivateData");
            const pfn = tbl(self.dispatch).setPrivateData orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, object_type, object_handle, private_data_slot, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetPrivateData`
        pub fn getPrivateData(self: @This(), object_type: raw.ObjectType, object_handle: u64, private_data_slot: raw.PrivateDataSlot) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPrivateData", "vkGetPrivateData");
            const pfn = tbl(self.dispatch).getPrivateData.?;
            var out: u64 = undefined;
            pfn(self.handle, object_type, object_handle, private_data_slot, &out);
            return out;
        }

        /// `vkGetDeviceBufferMemoryRequirements`
        pub fn getDeviceBufferMemoryRequirements(self: @This(), info: *const raw.DeviceBufferMemoryRequirements) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceBufferMemoryRequirements", "vkGetDeviceBufferMemoryRequirements");
            const pfn = tbl(self.dispatch).getDeviceBufferMemoryRequirements.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDeviceBufferMemoryRequirements`
        pub fn getDeviceBufferMemoryRequirementsInto(self: @This(), info: *const raw.DeviceBufferMemoryRequirements, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceBufferMemoryRequirements", "vkGetDeviceBufferMemoryRequirements");
            const pfn = tbl(self.dispatch).getDeviceBufferMemoryRequirements.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetDeviceImageMemoryRequirements`
        pub fn getDeviceImageMemoryRequirements(self: @This(), info: *const raw.DeviceImageMemoryRequirements) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageMemoryRequirements", "vkGetDeviceImageMemoryRequirements");
            const pfn = tbl(self.dispatch).getDeviceImageMemoryRequirements.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDeviceImageMemoryRequirements`
        pub fn getDeviceImageMemoryRequirementsInto(self: @This(), info: *const raw.DeviceImageMemoryRequirements, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageMemoryRequirements", "vkGetDeviceImageMemoryRequirements");
            const pfn = tbl(self.dispatch).getDeviceImageMemoryRequirements.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetDeviceImageSparseMemoryRequirements`
        pub fn getDeviceImageSparseMemoryRequirements(self: @This(), info: *const raw.DeviceImageMemoryRequirements, sparse_memory_requirements: []raw.SparseImageMemoryRequirements2) []raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSparseMemoryRequirements", "vkGetDeviceImageSparseMemoryRequirements");
            const pfn = tbl(self.dispatch).getDeviceImageSparseMemoryRequirements.?;
            var count: u32 = @intCast(sparse_memory_requirements.len);
            pfn(self.handle, info, &count, sparse_memory_requirements.ptr);
            return sparse_memory_requirements[0..count];
        }

        /// `vkGetDeviceImageSparseMemoryRequirements`
        pub fn getDeviceImageSparseMemoryRequirementsAlloc(self: @This(), gpa: Allocator, info: *const raw.DeviceImageMemoryRequirements) Allocator.Error![]raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSparseMemoryRequirements", "vkGetDeviceImageSparseMemoryRequirements");
            const pfn = tbl(self.dispatch).getDeviceImageSparseMemoryRequirements.?;
            var count: u32 = 0;
            pfn(self.handle, info, &count, null);
            const buf = try gpa.alloc(raw.SparseImageMemoryRequirements2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, info, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkMapMemory2`
        pub fn mapMemory2(self: @This(), memory_map_info: *const raw.MemoryMapInfo) MapMemory2Error!*anyopaque {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "mapMemory2", "vkMapMemory2");
            const pfn = tbl(self.dispatch).mapMemory2 orelse return error.CommandNotLoaded;
            var out: *anyopaque = undefined;
            const result = pfn(self.handle, memory_map_info, @ptrCast(&out));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkUnmapMemory2`
        pub fn unmapMemory2(self: @This(), memory_unmap_info: *const raw.MemoryUnmapInfo) UnmapMemory2Error!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "unmapMemory2", "vkUnmapMemory2");
            const pfn = tbl(self.dispatch).unmapMemory2 orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, memory_unmap_info);
            switch (result) {
                .success => {},
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDeviceImageSubresourceLayout`
        pub fn getDeviceImageSubresourceLayout(self: @This(), info: *const raw.DeviceImageSubresourceInfo) raw.SubresourceLayout2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSubresourceLayout", "vkGetDeviceImageSubresourceLayout");
            const pfn = tbl(self.dispatch).getDeviceImageSubresourceLayout.?;
            var out: raw.SubresourceLayout2 = undefined;
            out.s_type = .subresource_layout_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDeviceImageSubresourceLayout`
        pub fn getDeviceImageSubresourceLayoutInto(self: @This(), info: *const raw.DeviceImageSubresourceInfo, out: *raw.SubresourceLayout2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSubresourceLayout", "vkGetDeviceImageSubresourceLayout");
            const pfn = tbl(self.dispatch).getDeviceImageSubresourceLayout.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetImageSubresourceLayout2`
        pub fn getImageSubresourceLayout2(self: @This(), image: raw.Image, subresource: *const raw.ImageSubresource2) raw.SubresourceLayout2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSubresourceLayout2", "vkGetImageSubresourceLayout2");
            const pfn = tbl(self.dispatch).getImageSubresourceLayout2.?;
            var out: raw.SubresourceLayout2 = undefined;
            out.s_type = .subresource_layout_2;
            out.p_next = null;
            pfn(self.handle, image, subresource, &out);
            return out;
        }

        /// `vkGetImageSubresourceLayout2`
        pub fn getImageSubresourceLayout2Into(self: @This(), image: raw.Image, subresource: *const raw.ImageSubresource2, out: *raw.SubresourceLayout2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSubresourceLayout2", "vkGetImageSubresourceLayout2");
            const pfn = tbl(self.dispatch).getImageSubresourceLayout2.?;
            pfn(self.handle, image, subresource, out);
        }
        /// `vkCopyMemoryToImage`
        pub fn copyMemoryToImage(self: @This(), copy_memory_to_image_info: *const raw.CopyMemoryToImageInfo) CopyMemoryToImageError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyMemoryToImage", "vkCopyMemoryToImage");
            const pfn = tbl(self.dispatch).copyMemoryToImage orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, copy_memory_to_image_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCopyImageToMemory`
        pub fn copyImageToMemory(self: @This(), copy_image_to_memory_info: *const raw.CopyImageToMemoryInfo) CopyImageToMemoryError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyImageToMemory", "vkCopyImageToMemory");
            const pfn = tbl(self.dispatch).copyImageToMemory orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, copy_image_to_memory_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCopyImageToImage`
        pub fn copyImageToImage(self: @This(), copy_image_to_image_info: *const raw.CopyImageToImageInfo) CopyImageToImageError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyImageToImage", "vkCopyImageToImage");
            const pfn = tbl(self.dispatch).copyImageToImage orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, copy_image_to_image_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkTransitionImageLayout`
        pub fn transitionImageLayout(self: @This(), transitions: []const raw.HostImageLayoutTransitionInfo) TransitionImageLayoutError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "transitionImageLayout", "vkTransitionImageLayout");
            const pfn = tbl(self.dispatch).transitionImageLayout orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(transitions.len), transitions.ptr);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetRenderingAreaGranularity`
        pub fn getRenderingAreaGranularity(self: @This(), rendering_area_info: *const raw.RenderingAreaInfo) raw.Extent2D {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRenderingAreaGranularity", "vkGetRenderingAreaGranularity");
            const pfn = tbl(self.dispatch).getRenderingAreaGranularity.?;
            var out: raw.Extent2D = undefined;
            pfn(self.handle, rendering_area_info, &out);
            return out;
        }

        /// `vkCreateSwapchainKHR`
        pub fn createSwapchainKHR(self: @This(), create_info: *const raw.SwapchainCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateSwapchainKHRError!raw.SwapchainKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createSwapchainKHR", "vkCreateSwapchainKHR");
            const pfn = tbl(self.dispatch).createSwapchainKHR orelse return error.CommandNotLoaded;
            var out: raw.SwapchainKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_native_window_in_use_khr => return error.NativeWindowInUseKHR,
                .error_initialization_failed => return error.InitializationFailed,
                .error_compression_exhausted_ext => return error.CompressionExhaustedEXT,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroySwapchainKHR`
        pub inline fn destroySwapchainKHR(self: @This(), swapchain: raw.SwapchainKHR, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroySwapchainKHR", "vkDestroySwapchainKHR");
            const pfn = tbl(self.dispatch).destroySwapchainKHR.?;
            pfn(self.handle, swapchain, allocator);
        }

        /// `vkGetSwapchainImagesKHR`
        pub fn getSwapchainImagesKHR(self: @This(), swapchain: raw.SwapchainKHR, swapchain_images: []raw.Image) GetSwapchainImagesKHRError!GetSwapchainImagesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSwapchainImagesKHR", "vkGetSwapchainImagesKHR");
            const pfn = tbl(self.dispatch).getSwapchainImagesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(swapchain_images.len);
            const result = pfn(self.handle, swapchain, &count, swapchain_images.ptr);
            const status: GetSwapchainImagesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = swapchain_images[0..count], .status = status };
        }

        /// `vkGetSwapchainImagesKHR`
        pub fn getSwapchainImagesKHRAlloc(self: @This(), gpa: Allocator, swapchain: raw.SwapchainKHR) (GetSwapchainImagesKHRError || Allocator.Error)![]raw.Image {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSwapchainImagesKHR", "vkGetSwapchainImagesKHR");
            const pfn = tbl(self.dispatch).getSwapchainImagesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, swapchain, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.Image, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, swapchain, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkAcquireNextImageKHR`
        pub fn acquireNextImageKHR(self: @This(), swapchain: raw.SwapchainKHR, timeout: u64, semaphore: raw.Semaphore, fence: raw.Fence) AcquireNextImageKHRError!AcquireNextImageKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquireNextImageKHR", "vkAcquireNextImageKHR");
            const pfn = tbl(self.dispatch).acquireNextImageKHR orelse return error.CommandNotLoaded;
            var out: u32 = undefined;
            const result = pfn(self.handle, swapchain, timeout, semaphore, fence, &out);
            const status: AcquireNextImageKHRStatus = switch (result) {
                .success => .success,
                .timeout => .timeout,
                .not_ready => .not_ready,
                .suboptimal_khr => .suboptimal_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_full_screen_exclusive_mode_lost_ext => return error.FullScreenExclusiveModeLostEXT,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = out, .status = status };
        }

        /// `vkGetDeviceGroupPresentCapabilitiesKHR`
        pub fn getDeviceGroupPresentCapabilitiesKHR(self: @This()) GetDeviceGroupPresentCapabilitiesKHRError!raw.DeviceGroupPresentCapabilitiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceGroupPresentCapabilitiesKHR", "vkGetDeviceGroupPresentCapabilitiesKHR");
            const pfn = tbl(self.dispatch).getDeviceGroupPresentCapabilitiesKHR orelse return error.CommandNotLoaded;
            var out: raw.DeviceGroupPresentCapabilitiesKHR = undefined;
            out.s_type = .device_group_present_capabilities_khr;
            out.p_next = null;
            const result = pfn(self.handle, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetDeviceGroupPresentCapabilitiesKHR`
        pub fn getDeviceGroupPresentCapabilitiesKHRInto(self: @This(), out: *raw.DeviceGroupPresentCapabilitiesKHR) GetDeviceGroupPresentCapabilitiesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceGroupPresentCapabilitiesKHR", "vkGetDeviceGroupPresentCapabilitiesKHR");
            const pfn = tbl(self.dispatch).getDeviceGroupPresentCapabilitiesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetDeviceGroupSurfacePresentModesKHR`
        pub fn getDeviceGroupSurfacePresentModesKHR(self: @This(), surface: raw.SurfaceKHR) GetDeviceGroupSurfacePresentModesKHRError!raw.DeviceGroupPresentModeFlagsKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceGroupSurfacePresentModesKHR", "vkGetDeviceGroupSurfacePresentModesKHR");
            const pfn = tbl(self.dispatch).getDeviceGroupSurfacePresentModesKHR orelse return error.CommandNotLoaded;
            var out: raw.DeviceGroupPresentModeFlagsKHR = undefined;
            const result = pfn(self.handle, surface, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkAcquireNextImage2KHR`
        pub fn acquireNextImage2KHR(self: @This(), acquire_info: *const raw.AcquireNextImageInfoKHR) AcquireNextImage2KHRError!AcquireNextImage2KHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquireNextImage2KHR", "vkAcquireNextImage2KHR");
            const pfn = tbl(self.dispatch).acquireNextImage2KHR orelse return error.CommandNotLoaded;
            var out: u32 = undefined;
            const result = pfn(self.handle, acquire_info, &out);
            const status: AcquireNextImage2KHRStatus = switch (result) {
                .success => .success,
                .timeout => .timeout,
                .not_ready => .not_ready,
                .suboptimal_khr => .suboptimal_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_full_screen_exclusive_mode_lost_ext => return error.FullScreenExclusiveModeLostEXT,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = out, .status = status };
        }

        /// `vkCreateSharedSwapchainsKHR`
        pub fn createSharedSwapchainsKHR(self: @This(), create_infos: []const raw.SwapchainCreateInfoKHR, swapchains: []raw.SwapchainKHR, allocator: ?*const raw.AllocationCallbacks) CreateSharedSwapchainsKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createSharedSwapchainsKHR", "vkCreateSharedSwapchainsKHR");
            const pfn = tbl(self.dispatch).createSharedSwapchainsKHR orelse return error.CommandNotLoaded;
            std.debug.assert(swapchains.len == create_infos.len);
            const result = pfn(self.handle, @intCast(create_infos.len), create_infos.ptr, allocator, swapchains.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_incompatible_display_khr => return error.IncompatibleDisplayKHR,
                .error_device_lost => return error.DeviceLost,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkDebugMarkerSetObjectTagEXT`
        pub fn debugMarkerSetObjectTagEXT(self: @This(), tag_info: *const raw.DebugMarkerObjectTagInfoEXT) DebugMarkerSetObjectTagEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "debugMarkerSetObjectTagEXT", "vkDebugMarkerSetObjectTagEXT");
            const pfn = tbl(self.dispatch).debugMarkerSetObjectTagEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, tag_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkDebugMarkerSetObjectNameEXT`
        pub fn debugMarkerSetObjectNameEXT(self: @This(), name_info: *const raw.DebugMarkerObjectNameInfoEXT) DebugMarkerSetObjectNameEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "debugMarkerSetObjectNameEXT", "vkDebugMarkerSetObjectNameEXT");
            const pfn = tbl(self.dispatch).debugMarkerSetObjectNameEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, name_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateVideoSessionKHR`
        pub fn createVideoSessionKHR(self: @This(), create_info: *const raw.VideoSessionCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateVideoSessionKHRError!raw.VideoSessionKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createVideoSessionKHR", "vkCreateVideoSessionKHR");
            const pfn = tbl(self.dispatch).createVideoSessionKHR orelse return error.CommandNotLoaded;
            var out: raw.VideoSessionKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_video_std_version_not_supported_khr => return error.VideoStdVersionNotSupportedKHR,
                .error_invalid_video_std_parameters_khr => return error.InvalidVideoStdParametersKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyVideoSessionKHR`
        pub inline fn destroyVideoSessionKHR(self: @This(), video_session: raw.VideoSessionKHR, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyVideoSessionKHR", "vkDestroyVideoSessionKHR");
            const pfn = tbl(self.dispatch).destroyVideoSessionKHR.?;
            pfn(self.handle, video_session, allocator);
        }

        /// `vkGetVideoSessionMemoryRequirementsKHR`
        pub fn getVideoSessionMemoryRequirementsKHR(self: @This(), video_session: raw.VideoSessionKHR, memory_requirements: []raw.VideoSessionMemoryRequirementsKHR) GetVideoSessionMemoryRequirementsKHRError!GetVideoSessionMemoryRequirementsKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getVideoSessionMemoryRequirementsKHR", "vkGetVideoSessionMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getVideoSessionMemoryRequirementsKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(memory_requirements.len);
            const result = pfn(self.handle, video_session, &count, memory_requirements.ptr);
            const status: GetVideoSessionMemoryRequirementsKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = memory_requirements[0..count], .status = status };
        }

        /// `vkGetVideoSessionMemoryRequirementsKHR`
        pub fn getVideoSessionMemoryRequirementsKHRAlloc(self: @This(), gpa: Allocator, video_session: raw.VideoSessionKHR) (GetVideoSessionMemoryRequirementsKHRError || Allocator.Error)![]raw.VideoSessionMemoryRequirementsKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getVideoSessionMemoryRequirementsKHR", "vkGetVideoSessionMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getVideoSessionMemoryRequirementsKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, video_session, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.VideoSessionMemoryRequirementsKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, video_session, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkBindVideoSessionMemoryKHR`
        pub fn bindVideoSessionMemoryKHR(self: @This(), video_session: raw.VideoSessionKHR, bind_session_memory_infos: []const raw.BindVideoSessionMemoryInfoKHR) BindVideoSessionMemoryKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindVideoSessionMemoryKHR", "vkBindVideoSessionMemoryKHR");
            const pfn = tbl(self.dispatch).bindVideoSessionMemoryKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, video_session, @intCast(bind_session_memory_infos.len), bind_session_memory_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateVideoSessionParametersKHR`
        pub fn createVideoSessionParametersKHR(self: @This(), create_info: *const raw.VideoSessionParametersCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateVideoSessionParametersKHRError!raw.VideoSessionParametersKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createVideoSessionParametersKHR", "vkCreateVideoSessionParametersKHR");
            const pfn = tbl(self.dispatch).createVideoSessionParametersKHR orelse return error.CommandNotLoaded;
            var out: raw.VideoSessionParametersKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_invalid_video_std_parameters_khr => return error.InvalidVideoStdParametersKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkUpdateVideoSessionParametersKHR`
        pub fn updateVideoSessionParametersKHR(self: @This(), video_session_parameters: raw.VideoSessionParametersKHR, update_info: *const raw.VideoSessionParametersUpdateInfoKHR) UpdateVideoSessionParametersKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "updateVideoSessionParametersKHR", "vkUpdateVideoSessionParametersKHR");
            const pfn = tbl(self.dispatch).updateVideoSessionParametersKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, video_session_parameters, update_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_video_std_parameters_khr => return error.InvalidVideoStdParametersKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkDestroyVideoSessionParametersKHR`
        pub inline fn destroyVideoSessionParametersKHR(self: @This(), video_session_parameters: raw.VideoSessionParametersKHR, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyVideoSessionParametersKHR", "vkDestroyVideoSessionParametersKHR");
            const pfn = tbl(self.dispatch).destroyVideoSessionParametersKHR.?;
            pfn(self.handle, video_session_parameters, allocator);
        }

        /// `vkCreateCuModuleNVX`
        pub fn createCuModuleNVX(self: @This(), create_info: *const raw.CuModuleCreateInfoNVX, allocator: ?*const raw.AllocationCallbacks) CreateCuModuleNVXError!raw.CuModuleNVX {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createCuModuleNVX", "vkCreateCuModuleNVX");
            const pfn = tbl(self.dispatch).createCuModuleNVX orelse return error.CommandNotLoaded;
            var out: raw.CuModuleNVX = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateCuFunctionNVX`
        pub fn createCuFunctionNVX(self: @This(), create_info: *const raw.CuFunctionCreateInfoNVX, allocator: ?*const raw.AllocationCallbacks) CreateCuFunctionNVXError!raw.CuFunctionNVX {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createCuFunctionNVX", "vkCreateCuFunctionNVX");
            const pfn = tbl(self.dispatch).createCuFunctionNVX orelse return error.CommandNotLoaded;
            var out: raw.CuFunctionNVX = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyCuModuleNVX`
        pub inline fn destroyCuModuleNVX(self: @This(), module: raw.CuModuleNVX, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyCuModuleNVX", "vkDestroyCuModuleNVX");
            const pfn = tbl(self.dispatch).destroyCuModuleNVX.?;
            pfn(self.handle, module, allocator);
        }

        /// `vkDestroyCuFunctionNVX`
        pub inline fn destroyCuFunctionNVX(self: @This(), function: raw.CuFunctionNVX, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyCuFunctionNVX", "vkDestroyCuFunctionNVX");
            const pfn = tbl(self.dispatch).destroyCuFunctionNVX.?;
            pfn(self.handle, function, allocator);
        }

        /// `vkGetImageViewHandleNVX`
        pub inline fn getImageViewHandleNVX(self: @This(), info: *const raw.ImageViewHandleInfoNVX) u32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageViewHandleNVX", "vkGetImageViewHandleNVX");
            const pfn = tbl(self.dispatch).getImageViewHandleNVX.?;
            return pfn(self.handle, info);
        }

        /// `vkGetImageViewHandle64NVX`
        pub inline fn getImageViewHandle64NVX(self: @This(), info: *const raw.ImageViewHandleInfoNVX) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageViewHandle64NVX", "vkGetImageViewHandle64NVX");
            const pfn = tbl(self.dispatch).getImageViewHandle64NVX.?;
            return pfn(self.handle, info);
        }

        /// `vkGetImageViewAddressNVX`
        pub fn getImageViewAddressNVX(self: @This(), image_view: raw.ImageView) GetImageViewAddressNVXError!raw.ImageViewAddressPropertiesNVX {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageViewAddressNVX", "vkGetImageViewAddressNVX");
            const pfn = tbl(self.dispatch).getImageViewAddressNVX orelse return error.CommandNotLoaded;
            var out: raw.ImageViewAddressPropertiesNVX = undefined;
            out.s_type = .image_view_address_properties_nvx;
            out.p_next = null;
            const result = pfn(self.handle, image_view, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetImageViewAddressNVX`
        pub fn getImageViewAddressNVXInto(self: @This(), image_view: raw.ImageView, out: *raw.ImageViewAddressPropertiesNVX) GetImageViewAddressNVXError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageViewAddressNVX", "vkGetImageViewAddressNVX");
            const pfn = tbl(self.dispatch).getImageViewAddressNVX orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, image_view, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetDeviceCombinedImageSamplerIndexNVX`
        pub inline fn getDeviceCombinedImageSamplerIndexNVX(self: @This(), image_view_index: u64, sampler_index: u64) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceCombinedImageSamplerIndexNVX", "vkGetDeviceCombinedImageSamplerIndexNVX");
            const pfn = tbl(self.dispatch).getDeviceCombinedImageSamplerIndexNVX.?;
            return pfn(self.handle, image_view_index, sampler_index);
        }

        /// `vkGetShaderInfoAMD`
        pub fn getShaderInfoAMD(self: @This(), pipeline: raw.Pipeline, shader_stage: raw.ShaderStageFlagBits, info_type: raw.ShaderInfoTypeAMD, info: []u8) GetShaderInfoAMDError!GetShaderInfoAMDResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderInfoAMD", "vkGetShaderInfoAMD");
            const pfn = tbl(self.dispatch).getShaderInfoAMD orelse return error.CommandNotLoaded;
            var count: usize = @intCast(info.len);
            const result = pfn(self.handle, pipeline, shader_stage, info_type, &count, @ptrCast(info.ptr));
            const status: GetShaderInfoAMDStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_feature_not_present => return error.FeatureNotPresent,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = info[0..count], .status = status };
        }

        /// `vkGetShaderInfoAMD`
        pub fn getShaderInfoAMDAlloc(self: @This(), gpa: Allocator, pipeline: raw.Pipeline, shader_stage: raw.ShaderStageFlagBits, info_type: raw.ShaderInfoTypeAMD) (GetShaderInfoAMDError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderInfoAMD", "vkGetShaderInfoAMD");
            const pfn = tbl(self.dispatch).getShaderInfoAMD orelse return error.CommandNotLoaded;
            while (true) {
                var count: usize = 0;
                switch (pfn(self.handle, pipeline, shader_stage, info_type, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_feature_not_present => return error.FeatureNotPresent,
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(u8, count);
                errdefer gpa.free(buf);
                var n: usize = count;
                switch (pfn(self.handle, pipeline, shader_stage, info_type, &n, @ptrCast(buf.ptr))) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_feature_not_present => return error.FeatureNotPresent,
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetMemoryWin32HandleNV`
        pub fn getMemoryWin32HandleNV(self: @This(), memory: raw.DeviceMemory, handle_type: raw.ExternalMemoryHandleTypeFlagsNV, handle: *platform.HANDLE) GetMemoryWin32HandleNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryWin32HandleNV", "vkGetMemoryWin32HandleNV");
            const pfn = tbl(self.dispatch).getMemoryWin32HandleNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, memory, handle_type, handle);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDeviceGroupPeerMemoryFeaturesKHR`
        pub fn getDeviceGroupPeerMemoryFeaturesKHR(self: @This(), heap_index: u32, local_device_index: u32, remote_device_index: u32) raw.PeerMemoryFeatureFlags {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceGroupPeerMemoryFeaturesKHR", "vkGetDeviceGroupPeerMemoryFeaturesKHR");
            const pfn = tbl(self.dispatch).getDeviceGroupPeerMemoryFeaturesKHR.?;
            var out: raw.PeerMemoryFeatureFlags = undefined;
            pfn(self.handle, heap_index, local_device_index, remote_device_index, &out);
            return out;
        }

        /// `vkTrimCommandPoolKHR`
        pub inline fn trimCommandPoolKHR(self: @This(), command_pool: raw.CommandPool, flags: raw.CommandPoolTrimFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "trimCommandPoolKHR", "vkTrimCommandPoolKHR");
            const pfn = tbl(self.dispatch).trimCommandPoolKHR.?;
            pfn(self.handle, command_pool, flags);
        }

        /// `vkGetMemoryWin32HandleKHR`
        pub fn getMemoryWin32HandleKHR(self: @This(), get_win32_handle_info: *const raw.MemoryGetWin32HandleInfoKHR, handle: *platform.HANDLE) GetMemoryWin32HandleKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryWin32HandleKHR", "vkGetMemoryWin32HandleKHR");
            const pfn = tbl(self.dispatch).getMemoryWin32HandleKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, get_win32_handle_info, handle);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetMemoryWin32HandlePropertiesKHR`
        pub fn getMemoryWin32HandlePropertiesKHR(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, handle: platform.HANDLE) GetMemoryWin32HandlePropertiesKHRError!raw.MemoryWin32HandlePropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryWin32HandlePropertiesKHR", "vkGetMemoryWin32HandlePropertiesKHR");
            const pfn = tbl(self.dispatch).getMemoryWin32HandlePropertiesKHR orelse return error.CommandNotLoaded;
            var out: raw.MemoryWin32HandlePropertiesKHR = undefined;
            out.s_type = .memory_win32_handle_properties_khr;
            out.p_next = null;
            const result = pfn(self.handle, handle_type, handle, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryWin32HandlePropertiesKHR`
        pub fn getMemoryWin32HandlePropertiesKHRInto(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, handle: platform.HANDLE, out: *raw.MemoryWin32HandlePropertiesKHR) GetMemoryWin32HandlePropertiesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryWin32HandlePropertiesKHR", "vkGetMemoryWin32HandlePropertiesKHR");
            const pfn = tbl(self.dispatch).getMemoryWin32HandlePropertiesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, handle_type, handle, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetMemoryFdKHR`
        pub fn getMemoryFdKHR(self: @This(), get_fd_info: *const raw.MemoryGetFdInfoKHR) GetMemoryFdKHRError!c_int {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryFdKHR", "vkGetMemoryFdKHR");
            const pfn = tbl(self.dispatch).getMemoryFdKHR orelse return error.CommandNotLoaded;
            var out: c_int = undefined;
            const result = pfn(self.handle, get_fd_info, &out);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryFdPropertiesKHR`
        pub fn getMemoryFdPropertiesKHR(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, fd: c_int) GetMemoryFdPropertiesKHRError!raw.MemoryFdPropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryFdPropertiesKHR", "vkGetMemoryFdPropertiesKHR");
            const pfn = tbl(self.dispatch).getMemoryFdPropertiesKHR orelse return error.CommandNotLoaded;
            var out: raw.MemoryFdPropertiesKHR = undefined;
            out.s_type = .memory_fd_properties_khr;
            out.p_next = null;
            const result = pfn(self.handle, handle_type, fd, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryFdPropertiesKHR`
        pub fn getMemoryFdPropertiesKHRInto(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, fd: c_int, out: *raw.MemoryFdPropertiesKHR) GetMemoryFdPropertiesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryFdPropertiesKHR", "vkGetMemoryFdPropertiesKHR");
            const pfn = tbl(self.dispatch).getMemoryFdPropertiesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, handle_type, fd, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkImportSemaphoreWin32HandleKHR`
        pub fn importSemaphoreWin32HandleKHR(self: @This(), import_semaphore_win32_handle_info: *const raw.ImportSemaphoreWin32HandleInfoKHR) ImportSemaphoreWin32HandleKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "importSemaphoreWin32HandleKHR", "vkImportSemaphoreWin32HandleKHR");
            const pfn = tbl(self.dispatch).importSemaphoreWin32HandleKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, import_semaphore_win32_handle_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetSemaphoreWin32HandleKHR`
        pub fn getSemaphoreWin32HandleKHR(self: @This(), get_win32_handle_info: *const raw.SemaphoreGetWin32HandleInfoKHR, handle: *platform.HANDLE) GetSemaphoreWin32HandleKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSemaphoreWin32HandleKHR", "vkGetSemaphoreWin32HandleKHR");
            const pfn = tbl(self.dispatch).getSemaphoreWin32HandleKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, get_win32_handle_info, handle);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkImportSemaphoreFdKHR`
        pub fn importSemaphoreFdKHR(self: @This(), import_semaphore_fd_info: *const raw.ImportSemaphoreFdInfoKHR) ImportSemaphoreFdKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "importSemaphoreFdKHR", "vkImportSemaphoreFdKHR");
            const pfn = tbl(self.dispatch).importSemaphoreFdKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, import_semaphore_fd_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetSemaphoreFdKHR`
        pub fn getSemaphoreFdKHR(self: @This(), get_fd_info: *const raw.SemaphoreGetFdInfoKHR) GetSemaphoreFdKHRError!c_int {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSemaphoreFdKHR", "vkGetSemaphoreFdKHR");
            const pfn = tbl(self.dispatch).getSemaphoreFdKHR orelse return error.CommandNotLoaded;
            var out: c_int = undefined;
            const result = pfn(self.handle, get_fd_info, &out);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateDescriptorUpdateTemplateKHR`
        pub fn createDescriptorUpdateTemplateKHR(self: @This(), create_info: *const raw.DescriptorUpdateTemplateCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateDescriptorUpdateTemplateKHRError!raw.DescriptorUpdateTemplate {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDescriptorUpdateTemplateKHR", "vkCreateDescriptorUpdateTemplateKHR");
            const pfn = tbl(self.dispatch).createDescriptorUpdateTemplateKHR orelse return error.CommandNotLoaded;
            var out: raw.DescriptorUpdateTemplate = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyDescriptorUpdateTemplateKHR`
        pub inline fn destroyDescriptorUpdateTemplateKHR(self: @This(), descriptor_update_template: raw.DescriptorUpdateTemplate, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDescriptorUpdateTemplateKHR", "vkDestroyDescriptorUpdateTemplateKHR");
            const pfn = tbl(self.dispatch).destroyDescriptorUpdateTemplateKHR.?;
            pfn(self.handle, descriptor_update_template, allocator);
        }

        /// `vkUpdateDescriptorSetWithTemplateKHR`
        pub inline fn updateDescriptorSetWithTemplateKHR(self: @This(), descriptor_set: raw.DescriptorSet, descriptor_update_template: raw.DescriptorUpdateTemplate, data: ?*const anyopaque) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "updateDescriptorSetWithTemplateKHR", "vkUpdateDescriptorSetWithTemplateKHR");
            const pfn = tbl(self.dispatch).updateDescriptorSetWithTemplateKHR.?;
            pfn(self.handle, descriptor_set, descriptor_update_template, data);
        }

        /// `vkDisplayPowerControlEXT`
        pub fn displayPowerControlEXT(self: @This(), display: raw.DisplayKHR, display_power_info: *const raw.DisplayPowerInfoEXT) DisplayPowerControlEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "displayPowerControlEXT", "vkDisplayPowerControlEXT");
            const pfn = tbl(self.dispatch).displayPowerControlEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, display, display_power_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkRegisterDeviceEventEXT`
        pub fn registerDeviceEventEXT(self: @This(), device_event_info: *const raw.DeviceEventInfoEXT, allocator: ?*const raw.AllocationCallbacks) RegisterDeviceEventEXTError!raw.Fence {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "registerDeviceEventEXT", "vkRegisterDeviceEventEXT");
            const pfn = tbl(self.dispatch).registerDeviceEventEXT orelse return error.CommandNotLoaded;
            var out: raw.Fence = undefined;
            const result = pfn(self.handle, device_event_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkRegisterDisplayEventEXT`
        pub fn registerDisplayEventEXT(self: @This(), display: raw.DisplayKHR, display_event_info: *const raw.DisplayEventInfoEXT, allocator: ?*const raw.AllocationCallbacks) RegisterDisplayEventEXTError!raw.Fence {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "registerDisplayEventEXT", "vkRegisterDisplayEventEXT");
            const pfn = tbl(self.dispatch).registerDisplayEventEXT orelse return error.CommandNotLoaded;
            var out: raw.Fence = undefined;
            const result = pfn(self.handle, display, display_event_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetSwapchainCounterEXT`
        pub fn getSwapchainCounterEXT(self: @This(), swapchain: raw.SwapchainKHR, counter: raw.SurfaceCounterFlagBitsEXT) GetSwapchainCounterEXTError!u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSwapchainCounterEXT", "vkGetSwapchainCounterEXT");
            const pfn = tbl(self.dispatch).getSwapchainCounterEXT orelse return error.CommandNotLoaded;
            var out: u64 = undefined;
            const result = pfn(self.handle, swapchain, counter, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetRefreshCycleDurationGOOGLE`
        pub fn getRefreshCycleDurationGOOGLE(self: @This(), swapchain: raw.SwapchainKHR) GetRefreshCycleDurationGOOGLEError!raw.RefreshCycleDurationGOOGLE {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRefreshCycleDurationGOOGLE", "vkGetRefreshCycleDurationGOOGLE");
            const pfn = tbl(self.dispatch).getRefreshCycleDurationGOOGLE orelse return error.CommandNotLoaded;
            var out: raw.RefreshCycleDurationGOOGLE = undefined;
            const result = pfn(self.handle, swapchain, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_device_lost => return error.DeviceLost,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPastPresentationTimingGOOGLE`
        pub fn getPastPresentationTimingGOOGLE(self: @This(), swapchain: raw.SwapchainKHR, presentation_timings: []raw.PastPresentationTimingGOOGLE) GetPastPresentationTimingGOOGLEError!GetPastPresentationTimingGOOGLEResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPastPresentationTimingGOOGLE", "vkGetPastPresentationTimingGOOGLE");
            const pfn = tbl(self.dispatch).getPastPresentationTimingGOOGLE orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(presentation_timings.len);
            const result = pfn(self.handle, swapchain, &count, presentation_timings.ptr);
            const status: GetPastPresentationTimingGOOGLEStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = presentation_timings[0..count], .status = status };
        }

        /// `vkGetPastPresentationTimingGOOGLE`
        pub fn getPastPresentationTimingGOOGLEAlloc(self: @This(), gpa: Allocator, swapchain: raw.SwapchainKHR) (GetPastPresentationTimingGOOGLEError || Allocator.Error)![]raw.PastPresentationTimingGOOGLE {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPastPresentationTimingGOOGLE", "vkGetPastPresentationTimingGOOGLE");
            const pfn = tbl(self.dispatch).getPastPresentationTimingGOOGLE orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, swapchain, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_device_lost => return error.DeviceLost,
                    .error_out_of_date_khr => return error.OutOfDateKHR,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PastPresentationTimingGOOGLE, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, swapchain, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_device_lost => return error.DeviceLost,
                    .error_out_of_date_khr => return error.OutOfDateKHR,
                    .error_surface_lost_khr => return error.SurfaceLostKHR,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkSetHdrMetadataEXT`
        pub fn setHdrMetadataEXT(self: @This(), swapchains: []const raw.SwapchainKHR, metadata: []const raw.HdrMetadataEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setHdrMetadataEXT", "vkSetHdrMetadataEXT");
            const pfn = tbl(self.dispatch).setHdrMetadataEXT.?;
            std.debug.assert(metadata.len == swapchains.len);
            pfn(self.handle, @intCast(swapchains.len), swapchains.ptr, metadata.ptr);
        }

        /// `vkCreateRenderPass2KHR`
        pub fn createRenderPass2KHR(self: @This(), create_info: *const raw.RenderPassCreateInfo2, allocator: ?*const raw.AllocationCallbacks) CreateRenderPass2KHRError!raw.RenderPass {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createRenderPass2KHR", "vkCreateRenderPass2KHR");
            const pfn = tbl(self.dispatch).createRenderPass2KHR orelse return error.CommandNotLoaded;
            var out: raw.RenderPass = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetSwapchainStatusKHR`
        pub fn getSwapchainStatusKHR(self: @This(), swapchain: raw.SwapchainKHR) GetSwapchainStatusKHRError!GetSwapchainStatusKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSwapchainStatusKHR", "vkGetSwapchainStatusKHR");
            const pfn = tbl(self.dispatch).getSwapchainStatusKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain);
            const status: GetSwapchainStatusKHRStatus = switch (result) {
                .success => .success,
                .suboptimal_khr => .suboptimal_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_full_screen_exclusive_mode_lost_ext => return error.FullScreenExclusiveModeLostEXT,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkImportFenceWin32HandleKHR`
        pub fn importFenceWin32HandleKHR(self: @This(), import_fence_win32_handle_info: *const raw.ImportFenceWin32HandleInfoKHR) ImportFenceWin32HandleKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "importFenceWin32HandleKHR", "vkImportFenceWin32HandleKHR");
            const pfn = tbl(self.dispatch).importFenceWin32HandleKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, import_fence_win32_handle_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetFenceWin32HandleKHR`
        pub fn getFenceWin32HandleKHR(self: @This(), get_win32_handle_info: *const raw.FenceGetWin32HandleInfoKHR, handle: *platform.HANDLE) GetFenceWin32HandleKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getFenceWin32HandleKHR", "vkGetFenceWin32HandleKHR");
            const pfn = tbl(self.dispatch).getFenceWin32HandleKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, get_win32_handle_info, handle);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkImportFenceFdKHR`
        pub fn importFenceFdKHR(self: @This(), import_fence_fd_info: *const raw.ImportFenceFdInfoKHR) ImportFenceFdKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "importFenceFdKHR", "vkImportFenceFdKHR");
            const pfn = tbl(self.dispatch).importFenceFdKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, import_fence_fd_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetFenceFdKHR`
        pub fn getFenceFdKHR(self: @This(), get_fd_info: *const raw.FenceGetFdInfoKHR) GetFenceFdKHRError!c_int {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getFenceFdKHR", "vkGetFenceFdKHR");
            const pfn = tbl(self.dispatch).getFenceFdKHR orelse return error.CommandNotLoaded;
            var out: c_int = undefined;
            const result = pfn(self.handle, get_fd_info, &out);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkAcquireProfilingLockKHR`
        pub fn acquireProfilingLockKHR(self: @This(), info: *const raw.AcquireProfilingLockInfoKHR) AcquireProfilingLockKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquireProfilingLockKHR", "vkAcquireProfilingLockKHR");
            const pfn = tbl(self.dispatch).acquireProfilingLockKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .timeout => return error.Timeout,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkReleaseProfilingLockKHR`
        pub inline fn releaseProfilingLockKHR(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "releaseProfilingLockKHR", "vkReleaseProfilingLockKHR");
            const pfn = tbl(self.dispatch).releaseProfilingLockKHR.?;
            pfn(self.handle);
        }

        /// `vkSetDebugUtilsObjectNameEXT`
        pub fn setDebugUtilsObjectNameEXT(self: @This(), name_info: *const raw.DebugUtilsObjectNameInfoEXT) SetDebugUtilsObjectNameEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setDebugUtilsObjectNameEXT", "vkSetDebugUtilsObjectNameEXT");
            const pfn = tbl(self.dispatch).setDebugUtilsObjectNameEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, name_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkSetDebugUtilsObjectTagEXT`
        pub fn setDebugUtilsObjectTagEXT(self: @This(), tag_info: *const raw.DebugUtilsObjectTagInfoEXT) SetDebugUtilsObjectTagEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setDebugUtilsObjectTagEXT", "vkSetDebugUtilsObjectTagEXT");
            const pfn = tbl(self.dispatch).setDebugUtilsObjectTagEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, tag_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetAndroidHardwareBufferPropertiesANDROID`
        pub fn getAndroidHardwareBufferPropertiesANDROID(self: @This(), buffer: *const platform.AHardwareBuffer) GetAndroidHardwareBufferPropertiesANDROIDError!raw.AndroidHardwareBufferPropertiesANDROID {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAndroidHardwareBufferPropertiesANDROID", "vkGetAndroidHardwareBufferPropertiesANDROID");
            const pfn = tbl(self.dispatch).getAndroidHardwareBufferPropertiesANDROID orelse return error.CommandNotLoaded;
            var out: raw.AndroidHardwareBufferPropertiesANDROID = undefined;
            out.s_type = .android_hardware_buffer_properties_android;
            out.p_next = null;
            const result = pfn(self.handle, buffer, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetAndroidHardwareBufferPropertiesANDROID`
        pub fn getAndroidHardwareBufferPropertiesANDROIDInto(self: @This(), buffer: *const platform.AHardwareBuffer, out: *raw.AndroidHardwareBufferPropertiesANDROID) GetAndroidHardwareBufferPropertiesANDROIDError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAndroidHardwareBufferPropertiesANDROID", "vkGetAndroidHardwareBufferPropertiesANDROID");
            const pfn = tbl(self.dispatch).getAndroidHardwareBufferPropertiesANDROID orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, buffer, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetMemoryAndroidHardwareBufferANDROID`
        pub fn getMemoryAndroidHardwareBufferANDROID(self: @This(), info: *const raw.MemoryGetAndroidHardwareBufferInfoANDROID) GetMemoryAndroidHardwareBufferANDROIDError!*platform.AHardwareBuffer {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryAndroidHardwareBufferANDROID", "vkGetMemoryAndroidHardwareBufferANDROID");
            const pfn = tbl(self.dispatch).getMemoryAndroidHardwareBufferANDROID orelse return error.CommandNotLoaded;
            var out: *platform.AHardwareBuffer = undefined;
            const result = pfn(self.handle, info, @ptrCast(&out));
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateGpaSessionAMD`
        pub fn createGpaSessionAMD(self: @This(), create_info: *const raw.GpaSessionCreateInfoAMD, allocator: ?*const raw.AllocationCallbacks) CreateGpaSessionAMDError!raw.GpaSessionAMD {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createGpaSessionAMD", "vkCreateGpaSessionAMD");
            const pfn = tbl(self.dispatch).createGpaSessionAMD orelse return error.CommandNotLoaded;
            var out: raw.GpaSessionAMD = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyGpaSessionAMD`
        pub inline fn destroyGpaSessionAMD(self: @This(), gpa_session: raw.GpaSessionAMD, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyGpaSessionAMD", "vkDestroyGpaSessionAMD");
            const pfn = tbl(self.dispatch).destroyGpaSessionAMD.?;
            pfn(self.handle, gpa_session, allocator);
        }

        /// `vkSetGpaDeviceClockModeAMD`
        pub fn setGpaDeviceClockModeAMD(self: @This()) SetGpaDeviceClockModeAMDError!raw.GpaDeviceClockModeInfoAMD {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setGpaDeviceClockModeAMD", "vkSetGpaDeviceClockModeAMD");
            const pfn = tbl(self.dispatch).setGpaDeviceClockModeAMD orelse return error.CommandNotLoaded;
            var out: raw.GpaDeviceClockModeInfoAMD = undefined;
            out.s_type = .gpa_device_clock_mode_info_amd;
            out.p_next = null;
            const result = pfn(self.handle, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkSetGpaDeviceClockModeAMD`
        pub fn setGpaDeviceClockModeAMDInto(self: @This(), out: *raw.GpaDeviceClockModeInfoAMD) SetGpaDeviceClockModeAMDError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setGpaDeviceClockModeAMD", "vkSetGpaDeviceClockModeAMD");
            const pfn = tbl(self.dispatch).setGpaDeviceClockModeAMD orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetGpaDeviceClockInfoAMD`
        pub fn getGpaDeviceClockInfoAMD(self: @This()) GetGpaDeviceClockInfoAMDError!raw.GpaDeviceGetClockInfoAMD {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGpaDeviceClockInfoAMD", "vkGetGpaDeviceClockInfoAMD");
            const pfn = tbl(self.dispatch).getGpaDeviceClockInfoAMD orelse return error.CommandNotLoaded;
            var out: raw.GpaDeviceGetClockInfoAMD = undefined;
            out.s_type = .gpa_device_get_clock_info_amd;
            out.p_next = null;
            const result = pfn(self.handle, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetGpaDeviceClockInfoAMD`
        pub fn getGpaDeviceClockInfoAMDInto(self: @This(), out: *raw.GpaDeviceGetClockInfoAMD) GetGpaDeviceClockInfoAMDError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGpaDeviceClockInfoAMD", "vkGetGpaDeviceClockInfoAMD");
            const pfn = tbl(self.dispatch).getGpaDeviceClockInfoAMD orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetGpaSessionStatusAMD`
        pub fn getGpaSessionStatusAMD(self: @This(), gpa_session: raw.GpaSessionAMD) GetGpaSessionStatusAMDError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGpaSessionStatusAMD", "vkGetGpaSessionStatusAMD");
            const pfn = tbl(self.dispatch).getGpaSessionStatusAMD orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, gpa_session);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetGpaSessionResultsAMD`
        pub fn getGpaSessionResultsAMD(self: @This(), gpa_session: raw.GpaSessionAMD, sample_id: u32, data: []u8) GetGpaSessionResultsAMDError![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGpaSessionResultsAMD", "vkGetGpaSessionResultsAMD");
            const pfn = tbl(self.dispatch).getGpaSessionResultsAMD orelse return error.CommandNotLoaded;
            var count: usize = @intCast(data.len);
            const result = pfn(self.handle, gpa_session, sample_id, &count, @ptrCast(data.ptr));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return data[0..count];
        }

        /// `vkGetGpaSessionResultsAMD`
        pub fn getGpaSessionResultsAMDAlloc(self: @This(), gpa: Allocator, gpa_session: raw.GpaSessionAMD, sample_id: u32) (GetGpaSessionResultsAMDError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGpaSessionResultsAMD", "vkGetGpaSessionResultsAMD");
            const pfn = tbl(self.dispatch).getGpaSessionResultsAMD orelse return error.CommandNotLoaded;
            var count: usize = 0;
            switch (pfn(self.handle, gpa_session, sample_id, &count, null)) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            const buf = try gpa.alloc(u8, count);
            errdefer gpa.free(buf);
            var n: usize = count;
            switch (pfn(self.handle, gpa_session, sample_id, &n, @ptrCast(buf.ptr))) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkResetGpaSessionAMD`
        pub fn resetGpaSessionAMD(self: @This(), gpa_session: raw.GpaSessionAMD) ResetGpaSessionAMDError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetGpaSessionAMD", "vkResetGpaSessionAMD");
            const pfn = tbl(self.dispatch).resetGpaSessionAMD orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, gpa_session);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateExecutionGraphPipelinesAMDX`
        pub fn createExecutionGraphPipelinesAMDX(self: @This(), pipeline_cache: raw.PipelineCache, create_infos: []const raw.ExecutionGraphPipelineCreateInfoAMDX, pipelines: []raw.Pipeline, allocator: ?*const raw.AllocationCallbacks) CreateExecutionGraphPipelinesAMDXError!CreateExecutionGraphPipelinesAMDXStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createExecutionGraphPipelinesAMDX", "vkCreateExecutionGraphPipelinesAMDX");
            const pfn = tbl(self.dispatch).createExecutionGraphPipelinesAMDX orelse return error.CommandNotLoaded;
            std.debug.assert(pipelines.len == create_infos.len);
            const result = pfn(self.handle, pipeline_cache, @intCast(create_infos.len), create_infos.ptr, allocator, pipelines.ptr);
            const status: CreateExecutionGraphPipelinesAMDXStatus = switch (result) {
                .success => .success,
                .pipeline_compile_required => .pipeline_compile_required,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetExecutionGraphPipelineScratchSizeAMDX`
        pub fn getExecutionGraphPipelineScratchSizeAMDX(self: @This(), execution_graph: raw.Pipeline) GetExecutionGraphPipelineScratchSizeAMDXError!raw.ExecutionGraphPipelineScratchSizeAMDX {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getExecutionGraphPipelineScratchSizeAMDX", "vkGetExecutionGraphPipelineScratchSizeAMDX");
            const pfn = tbl(self.dispatch).getExecutionGraphPipelineScratchSizeAMDX orelse return error.CommandNotLoaded;
            var out: raw.ExecutionGraphPipelineScratchSizeAMDX = undefined;
            out.s_type = .execution_graph_pipeline_scratch_size_amdx;
            out.p_next = null;
            const result = pfn(self.handle, execution_graph, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetExecutionGraphPipelineScratchSizeAMDX`
        pub fn getExecutionGraphPipelineScratchSizeAMDXInto(self: @This(), execution_graph: raw.Pipeline, out: *raw.ExecutionGraphPipelineScratchSizeAMDX) GetExecutionGraphPipelineScratchSizeAMDXError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getExecutionGraphPipelineScratchSizeAMDX", "vkGetExecutionGraphPipelineScratchSizeAMDX");
            const pfn = tbl(self.dispatch).getExecutionGraphPipelineScratchSizeAMDX orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, execution_graph, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetExecutionGraphPipelineNodeIndexAMDX`
        pub fn getExecutionGraphPipelineNodeIndexAMDX(self: @This(), execution_graph: raw.Pipeline, node_info: *const raw.PipelineShaderStageNodeCreateInfoAMDX) GetExecutionGraphPipelineNodeIndexAMDXError!u32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getExecutionGraphPipelineNodeIndexAMDX", "vkGetExecutionGraphPipelineNodeIndexAMDX");
            const pfn = tbl(self.dispatch).getExecutionGraphPipelineNodeIndexAMDX orelse return error.CommandNotLoaded;
            var out: u32 = undefined;
            const result = pfn(self.handle, execution_graph, node_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkWriteSamplerDescriptorsEXT`
        pub fn writeSamplerDescriptorsEXT(self: @This(), samplers: []const raw.SamplerCreateInfo, descriptors: []const raw.HostAddressRangeEXT) WriteSamplerDescriptorsEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "writeSamplerDescriptorsEXT", "vkWriteSamplerDescriptorsEXT");
            const pfn = tbl(self.dispatch).writeSamplerDescriptorsEXT orelse return error.CommandNotLoaded;
            std.debug.assert(descriptors.len == samplers.len);
            const result = pfn(self.handle, @intCast(samplers.len), samplers.ptr, descriptors.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkWriteResourceDescriptorsEXT`
        pub fn writeResourceDescriptorsEXT(self: @This(), resources: []const raw.ResourceDescriptorInfoEXT, descriptors: []const raw.HostAddressRangeEXT) WriteResourceDescriptorsEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "writeResourceDescriptorsEXT", "vkWriteResourceDescriptorsEXT");
            const pfn = tbl(self.dispatch).writeResourceDescriptorsEXT orelse return error.CommandNotLoaded;
            std.debug.assert(descriptors.len == resources.len);
            const result = pfn(self.handle, @intCast(resources.len), resources.ptr, descriptors.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetImageOpaqueCaptureDataEXT`
        pub fn getImageOpaqueCaptureDataEXT(self: @This(), images: []const raw.Image, datas: []raw.HostAddressRangeEXT) GetImageOpaqueCaptureDataEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageOpaqueCaptureDataEXT", "vkGetImageOpaqueCaptureDataEXT");
            const pfn = tbl(self.dispatch).getImageOpaqueCaptureDataEXT orelse return error.CommandNotLoaded;
            std.debug.assert(datas.len == images.len);
            const result = pfn(self.handle, @intCast(images.len), images.ptr, datas.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkRegisterCustomBorderColorEXT`
        pub fn registerCustomBorderColorEXT(self: @This(), border_color: *const raw.SamplerCustomBorderColorCreateInfoEXT, request_index: bool) RegisterCustomBorderColorEXTError!u32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "registerCustomBorderColorEXT", "vkRegisterCustomBorderColorEXT");
            const pfn = tbl(self.dispatch).registerCustomBorderColorEXT orelse return error.CommandNotLoaded;
            var out: u32 = undefined;
            const result = pfn(self.handle, border_color, @intFromBool(request_index), &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_too_many_objects => return error.TooManyObjects,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkUnregisterCustomBorderColorEXT`
        pub inline fn unregisterCustomBorderColorEXT(self: @This(), index: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "unregisterCustomBorderColorEXT", "vkUnregisterCustomBorderColorEXT");
            const pfn = tbl(self.dispatch).unregisterCustomBorderColorEXT.?;
            pfn(self.handle, index);
        }

        /// `vkGetTensorOpaqueCaptureDataARM`
        pub fn getTensorOpaqueCaptureDataARM(self: @This(), tensors: []const raw.TensorARM, datas: []raw.HostAddressRangeEXT) GetTensorOpaqueCaptureDataARMError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getTensorOpaqueCaptureDataARM", "vkGetTensorOpaqueCaptureDataARM");
            const pfn = tbl(self.dispatch).getTensorOpaqueCaptureDataARM orelse return error.CommandNotLoaded;
            std.debug.assert(datas.len == tensors.len);
            const result = pfn(self.handle, @intCast(tensors.len), tensors.ptr, datas.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetImageMemoryRequirements2KHR`
        pub fn getImageMemoryRequirements2KHR(self: @This(), info: *const raw.ImageMemoryRequirementsInfo2) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageMemoryRequirements2KHR", "vkGetImageMemoryRequirements2KHR");
            const pfn = tbl(self.dispatch).getImageMemoryRequirements2KHR.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetImageMemoryRequirements2KHR`
        pub fn getImageMemoryRequirements2KHRInto(self: @This(), info: *const raw.ImageMemoryRequirementsInfo2, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageMemoryRequirements2KHR", "vkGetImageMemoryRequirements2KHR");
            const pfn = tbl(self.dispatch).getImageMemoryRequirements2KHR.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetBufferMemoryRequirements2KHR`
        pub fn getBufferMemoryRequirements2KHR(self: @This(), info: *const raw.BufferMemoryRequirementsInfo2) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferMemoryRequirements2KHR", "vkGetBufferMemoryRequirements2KHR");
            const pfn = tbl(self.dispatch).getBufferMemoryRequirements2KHR.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetBufferMemoryRequirements2KHR`
        pub fn getBufferMemoryRequirements2KHRInto(self: @This(), info: *const raw.BufferMemoryRequirementsInfo2, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferMemoryRequirements2KHR", "vkGetBufferMemoryRequirements2KHR");
            const pfn = tbl(self.dispatch).getBufferMemoryRequirements2KHR.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetImageSparseMemoryRequirements2KHR`
        pub fn getImageSparseMemoryRequirements2KHR(self: @This(), info: *const raw.ImageSparseMemoryRequirementsInfo2, sparse_memory_requirements: []raw.SparseImageMemoryRequirements2) []raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSparseMemoryRequirements2KHR", "vkGetImageSparseMemoryRequirements2KHR");
            const pfn = tbl(self.dispatch).getImageSparseMemoryRequirements2KHR.?;
            var count: u32 = @intCast(sparse_memory_requirements.len);
            pfn(self.handle, info, &count, sparse_memory_requirements.ptr);
            return sparse_memory_requirements[0..count];
        }

        /// `vkGetImageSparseMemoryRequirements2KHR`
        pub fn getImageSparseMemoryRequirements2KHRAlloc(self: @This(), gpa: Allocator, info: *const raw.ImageSparseMemoryRequirementsInfo2) Allocator.Error![]raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSparseMemoryRequirements2KHR", "vkGetImageSparseMemoryRequirements2KHR");
            const pfn = tbl(self.dispatch).getImageSparseMemoryRequirements2KHR.?;
            var count: u32 = 0;
            pfn(self.handle, info, &count, null);
            const buf = try gpa.alloc(raw.SparseImageMemoryRequirements2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, info, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkCreateAccelerationStructureKHR`
        pub fn createAccelerationStructureKHR(self: @This(), create_info: *const raw.AccelerationStructureCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreateAccelerationStructureKHRError!raw.AccelerationStructureKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createAccelerationStructureKHR", "vkCreateAccelerationStructureKHR");
            const pfn = tbl(self.dispatch).createAccelerationStructureKHR orelse return error.CommandNotLoaded;
            var out: raw.AccelerationStructureKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyAccelerationStructureKHR`
        pub inline fn destroyAccelerationStructureKHR(self: @This(), acceleration_structure: raw.AccelerationStructureKHR, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyAccelerationStructureKHR", "vkDestroyAccelerationStructureKHR");
            const pfn = tbl(self.dispatch).destroyAccelerationStructureKHR.?;
            pfn(self.handle, acceleration_structure, allocator);
        }

        /// `vkBuildAccelerationStructuresKHR`
        pub fn buildAccelerationStructuresKHR(self: @This(), deferred_operation: raw.DeferredOperationKHR, infos: []const raw.AccelerationStructureBuildGeometryInfoKHR, build_range_infos: []const *const raw.AccelerationStructureBuildRangeInfoKHR) BuildAccelerationStructuresKHRError!BuildAccelerationStructuresKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "buildAccelerationStructuresKHR", "vkBuildAccelerationStructuresKHR");
            const pfn = tbl(self.dispatch).buildAccelerationStructuresKHR orelse return error.CommandNotLoaded;
            std.debug.assert(build_range_infos.len == infos.len);
            const result = pfn(self.handle, deferred_operation, @intCast(infos.len), infos.ptr, build_range_infos.ptr);
            const status: BuildAccelerationStructuresKHRStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCopyAccelerationStructureKHR`
        pub fn copyAccelerationStructureKHR(self: @This(), deferred_operation: raw.DeferredOperationKHR, info: *const raw.CopyAccelerationStructureInfoKHR) CopyAccelerationStructureKHRError!CopyAccelerationStructureKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyAccelerationStructureKHR", "vkCopyAccelerationStructureKHR");
            const pfn = tbl(self.dispatch).copyAccelerationStructureKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, deferred_operation, info);
            const status: CopyAccelerationStructureKHRStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCopyAccelerationStructureToMemoryKHR`
        pub fn copyAccelerationStructureToMemoryKHR(self: @This(), deferred_operation: raw.DeferredOperationKHR, info: *const raw.CopyAccelerationStructureToMemoryInfoKHR) CopyAccelerationStructureToMemoryKHRError!CopyAccelerationStructureToMemoryKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyAccelerationStructureToMemoryKHR", "vkCopyAccelerationStructureToMemoryKHR");
            const pfn = tbl(self.dispatch).copyAccelerationStructureToMemoryKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, deferred_operation, info);
            const status: CopyAccelerationStructureToMemoryKHRStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCopyMemoryToAccelerationStructureKHR`
        pub fn copyMemoryToAccelerationStructureKHR(self: @This(), deferred_operation: raw.DeferredOperationKHR, info: *const raw.CopyMemoryToAccelerationStructureInfoKHR) CopyMemoryToAccelerationStructureKHRError!CopyMemoryToAccelerationStructureKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyMemoryToAccelerationStructureKHR", "vkCopyMemoryToAccelerationStructureKHR");
            const pfn = tbl(self.dispatch).copyMemoryToAccelerationStructureKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, deferred_operation, info);
            const status: CopyMemoryToAccelerationStructureKHRStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkWriteAccelerationStructuresPropertiesKHR`
        pub fn writeAccelerationStructuresPropertiesKHR(self: @This(), acceleration_structures: []const raw.AccelerationStructureKHR, query_type: raw.QueryType, data: []u8, stride: usize) WriteAccelerationStructuresPropertiesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "writeAccelerationStructuresPropertiesKHR", "vkWriteAccelerationStructuresPropertiesKHR");
            const pfn = tbl(self.dispatch).writeAccelerationStructuresPropertiesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(acceleration_structures.len), acceleration_structures.ptr, query_type, @intCast(data.len), @ptrCast(data.ptr), stride);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetAccelerationStructureDeviceAddressKHR`
        pub inline fn getAccelerationStructureDeviceAddressKHR(self: @This(), info: *const raw.AccelerationStructureDeviceAddressInfoKHR) raw.DeviceAddress {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAccelerationStructureDeviceAddressKHR", "vkGetAccelerationStructureDeviceAddressKHR");
            const pfn = tbl(self.dispatch).getAccelerationStructureDeviceAddressKHR.?;
            return pfn(self.handle, info);
        }

        /// `vkGetDeviceAccelerationStructureCompatibilityKHR`
        pub fn getDeviceAccelerationStructureCompatibilityKHR(self: @This(), version_info: *const raw.AccelerationStructureVersionInfoKHR) raw.AccelerationStructureCompatibilityKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceAccelerationStructureCompatibilityKHR", "vkGetDeviceAccelerationStructureCompatibilityKHR");
            const pfn = tbl(self.dispatch).getDeviceAccelerationStructureCompatibilityKHR.?;
            var out: raw.AccelerationStructureCompatibilityKHR = undefined;
            pfn(self.handle, version_info, &out);
            return out;
        }

        /// `vkGetAccelerationStructureBuildSizesKHR`
        pub fn getAccelerationStructureBuildSizesKHR(self: @This(), build_type: raw.AccelerationStructureBuildTypeKHR, build_info: *const raw.AccelerationStructureBuildGeometryInfoKHR, max_primitive_counts: ?[]const u32) raw.AccelerationStructureBuildSizesInfoKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAccelerationStructureBuildSizesKHR", "vkGetAccelerationStructureBuildSizesKHR");
            const pfn = tbl(self.dispatch).getAccelerationStructureBuildSizesKHR.?;
            const max_primitive_counts_ptr = if (max_primitive_counts) |v| v.ptr else null;
            var out: raw.AccelerationStructureBuildSizesInfoKHR = undefined;
            out.s_type = .acceleration_structure_build_sizes_info_khr;
            out.p_next = null;
            pfn(self.handle, build_type, build_info, max_primitive_counts_ptr, &out);
            return out;
        }

        /// `vkGetAccelerationStructureBuildSizesKHR`
        pub fn getAccelerationStructureBuildSizesKHRInto(self: @This(), build_type: raw.AccelerationStructureBuildTypeKHR, build_info: *const raw.AccelerationStructureBuildGeometryInfoKHR, max_primitive_counts: ?[]const u32, out: *raw.AccelerationStructureBuildSizesInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAccelerationStructureBuildSizesKHR", "vkGetAccelerationStructureBuildSizesKHR");
            const pfn = tbl(self.dispatch).getAccelerationStructureBuildSizesKHR.?;
            const max_primitive_counts_ptr = if (max_primitive_counts) |v| v.ptr else null;
            pfn(self.handle, build_type, build_info, max_primitive_counts_ptr, out);
        }
        /// `vkCreateRayTracingPipelinesKHR`
        pub fn createRayTracingPipelinesKHR(self: @This(), deferred_operation: raw.DeferredOperationKHR, pipeline_cache: raw.PipelineCache, create_infos: []const raw.RayTracingPipelineCreateInfoKHR, pipelines: []raw.Pipeline, allocator: ?*const raw.AllocationCallbacks) CreateRayTracingPipelinesKHRError!CreateRayTracingPipelinesKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createRayTracingPipelinesKHR", "vkCreateRayTracingPipelinesKHR");
            const pfn = tbl(self.dispatch).createRayTracingPipelinesKHR orelse return error.CommandNotLoaded;
            std.debug.assert(pipelines.len == create_infos.len);
            const result = pfn(self.handle, deferred_operation, pipeline_cache, @intCast(create_infos.len), create_infos.ptr, allocator, pipelines.ptr);
            const status: CreateRayTracingPipelinesKHRStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .pipeline_compile_required => .pipeline_compile_required,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetRayTracingShaderGroupHandlesKHR`
        pub fn getRayTracingShaderGroupHandlesKHR(self: @This(), pipeline: raw.Pipeline, first_group: u32, group_count: u32, data: []u8) GetRayTracingShaderGroupHandlesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRayTracingShaderGroupHandlesKHR", "vkGetRayTracingShaderGroupHandlesKHR");
            const pfn = tbl(self.dispatch).getRayTracingShaderGroupHandlesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, pipeline, first_group, group_count, @intCast(data.len), @ptrCast(data.ptr));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetRayTracingCaptureReplayShaderGroupHandlesKHR`
        pub fn getRayTracingCaptureReplayShaderGroupHandlesKHR(self: @This(), pipeline: raw.Pipeline, first_group: u32, group_count: u32, data: []u8) GetRayTracingCaptureReplayShaderGroupHandlesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRayTracingCaptureReplayShaderGroupHandlesKHR", "vkGetRayTracingCaptureReplayShaderGroupHandlesKHR");
            const pfn = tbl(self.dispatch).getRayTracingCaptureReplayShaderGroupHandlesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, pipeline, first_group, group_count, @intCast(data.len), @ptrCast(data.ptr));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetRayTracingShaderGroupStackSizeKHR`
        pub inline fn getRayTracingShaderGroupStackSizeKHR(self: @This(), pipeline: raw.Pipeline, group: u32, group_shader: raw.ShaderGroupShaderKHR) raw.DeviceSize {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRayTracingShaderGroupStackSizeKHR", "vkGetRayTracingShaderGroupStackSizeKHR");
            const pfn = tbl(self.dispatch).getRayTracingShaderGroupStackSizeKHR.?;
            return pfn(self.handle, pipeline, group, group_shader);
        }

        /// `vkCreateSamplerYcbcrConversionKHR`
        pub fn createSamplerYcbcrConversionKHR(self: @This(), create_info: *const raw.SamplerYcbcrConversionCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreateSamplerYcbcrConversionKHRError!raw.SamplerYcbcrConversion {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createSamplerYcbcrConversionKHR", "vkCreateSamplerYcbcrConversionKHR");
            const pfn = tbl(self.dispatch).createSamplerYcbcrConversionKHR orelse return error.CommandNotLoaded;
            var out: raw.SamplerYcbcrConversion = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroySamplerYcbcrConversionKHR`
        pub inline fn destroySamplerYcbcrConversionKHR(self: @This(), ycbcr_conversion: raw.SamplerYcbcrConversion, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroySamplerYcbcrConversionKHR", "vkDestroySamplerYcbcrConversionKHR");
            const pfn = tbl(self.dispatch).destroySamplerYcbcrConversionKHR.?;
            pfn(self.handle, ycbcr_conversion, allocator);
        }

        /// `vkBindBufferMemory2KHR`
        pub fn bindBufferMemory2KHR(self: @This(), bind_infos: []const raw.BindBufferMemoryInfo) BindBufferMemory2KHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindBufferMemory2KHR", "vkBindBufferMemory2KHR");
            const pfn = tbl(self.dispatch).bindBufferMemory2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_infos.len), bind_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkBindImageMemory2KHR`
        pub fn bindImageMemory2KHR(self: @This(), bind_infos: []const raw.BindImageMemoryInfo) BindImageMemory2KHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindImageMemory2KHR", "vkBindImageMemory2KHR");
            const pfn = tbl(self.dispatch).bindImageMemory2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_infos.len), bind_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetImageDrmFormatModifierPropertiesEXT`
        pub fn getImageDrmFormatModifierPropertiesEXT(self: @This(), image: raw.Image) GetImageDrmFormatModifierPropertiesEXTError!raw.ImageDrmFormatModifierPropertiesEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageDrmFormatModifierPropertiesEXT", "vkGetImageDrmFormatModifierPropertiesEXT");
            const pfn = tbl(self.dispatch).getImageDrmFormatModifierPropertiesEXT orelse return error.CommandNotLoaded;
            var out: raw.ImageDrmFormatModifierPropertiesEXT = undefined;
            out.s_type = .image_drm_format_modifier_properties_ext;
            out.p_next = null;
            const result = pfn(self.handle, image, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetImageDrmFormatModifierPropertiesEXT`
        pub fn getImageDrmFormatModifierPropertiesEXTInto(self: @This(), image: raw.Image, out: *raw.ImageDrmFormatModifierPropertiesEXT) GetImageDrmFormatModifierPropertiesEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageDrmFormatModifierPropertiesEXT", "vkGetImageDrmFormatModifierPropertiesEXT");
            const pfn = tbl(self.dispatch).getImageDrmFormatModifierPropertiesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, image, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkCreateValidationCacheEXT`
        pub fn createValidationCacheEXT(self: @This(), create_info: *const raw.ValidationCacheCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateValidationCacheEXTError!raw.ValidationCacheEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createValidationCacheEXT", "vkCreateValidationCacheEXT");
            const pfn = tbl(self.dispatch).createValidationCacheEXT orelse return error.CommandNotLoaded;
            var out: raw.ValidationCacheEXT = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyValidationCacheEXT`
        pub inline fn destroyValidationCacheEXT(self: @This(), validation_cache: raw.ValidationCacheEXT, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyValidationCacheEXT", "vkDestroyValidationCacheEXT");
            const pfn = tbl(self.dispatch).destroyValidationCacheEXT.?;
            pfn(self.handle, validation_cache, allocator);
        }

        /// `vkMergeValidationCachesEXT`
        pub fn mergeValidationCachesEXT(self: @This(), dst_cache: raw.ValidationCacheEXT, src_caches: []const raw.ValidationCacheEXT) MergeValidationCachesEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "mergeValidationCachesEXT", "vkMergeValidationCachesEXT");
            const pfn = tbl(self.dispatch).mergeValidationCachesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, dst_cache, @intCast(src_caches.len), src_caches.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetValidationCacheDataEXT`
        pub fn getValidationCacheDataEXT(self: @This(), validation_cache: raw.ValidationCacheEXT, data: []u8) GetValidationCacheDataEXTError!GetValidationCacheDataEXTResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getValidationCacheDataEXT", "vkGetValidationCacheDataEXT");
            const pfn = tbl(self.dispatch).getValidationCacheDataEXT orelse return error.CommandNotLoaded;
            var count: usize = @intCast(data.len);
            const result = pfn(self.handle, validation_cache, &count, @ptrCast(data.ptr));
            const status: GetValidationCacheDataEXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = data[0..count], .status = status };
        }

        /// `vkGetValidationCacheDataEXT`
        pub fn getValidationCacheDataEXTAlloc(self: @This(), gpa: Allocator, validation_cache: raw.ValidationCacheEXT) (GetValidationCacheDataEXTError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getValidationCacheDataEXT", "vkGetValidationCacheDataEXT");
            const pfn = tbl(self.dispatch).getValidationCacheDataEXT orelse return error.CommandNotLoaded;
            while (true) {
                var count: usize = 0;
                switch (pfn(self.handle, validation_cache, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(u8, count);
                errdefer gpa.free(buf);
                var n: usize = count;
                switch (pfn(self.handle, validation_cache, &n, @ptrCast(buf.ptr))) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkCreateAccelerationStructureNV`
        pub fn createAccelerationStructureNV(self: @This(), create_info: *const raw.AccelerationStructureCreateInfoNV, allocator: ?*const raw.AllocationCallbacks) CreateAccelerationStructureNVError!raw.AccelerationStructureNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createAccelerationStructureNV", "vkCreateAccelerationStructureNV");
            const pfn = tbl(self.dispatch).createAccelerationStructureNV orelse return error.CommandNotLoaded;
            var out: raw.AccelerationStructureNV = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyAccelerationStructureNV`
        pub inline fn destroyAccelerationStructureNV(self: @This(), acceleration_structure: raw.AccelerationStructureNV, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyAccelerationStructureNV", "vkDestroyAccelerationStructureNV");
            const pfn = tbl(self.dispatch).destroyAccelerationStructureNV.?;
            pfn(self.handle, acceleration_structure, allocator);
        }

        /// `vkGetAccelerationStructureMemoryRequirementsNV`
        pub fn getAccelerationStructureMemoryRequirementsNV(self: @This(), info: *const raw.AccelerationStructureMemoryRequirementsInfoNV) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAccelerationStructureMemoryRequirementsNV", "vkGetAccelerationStructureMemoryRequirementsNV");
            const pfn = tbl(self.dispatch).getAccelerationStructureMemoryRequirementsNV.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetAccelerationStructureMemoryRequirementsNV`
        pub fn getAccelerationStructureMemoryRequirementsNVInto(self: @This(), info: *const raw.AccelerationStructureMemoryRequirementsInfoNV, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAccelerationStructureMemoryRequirementsNV", "vkGetAccelerationStructureMemoryRequirementsNV");
            const pfn = tbl(self.dispatch).getAccelerationStructureMemoryRequirementsNV.?;
            pfn(self.handle, info, out);
        }
        /// `vkBindAccelerationStructureMemoryNV`
        pub fn bindAccelerationStructureMemoryNV(self: @This(), bind_infos: []const raw.BindAccelerationStructureMemoryInfoNV) BindAccelerationStructureMemoryNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindAccelerationStructureMemoryNV", "vkBindAccelerationStructureMemoryNV");
            const pfn = tbl(self.dispatch).bindAccelerationStructureMemoryNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_infos.len), bind_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateRayTracingPipelinesNV`
        pub fn createRayTracingPipelinesNV(self: @This(), pipeline_cache: raw.PipelineCache, create_infos: []const raw.RayTracingPipelineCreateInfoNV, pipelines: []raw.Pipeline, allocator: ?*const raw.AllocationCallbacks) CreateRayTracingPipelinesNVError!CreateRayTracingPipelinesNVStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createRayTracingPipelinesNV", "vkCreateRayTracingPipelinesNV");
            const pfn = tbl(self.dispatch).createRayTracingPipelinesNV orelse return error.CommandNotLoaded;
            std.debug.assert(pipelines.len == create_infos.len);
            const result = pfn(self.handle, pipeline_cache, @intCast(create_infos.len), create_infos.ptr, allocator, pipelines.ptr);
            const status: CreateRayTracingPipelinesNVStatus = switch (result) {
                .success => .success,
                .pipeline_compile_required => .pipeline_compile_required,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_shader_nv => return error.InvalidShaderNV,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetRayTracingShaderGroupHandlesNV`
        pub fn getRayTracingShaderGroupHandlesNV(self: @This(), pipeline: raw.Pipeline, first_group: u32, group_count: u32, data: []u8) GetRayTracingShaderGroupHandlesNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRayTracingShaderGroupHandlesNV", "vkGetRayTracingShaderGroupHandlesNV");
            const pfn = tbl(self.dispatch).getRayTracingShaderGroupHandlesNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, pipeline, first_group, group_count, @intCast(data.len), @ptrCast(data.ptr));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetAccelerationStructureHandleNV`
        pub fn getAccelerationStructureHandleNV(self: @This(), acceleration_structure: raw.AccelerationStructureNV, data: []u8) GetAccelerationStructureHandleNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAccelerationStructureHandleNV", "vkGetAccelerationStructureHandleNV");
            const pfn = tbl(self.dispatch).getAccelerationStructureHandleNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, acceleration_structure, @intCast(data.len), @ptrCast(data.ptr));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCompileDeferredNV`
        pub fn compileDeferredNV(self: @This(), pipeline: raw.Pipeline, shader: u32) CompileDeferredNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "compileDeferredNV", "vkCompileDeferredNV");
            const pfn = tbl(self.dispatch).compileDeferredNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, pipeline, shader);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDescriptorSetLayoutSupportKHR`
        pub fn getDescriptorSetLayoutSupportKHR(self: @This(), create_info: *const raw.DescriptorSetLayoutCreateInfo) raw.DescriptorSetLayoutSupport {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutSupportKHR", "vkGetDescriptorSetLayoutSupportKHR");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutSupportKHR.?;
            var out: raw.DescriptorSetLayoutSupport = undefined;
            out.s_type = .descriptor_set_layout_support;
            out.p_next = null;
            pfn(self.handle, create_info, &out);
            return out;
        }

        /// `vkGetDescriptorSetLayoutSupportKHR`
        pub fn getDescriptorSetLayoutSupportKHRInto(self: @This(), create_info: *const raw.DescriptorSetLayoutCreateInfo, out: *raw.DescriptorSetLayoutSupport) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutSupportKHR", "vkGetDescriptorSetLayoutSupportKHR");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutSupportKHR.?;
            pfn(self.handle, create_info, out);
        }
        /// `vkGetMemoryHostPointerPropertiesEXT`
        pub fn getMemoryHostPointerPropertiesEXT(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, host_pointer: *const anyopaque) GetMemoryHostPointerPropertiesEXTError!raw.MemoryHostPointerPropertiesEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryHostPointerPropertiesEXT", "vkGetMemoryHostPointerPropertiesEXT");
            const pfn = tbl(self.dispatch).getMemoryHostPointerPropertiesEXT orelse return error.CommandNotLoaded;
            var out: raw.MemoryHostPointerPropertiesEXT = undefined;
            out.s_type = .memory_host_pointer_properties_ext;
            out.p_next = null;
            const result = pfn(self.handle, handle_type, host_pointer, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryHostPointerPropertiesEXT`
        pub fn getMemoryHostPointerPropertiesEXTInto(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, host_pointer: *const anyopaque, out: *raw.MemoryHostPointerPropertiesEXT) GetMemoryHostPointerPropertiesEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryHostPointerPropertiesEXT", "vkGetMemoryHostPointerPropertiesEXT");
            const pfn = tbl(self.dispatch).getMemoryHostPointerPropertiesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, handle_type, host_pointer, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetCalibratedTimestampsEXT`
        pub fn getCalibratedTimestampsEXT(self: @This(), timestamp_infos: []const raw.CalibratedTimestampInfoKHR, timestamps: []u64) GetCalibratedTimestampsEXTError!u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getCalibratedTimestampsEXT", "vkGetCalibratedTimestampsEXT");
            const pfn = tbl(self.dispatch).getCalibratedTimestampsEXT orelse return error.CommandNotLoaded;
            std.debug.assert(timestamps.len == timestamp_infos.len);
            var out: u64 = undefined;
            const result = pfn(self.handle, @intCast(timestamp_infos.len), timestamp_infos.ptr, timestamps.ptr, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetSemaphoreCounterValueKHR`
        pub fn getSemaphoreCounterValueKHR(self: @This(), semaphore: raw.Semaphore) GetSemaphoreCounterValueKHRError!u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSemaphoreCounterValueKHR", "vkGetSemaphoreCounterValueKHR");
            const pfn = tbl(self.dispatch).getSemaphoreCounterValueKHR orelse return error.CommandNotLoaded;
            var out: u64 = undefined;
            const result = pfn(self.handle, semaphore, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkWaitSemaphoresKHR`
        pub fn waitSemaphoresKHR(self: @This(), wait_info: *const raw.SemaphoreWaitInfo, timeout: u64) WaitSemaphoresKHRError!WaitSemaphoresKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "waitSemaphoresKHR", "vkWaitSemaphoresKHR");
            const pfn = tbl(self.dispatch).waitSemaphoresKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, wait_info, timeout);
            const status: WaitSemaphoresKHRStatus = switch (result) {
                .success => .success,
                .timeout => .timeout,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkSignalSemaphoreKHR`
        pub fn signalSemaphoreKHR(self: @This(), signal_info: *const raw.SemaphoreSignalInfo) SignalSemaphoreKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "signalSemaphoreKHR", "vkSignalSemaphoreKHR");
            const pfn = tbl(self.dispatch).signalSemaphoreKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, signal_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkSetSwapchainPresentTimingQueueSizeEXT`
        pub fn setSwapchainPresentTimingQueueSizeEXT(self: @This(), swapchain: raw.SwapchainKHR, size: u32) SetSwapchainPresentTimingQueueSizeEXTError!SetSwapchainPresentTimingQueueSizeEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setSwapchainPresentTimingQueueSizeEXT", "vkSetSwapchainPresentTimingQueueSizeEXT");
            const pfn = tbl(self.dispatch).setSwapchainPresentTimingQueueSizeEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain, size);
            const status: SetSwapchainPresentTimingQueueSizeEXTStatus = switch (result) {
                .success => .success,
                .not_ready => .not_ready,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetSwapchainTimingPropertiesEXT`
        pub fn getSwapchainTimingPropertiesEXT(self: @This(), swapchain: raw.SwapchainKHR, swapchain_timing_properties: *raw.SwapchainTimingPropertiesEXT, swapchain_timing_properties_counter: ?*u64) GetSwapchainTimingPropertiesEXTError!GetSwapchainTimingPropertiesEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSwapchainTimingPropertiesEXT", "vkGetSwapchainTimingPropertiesEXT");
            const pfn = tbl(self.dispatch).getSwapchainTimingPropertiesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain, swapchain_timing_properties, swapchain_timing_properties_counter);
            const status: GetSwapchainTimingPropertiesEXTStatus = switch (result) {
                .success => .success,
                .not_ready => .not_ready,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetSwapchainTimeDomainPropertiesEXT`
        pub fn getSwapchainTimeDomainPropertiesEXT(self: @This(), swapchain: raw.SwapchainKHR, swapchain_time_domain_properties: *raw.SwapchainTimeDomainPropertiesEXT, time_domains_counter: ?*u64) GetSwapchainTimeDomainPropertiesEXTError!GetSwapchainTimeDomainPropertiesEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSwapchainTimeDomainPropertiesEXT", "vkGetSwapchainTimeDomainPropertiesEXT");
            const pfn = tbl(self.dispatch).getSwapchainTimeDomainPropertiesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain, swapchain_time_domain_properties, time_domains_counter);
            const status: GetSwapchainTimeDomainPropertiesEXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetPastPresentationTimingEXT`
        pub fn getPastPresentationTimingEXT(self: @This(), past_presentation_timing_info: *const raw.PastPresentationTimingInfoEXT) GetPastPresentationTimingEXTError!GetPastPresentationTimingEXTResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPastPresentationTimingEXT", "vkGetPastPresentationTimingEXT");
            const pfn = tbl(self.dispatch).getPastPresentationTimingEXT orelse return error.CommandNotLoaded;
            var out: raw.PastPresentationTimingPropertiesEXT = undefined;
            out.s_type = .past_presentation_timing_properties_ext;
            out.p_next = null;
            const result = pfn(self.handle, past_presentation_timing_info, &out);
            const status: GetPastPresentationTimingEXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = out, .status = status };
        }

        /// `vkGetPastPresentationTimingEXT`
        pub fn getPastPresentationTimingEXTInto(self: @This(), past_presentation_timing_info: *const raw.PastPresentationTimingInfoEXT, out: *raw.PastPresentationTimingPropertiesEXT) GetPastPresentationTimingEXTError!GetPastPresentationTimingEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPastPresentationTimingEXT", "vkGetPastPresentationTimingEXT");
            const pfn = tbl(self.dispatch).getPastPresentationTimingEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, past_presentation_timing_info, out);
            switch (result) {
                .success => return .success,
                .incomplete => return .incomplete,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkInitializePerformanceApiINTEL`
        pub fn initializePerformanceApiINTEL(self: @This(), initialize_info: *const raw.InitializePerformanceApiInfoINTEL) InitializePerformanceApiINTELError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "initializePerformanceApiINTEL", "vkInitializePerformanceApiINTEL");
            const pfn = tbl(self.dispatch).initializePerformanceApiINTEL orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, initialize_info);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkUninitializePerformanceApiINTEL`
        pub inline fn uninitializePerformanceApiINTEL(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "uninitializePerformanceApiINTEL", "vkUninitializePerformanceApiINTEL");
            const pfn = tbl(self.dispatch).uninitializePerformanceApiINTEL.?;
            pfn(self.handle);
        }

        /// `vkAcquirePerformanceConfigurationINTEL`
        pub fn acquirePerformanceConfigurationINTEL(self: @This(), acquire_info: *const raw.PerformanceConfigurationAcquireInfoINTEL) AcquirePerformanceConfigurationINTELError!raw.PerformanceConfigurationINTEL {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquirePerformanceConfigurationINTEL", "vkAcquirePerformanceConfigurationINTEL");
            const pfn = tbl(self.dispatch).acquirePerformanceConfigurationINTEL orelse return error.CommandNotLoaded;
            var out: raw.PerformanceConfigurationINTEL = undefined;
            const result = pfn(self.handle, acquire_info, &out);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkReleasePerformanceConfigurationINTEL`
        pub fn releasePerformanceConfigurationINTEL(self: @This(), configuration: raw.PerformanceConfigurationINTEL) ReleasePerformanceConfigurationINTELError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "releasePerformanceConfigurationINTEL", "vkReleasePerformanceConfigurationINTEL");
            const pfn = tbl(self.dispatch).releasePerformanceConfigurationINTEL orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, configuration);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetPerformanceParameterINTEL`
        pub fn getPerformanceParameterINTEL(self: @This(), parameter: raw.PerformanceParameterTypeINTEL) GetPerformanceParameterINTELError!raw.PerformanceValueINTEL {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPerformanceParameterINTEL", "vkGetPerformanceParameterINTEL");
            const pfn = tbl(self.dispatch).getPerformanceParameterINTEL orelse return error.CommandNotLoaded;
            var out: raw.PerformanceValueINTEL = undefined;
            const result = pfn(self.handle, parameter, &out);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkSetLocalDimmingAMD`
        pub inline fn setLocalDimmingAMD(self: @This(), swap_chain: raw.SwapchainKHR, local_dimming_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setLocalDimmingAMD", "vkSetLocalDimmingAMD");
            const pfn = tbl(self.dispatch).setLocalDimmingAMD.?;
            pfn(self.handle, swap_chain, @intFromBool(local_dimming_enable));
        }

        /// `vkGetBufferDeviceAddressEXT`
        pub inline fn getBufferDeviceAddressEXT(self: @This(), info: *const raw.BufferDeviceAddressInfo) raw.DeviceAddress {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferDeviceAddressEXT", "vkGetBufferDeviceAddressEXT");
            const pfn = tbl(self.dispatch).getBufferDeviceAddressEXT.?;
            return pfn(self.handle, info);
        }

        /// `vkWaitForPresentKHR`
        pub fn waitForPresentKHR(self: @This(), swapchain: raw.SwapchainKHR, present_id: u64, timeout: u64) WaitForPresentKHRError!WaitForPresentKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "waitForPresentKHR", "vkWaitForPresentKHR");
            const pfn = tbl(self.dispatch).waitForPresentKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain, present_id, timeout);
            const status: WaitForPresentKHRStatus = switch (result) {
                .success => .success,
                .timeout => .timeout,
                .suboptimal_khr => .suboptimal_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_full_screen_exclusive_mode_lost_ext => return error.FullScreenExclusiveModeLostEXT,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkAcquireFullScreenExclusiveModeEXT`
        pub fn acquireFullScreenExclusiveModeEXT(self: @This(), swapchain: raw.SwapchainKHR) AcquireFullScreenExclusiveModeEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "acquireFullScreenExclusiveModeEXT", "vkAcquireFullScreenExclusiveModeEXT");
            const pfn = tbl(self.dispatch).acquireFullScreenExclusiveModeEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkReleaseFullScreenExclusiveModeEXT`
        pub fn releaseFullScreenExclusiveModeEXT(self: @This(), swapchain: raw.SwapchainKHR) ReleaseFullScreenExclusiveModeEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "releaseFullScreenExclusiveModeEXT", "vkReleaseFullScreenExclusiveModeEXT");
            const pfn = tbl(self.dispatch).releaseFullScreenExclusiveModeEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDeviceGroupSurfacePresentModes2EXT`
        pub fn getDeviceGroupSurfacePresentModes2EXT(self: @This(), surface_info: *const raw.PhysicalDeviceSurfaceInfo2KHR) GetDeviceGroupSurfacePresentModes2EXTError!raw.DeviceGroupPresentModeFlagsKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceGroupSurfacePresentModes2EXT", "vkGetDeviceGroupSurfacePresentModes2EXT");
            const pfn = tbl(self.dispatch).getDeviceGroupSurfacePresentModes2EXT orelse return error.CommandNotLoaded;
            var out: raw.DeviceGroupPresentModeFlagsKHR = undefined;
            const result = pfn(self.handle, surface_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetBufferDeviceAddressKHR`
        pub inline fn getBufferDeviceAddressKHR(self: @This(), info: *const raw.BufferDeviceAddressInfo) raw.DeviceAddress {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferDeviceAddressKHR", "vkGetBufferDeviceAddressKHR");
            const pfn = tbl(self.dispatch).getBufferDeviceAddressKHR.?;
            return pfn(self.handle, info);
        }

        /// `vkGetBufferOpaqueCaptureAddressKHR`
        pub inline fn getBufferOpaqueCaptureAddressKHR(self: @This(), info: *const raw.BufferDeviceAddressInfo) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferOpaqueCaptureAddressKHR", "vkGetBufferOpaqueCaptureAddressKHR");
            const pfn = tbl(self.dispatch).getBufferOpaqueCaptureAddressKHR.?;
            return pfn(self.handle, info);
        }

        /// `vkGetDeviceMemoryOpaqueCaptureAddressKHR`
        pub inline fn getDeviceMemoryOpaqueCaptureAddressKHR(self: @This(), info: *const raw.DeviceMemoryOpaqueCaptureAddressInfo) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceMemoryOpaqueCaptureAddressKHR", "vkGetDeviceMemoryOpaqueCaptureAddressKHR");
            const pfn = tbl(self.dispatch).getDeviceMemoryOpaqueCaptureAddressKHR.?;
            return pfn(self.handle, info);
        }

        /// `vkResetQueryPoolEXT`
        pub inline fn resetQueryPoolEXT(self: @This(), query_pool: raw.QueryPool, first_query: u32, query_count: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetQueryPoolEXT", "vkResetQueryPoolEXT");
            const pfn = tbl(self.dispatch).resetQueryPoolEXT.?;
            pfn(self.handle, query_pool, first_query, query_count);
        }

        /// `vkCreateDeferredOperationKHR`
        pub fn createDeferredOperationKHR(self: @This(), allocator: ?*const raw.AllocationCallbacks) CreateDeferredOperationKHRError!raw.DeferredOperationKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDeferredOperationKHR", "vkCreateDeferredOperationKHR");
            const pfn = tbl(self.dispatch).createDeferredOperationKHR orelse return error.CommandNotLoaded;
            var out: raw.DeferredOperationKHR = undefined;
            const result = pfn(self.handle, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyDeferredOperationKHR`
        pub inline fn destroyDeferredOperationKHR(self: @This(), operation: raw.DeferredOperationKHR, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDeferredOperationKHR", "vkDestroyDeferredOperationKHR");
            const pfn = tbl(self.dispatch).destroyDeferredOperationKHR.?;
            pfn(self.handle, operation, allocator);
        }

        /// `vkGetDeferredOperationMaxConcurrencyKHR`
        pub inline fn getDeferredOperationMaxConcurrencyKHR(self: @This(), operation: raw.DeferredOperationKHR) u32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeferredOperationMaxConcurrencyKHR", "vkGetDeferredOperationMaxConcurrencyKHR");
            const pfn = tbl(self.dispatch).getDeferredOperationMaxConcurrencyKHR.?;
            return pfn(self.handle, operation);
        }

        /// `vkGetDeferredOperationResultKHR`
        pub fn getDeferredOperationResultKHR(self: @This(), operation: raw.DeferredOperationKHR) GetDeferredOperationResultKHRError!GetDeferredOperationResultKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeferredOperationResultKHR", "vkGetDeferredOperationResultKHR");
            const pfn = tbl(self.dispatch).getDeferredOperationResultKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, operation);
            const status: GetDeferredOperationResultKHRStatus = switch (result) {
                .success => .success,
                .not_ready => .not_ready,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkDeferredOperationJoinKHR`
        pub fn deferredOperationJoinKHR(self: @This(), operation: raw.DeferredOperationKHR) DeferredOperationJoinKHRError!DeferredOperationJoinKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "deferredOperationJoinKHR", "vkDeferredOperationJoinKHR");
            const pfn = tbl(self.dispatch).deferredOperationJoinKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, operation);
            const status: DeferredOperationJoinKHRStatus = switch (result) {
                .success => .success,
                .thread_done_khr => .thread_done_khr,
                .thread_idle_khr => .thread_idle_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetPipelineExecutablePropertiesKHR`
        pub fn getPipelineExecutablePropertiesKHR(self: @This(), pipeline_info: *const raw.PipelineInfoKHR, properties: []raw.PipelineExecutablePropertiesKHR) GetPipelineExecutablePropertiesKHRError!GetPipelineExecutablePropertiesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineExecutablePropertiesKHR", "vkGetPipelineExecutablePropertiesKHR");
            const pfn = tbl(self.dispatch).getPipelineExecutablePropertiesKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, pipeline_info, &count, properties.ptr);
            const status: GetPipelineExecutablePropertiesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetPipelineExecutablePropertiesKHR`
        pub fn getPipelineExecutablePropertiesKHRAlloc(self: @This(), gpa: Allocator, pipeline_info: *const raw.PipelineInfoKHR) (GetPipelineExecutablePropertiesKHRError || Allocator.Error)![]raw.PipelineExecutablePropertiesKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineExecutablePropertiesKHR", "vkGetPipelineExecutablePropertiesKHR");
            const pfn = tbl(self.dispatch).getPipelineExecutablePropertiesKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, pipeline_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PipelineExecutablePropertiesKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, pipeline_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPipelineExecutableStatisticsKHR`
        pub fn getPipelineExecutableStatisticsKHR(self: @This(), executable_info: *const raw.PipelineExecutableInfoKHR, statistics: []raw.PipelineExecutableStatisticKHR) GetPipelineExecutableStatisticsKHRError!GetPipelineExecutableStatisticsKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineExecutableStatisticsKHR", "vkGetPipelineExecutableStatisticsKHR");
            const pfn = tbl(self.dispatch).getPipelineExecutableStatisticsKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(statistics.len);
            const result = pfn(self.handle, executable_info, &count, statistics.ptr);
            const status: GetPipelineExecutableStatisticsKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = statistics[0..count], .status = status };
        }

        /// `vkGetPipelineExecutableStatisticsKHR`
        pub fn getPipelineExecutableStatisticsKHRAlloc(self: @This(), gpa: Allocator, executable_info: *const raw.PipelineExecutableInfoKHR) (GetPipelineExecutableStatisticsKHRError || Allocator.Error)![]raw.PipelineExecutableStatisticKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineExecutableStatisticsKHR", "vkGetPipelineExecutableStatisticsKHR");
            const pfn = tbl(self.dispatch).getPipelineExecutableStatisticsKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, executable_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PipelineExecutableStatisticKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, executable_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetPipelineExecutableInternalRepresentationsKHR`
        pub fn getPipelineExecutableInternalRepresentationsKHR(self: @This(), executable_info: *const raw.PipelineExecutableInfoKHR, internal_representations: []raw.PipelineExecutableInternalRepresentationKHR) GetPipelineExecutableInternalRepresentationsKHRError!GetPipelineExecutableInternalRepresentationsKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineExecutableInternalRepresentationsKHR", "vkGetPipelineExecutableInternalRepresentationsKHR");
            const pfn = tbl(self.dispatch).getPipelineExecutableInternalRepresentationsKHR orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(internal_representations.len);
            const result = pfn(self.handle, executable_info, &count, internal_representations.ptr);
            const status: GetPipelineExecutableInternalRepresentationsKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = internal_representations[0..count], .status = status };
        }

        /// `vkGetPipelineExecutableInternalRepresentationsKHR`
        pub fn getPipelineExecutableInternalRepresentationsKHRAlloc(self: @This(), gpa: Allocator, executable_info: *const raw.PipelineExecutableInfoKHR) (GetPipelineExecutableInternalRepresentationsKHRError || Allocator.Error)![]raw.PipelineExecutableInternalRepresentationKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineExecutableInternalRepresentationsKHR", "vkGetPipelineExecutableInternalRepresentationsKHR");
            const pfn = tbl(self.dispatch).getPipelineExecutableInternalRepresentationsKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, executable_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.PipelineExecutableInternalRepresentationKHR, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, executable_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkCopyMemoryToImageEXT`
        pub fn copyMemoryToImageEXT(self: @This(), copy_memory_to_image_info: *const raw.CopyMemoryToImageInfo) CopyMemoryToImageEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyMemoryToImageEXT", "vkCopyMemoryToImageEXT");
            const pfn = tbl(self.dispatch).copyMemoryToImageEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, copy_memory_to_image_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCopyImageToMemoryEXT`
        pub fn copyImageToMemoryEXT(self: @This(), copy_image_to_memory_info: *const raw.CopyImageToMemoryInfo) CopyImageToMemoryEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyImageToMemoryEXT", "vkCopyImageToMemoryEXT");
            const pfn = tbl(self.dispatch).copyImageToMemoryEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, copy_image_to_memory_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCopyImageToImageEXT`
        pub fn copyImageToImageEXT(self: @This(), copy_image_to_image_info: *const raw.CopyImageToImageInfo) CopyImageToImageEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyImageToImageEXT", "vkCopyImageToImageEXT");
            const pfn = tbl(self.dispatch).copyImageToImageEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, copy_image_to_image_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkTransitionImageLayoutEXT`
        pub fn transitionImageLayoutEXT(self: @This(), transitions: []const raw.HostImageLayoutTransitionInfo) TransitionImageLayoutEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "transitionImageLayoutEXT", "vkTransitionImageLayoutEXT");
            const pfn = tbl(self.dispatch).transitionImageLayoutEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(transitions.len), transitions.ptr);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetImageSubresourceLayout2EXT`
        pub fn getImageSubresourceLayout2EXT(self: @This(), image: raw.Image, subresource: *const raw.ImageSubresource2) raw.SubresourceLayout2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSubresourceLayout2EXT", "vkGetImageSubresourceLayout2EXT");
            const pfn = tbl(self.dispatch).getImageSubresourceLayout2EXT.?;
            var out: raw.SubresourceLayout2 = undefined;
            out.s_type = .subresource_layout_2;
            out.p_next = null;
            pfn(self.handle, image, subresource, &out);
            return out;
        }

        /// `vkGetImageSubresourceLayout2EXT`
        pub fn getImageSubresourceLayout2EXTInto(self: @This(), image: raw.Image, subresource: *const raw.ImageSubresource2, out: *raw.SubresourceLayout2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSubresourceLayout2EXT", "vkGetImageSubresourceLayout2EXT");
            const pfn = tbl(self.dispatch).getImageSubresourceLayout2EXT.?;
            pfn(self.handle, image, subresource, out);
        }
        /// `vkMapMemory2KHR`
        pub fn mapMemory2KHR(self: @This(), memory_map_info: *const raw.MemoryMapInfo) MapMemory2KHRError!*anyopaque {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "mapMemory2KHR", "vkMapMemory2KHR");
            const pfn = tbl(self.dispatch).mapMemory2KHR orelse return error.CommandNotLoaded;
            var out: *anyopaque = undefined;
            const result = pfn(self.handle, memory_map_info, @ptrCast(&out));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkUnmapMemory2KHR`
        pub fn unmapMemory2KHR(self: @This(), memory_unmap_info: *const raw.MemoryUnmapInfo) UnmapMemory2KHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "unmapMemory2KHR", "vkUnmapMemory2KHR");
            const pfn = tbl(self.dispatch).unmapMemory2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, memory_unmap_info);
            switch (result) {
                .success => {},
                .error_memory_map_failed => return error.MemoryMapFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkReleaseSwapchainImagesEXT`
        pub fn releaseSwapchainImagesEXT(self: @This(), release_info: *const raw.ReleaseSwapchainImagesInfoKHR) ReleaseSwapchainImagesEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "releaseSwapchainImagesEXT", "vkReleaseSwapchainImagesEXT");
            const pfn = tbl(self.dispatch).releaseSwapchainImagesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, release_info);
            switch (result) {
                .success => {},
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetGeneratedCommandsMemoryRequirementsNV`
        pub fn getGeneratedCommandsMemoryRequirementsNV(self: @This(), info: *const raw.GeneratedCommandsMemoryRequirementsInfoNV) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGeneratedCommandsMemoryRequirementsNV", "vkGetGeneratedCommandsMemoryRequirementsNV");
            const pfn = tbl(self.dispatch).getGeneratedCommandsMemoryRequirementsNV.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetGeneratedCommandsMemoryRequirementsNV`
        pub fn getGeneratedCommandsMemoryRequirementsNVInto(self: @This(), info: *const raw.GeneratedCommandsMemoryRequirementsInfoNV, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGeneratedCommandsMemoryRequirementsNV", "vkGetGeneratedCommandsMemoryRequirementsNV");
            const pfn = tbl(self.dispatch).getGeneratedCommandsMemoryRequirementsNV.?;
            pfn(self.handle, info, out);
        }
        /// `vkCreateIndirectCommandsLayoutNV`
        pub fn createIndirectCommandsLayoutNV(self: @This(), create_info: *const raw.IndirectCommandsLayoutCreateInfoNV, allocator: ?*const raw.AllocationCallbacks) CreateIndirectCommandsLayoutNVError!raw.IndirectCommandsLayoutNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createIndirectCommandsLayoutNV", "vkCreateIndirectCommandsLayoutNV");
            const pfn = tbl(self.dispatch).createIndirectCommandsLayoutNV orelse return error.CommandNotLoaded;
            var out: raw.IndirectCommandsLayoutNV = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyIndirectCommandsLayoutNV`
        pub inline fn destroyIndirectCommandsLayoutNV(self: @This(), indirect_commands_layout: raw.IndirectCommandsLayoutNV, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyIndirectCommandsLayoutNV", "vkDestroyIndirectCommandsLayoutNV");
            const pfn = tbl(self.dispatch).destroyIndirectCommandsLayoutNV.?;
            pfn(self.handle, indirect_commands_layout, allocator);
        }

        /// `vkCreatePrivateDataSlotEXT`
        pub fn createPrivateDataSlotEXT(self: @This(), create_info: *const raw.PrivateDataSlotCreateInfo, allocator: ?*const raw.AllocationCallbacks) CreatePrivateDataSlotEXTError!raw.PrivateDataSlot {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createPrivateDataSlotEXT", "vkCreatePrivateDataSlotEXT");
            const pfn = tbl(self.dispatch).createPrivateDataSlotEXT orelse return error.CommandNotLoaded;
            var out: raw.PrivateDataSlot = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyPrivateDataSlotEXT`
        pub inline fn destroyPrivateDataSlotEXT(self: @This(), private_data_slot: raw.PrivateDataSlot, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyPrivateDataSlotEXT", "vkDestroyPrivateDataSlotEXT");
            const pfn = tbl(self.dispatch).destroyPrivateDataSlotEXT.?;
            pfn(self.handle, private_data_slot, allocator);
        }

        /// `vkSetPrivateDataEXT`
        pub fn setPrivateDataEXT(self: @This(), object_type: raw.ObjectType, object_handle: u64, private_data_slot: raw.PrivateDataSlot, data: u64) SetPrivateDataEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setPrivateDataEXT", "vkSetPrivateDataEXT");
            const pfn = tbl(self.dispatch).setPrivateDataEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, object_type, object_handle, private_data_slot, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetPrivateDataEXT`
        pub fn getPrivateDataEXT(self: @This(), object_type: raw.ObjectType, object_handle: u64, private_data_slot: raw.PrivateDataSlot) u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPrivateDataEXT", "vkGetPrivateDataEXT");
            const pfn = tbl(self.dispatch).getPrivateDataEXT.?;
            var out: u64 = undefined;
            pfn(self.handle, object_type, object_handle, private_data_slot, &out);
            return out;
        }

        /// `vkGetEncodedVideoSessionParametersKHR`
        pub fn getEncodedVideoSessionParametersKHR(self: @This(), video_session_parameters_info: *const raw.VideoEncodeSessionParametersGetInfoKHR, feedback_info: ?*raw.VideoEncodeSessionParametersFeedbackInfoKHR, data: []u8) GetEncodedVideoSessionParametersKHRError!GetEncodedVideoSessionParametersKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getEncodedVideoSessionParametersKHR", "vkGetEncodedVideoSessionParametersKHR");
            const pfn = tbl(self.dispatch).getEncodedVideoSessionParametersKHR orelse return error.CommandNotLoaded;
            var count: usize = @intCast(data.len);
            const result = pfn(self.handle, video_session_parameters_info, feedback_info, &count, @ptrCast(data.ptr));
            const status: GetEncodedVideoSessionParametersKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = data[0..count], .status = status };
        }

        /// `vkGetEncodedVideoSessionParametersKHR`
        pub fn getEncodedVideoSessionParametersKHRAlloc(self: @This(), gpa: Allocator, video_session_parameters_info: *const raw.VideoEncodeSessionParametersGetInfoKHR, feedback_info: ?*raw.VideoEncodeSessionParametersFeedbackInfoKHR) (GetEncodedVideoSessionParametersKHRError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getEncodedVideoSessionParametersKHR", "vkGetEncodedVideoSessionParametersKHR");
            const pfn = tbl(self.dispatch).getEncodedVideoSessionParametersKHR orelse return error.CommandNotLoaded;
            while (true) {
                var count: usize = 0;
                switch (pfn(self.handle, video_session_parameters_info, feedback_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(u8, count);
                errdefer gpa.free(buf);
                var n: usize = count;
                switch (pfn(self.handle, video_session_parameters_info, feedback_info, &n, @ptrCast(buf.ptr))) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkCreateCudaModuleNV`
        pub fn createCudaModuleNV(self: @This(), create_info: *const raw.CudaModuleCreateInfoNV, allocator: ?*const raw.AllocationCallbacks) CreateCudaModuleNVError!raw.CudaModuleNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createCudaModuleNV", "vkCreateCudaModuleNV");
            const pfn = tbl(self.dispatch).createCudaModuleNV orelse return error.CommandNotLoaded;
            var out: raw.CudaModuleNV = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetCudaModuleCacheNV`
        pub fn getCudaModuleCacheNV(self: @This(), module: raw.CudaModuleNV, cache_data: []u8) GetCudaModuleCacheNVError!GetCudaModuleCacheNVResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getCudaModuleCacheNV", "vkGetCudaModuleCacheNV");
            const pfn = tbl(self.dispatch).getCudaModuleCacheNV orelse return error.CommandNotLoaded;
            var count: usize = @intCast(cache_data.len);
            const result = pfn(self.handle, module, &count, @ptrCast(cache_data.ptr));
            const status: GetCudaModuleCacheNVStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = cache_data[0..count], .status = status };
        }

        /// `vkGetCudaModuleCacheNV`
        pub fn getCudaModuleCacheNVAlloc(self: @This(), gpa: Allocator, module: raw.CudaModuleNV) (GetCudaModuleCacheNVError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getCudaModuleCacheNV", "vkGetCudaModuleCacheNV");
            const pfn = tbl(self.dispatch).getCudaModuleCacheNV orelse return error.CommandNotLoaded;
            while (true) {
                var count: usize = 0;
                switch (pfn(self.handle, module, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(u8, count);
                errdefer gpa.free(buf);
                var n: usize = count;
                switch (pfn(self.handle, module, &n, @ptrCast(buf.ptr))) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_initialization_failed => return error.InitializationFailed,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkCreateCudaFunctionNV`
        pub fn createCudaFunctionNV(self: @This(), create_info: *const raw.CudaFunctionCreateInfoNV, allocator: ?*const raw.AllocationCallbacks) CreateCudaFunctionNVError!raw.CudaFunctionNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createCudaFunctionNV", "vkCreateCudaFunctionNV");
            const pfn = tbl(self.dispatch).createCudaFunctionNV orelse return error.CommandNotLoaded;
            var out: raw.CudaFunctionNV = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyCudaModuleNV`
        pub inline fn destroyCudaModuleNV(self: @This(), module: raw.CudaModuleNV, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyCudaModuleNV", "vkDestroyCudaModuleNV");
            const pfn = tbl(self.dispatch).destroyCudaModuleNV.?;
            pfn(self.handle, module, allocator);
        }

        /// `vkDestroyCudaFunctionNV`
        pub inline fn destroyCudaFunctionNV(self: @This(), function: raw.CudaFunctionNV, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyCudaFunctionNV", "vkDestroyCudaFunctionNV");
            const pfn = tbl(self.dispatch).destroyCudaFunctionNV.?;
            pfn(self.handle, function, allocator);
        }

        /// `vkSetLatencySleepModeLegacyNV`
        pub inline fn setLatencySleepModeLegacyNV(self: @This(), low_latency_mode: bool, low_latency_boost: bool, minimum_interval_us: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setLatencySleepModeLegacyNV", "vkSetLatencySleepModeLegacyNV");
            const pfn = tbl(self.dispatch).setLatencySleepModeLegacyNV.?;
            pfn(self.handle, @intFromBool(low_latency_mode), @intFromBool(low_latency_boost), minimum_interval_us);
        }

        /// `vkLatencySleepLegacyNV`
        pub inline fn latencySleepLegacyNV(self: @This(), signal_semaphore: raw.Semaphore, value: u64) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "latencySleepLegacyNV", "vkLatencySleepLegacyNV");
            const pfn = tbl(self.dispatch).latencySleepLegacyNV.?;
            pfn(self.handle, signal_semaphore, value);
        }

        /// `vkSetLatencyMarkerLegacyNV`
        pub inline fn setLatencyMarkerLegacyNV(self: @This(), frame_id: u64, marker: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setLatencyMarkerLegacyNV", "vkSetLatencyMarkerLegacyNV");
            const pfn = tbl(self.dispatch).setLatencyMarkerLegacyNV.?;
            pfn(self.handle, frame_id, marker);
        }

        /// `vkGetLatencyTimingsLegacyNV`
        pub inline fn getLatencyTimingsLegacyNV(self: @This(), timings: *anyopaque) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getLatencyTimingsLegacyNV", "vkGetLatencyTimingsLegacyNV");
            const pfn = tbl(self.dispatch).getLatencyTimingsLegacyNV.?;
            pfn(self.handle, timings);
        }

        /// `vkGetSleepStatusLegacyNV`
        pub fn getSleepStatusLegacyNV(self: @This()) raw.Bool32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSleepStatusLegacyNV", "vkGetSleepStatusLegacyNV");
            const pfn = tbl(self.dispatch).getSleepStatusLegacyNV.?;
            var out: raw.Bool32 = undefined;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkShutdownLatencyDeviceLegacyNV`
        pub inline fn shutdownLatencyDeviceLegacyNV(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "shutdownLatencyDeviceLegacyNV", "vkShutdownLatencyDeviceLegacyNV");
            const pfn = tbl(self.dispatch).shutdownLatencyDeviceLegacyNV.?;
            pfn(self.handle);
        }

        /// `vkExportMetalObjectsEXT`
        pub fn exportMetalObjectsEXT(self: @This()) raw.ExportMetalObjectsInfoEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "exportMetalObjectsEXT", "vkExportMetalObjectsEXT");
            const pfn = tbl(self.dispatch).exportMetalObjectsEXT.?;
            var out: raw.ExportMetalObjectsInfoEXT = undefined;
            out.s_type = .export_metal_objects_info_ext;
            out.p_next = null;
            pfn(self.handle, &out);
            return out;
        }

        /// `vkExportMetalObjectsEXT`
        pub fn exportMetalObjectsEXTInto(self: @This(), out: *raw.ExportMetalObjectsInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "exportMetalObjectsEXT", "vkExportMetalObjectsEXT");
            const pfn = tbl(self.dispatch).exportMetalObjectsEXT.?;
            pfn(self.handle, out);
        }
        /// `vkGetDescriptorSetLayoutSizeEXT`
        pub fn getDescriptorSetLayoutSizeEXT(self: @This(), layout: raw.DescriptorSetLayout) raw.DeviceSize {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutSizeEXT", "vkGetDescriptorSetLayoutSizeEXT");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutSizeEXT.?;
            var out: raw.DeviceSize = undefined;
            pfn(self.handle, layout, &out);
            return out;
        }

        /// `vkGetDescriptorSetLayoutBindingOffsetEXT`
        pub fn getDescriptorSetLayoutBindingOffsetEXT(self: @This(), layout: raw.DescriptorSetLayout, binding: u32) raw.DeviceSize {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutBindingOffsetEXT", "vkGetDescriptorSetLayoutBindingOffsetEXT");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutBindingOffsetEXT.?;
            var out: raw.DeviceSize = undefined;
            pfn(self.handle, layout, binding, &out);
            return out;
        }

        /// `vkGetDescriptorEXT`
        pub inline fn getDescriptorEXT(self: @This(), descriptor_info: *const raw.DescriptorGetInfoEXT, descriptor: []u8) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorEXT", "vkGetDescriptorEXT");
            const pfn = tbl(self.dispatch).getDescriptorEXT.?;
            pfn(self.handle, descriptor_info, @intCast(descriptor.len), @ptrCast(descriptor.ptr));
        }

        /// `vkGetBufferOpaqueCaptureDescriptorDataEXT`
        pub fn getBufferOpaqueCaptureDescriptorDataEXT(self: @This(), info: *const raw.BufferCaptureDescriptorDataInfoEXT, data: *anyopaque) GetBufferOpaqueCaptureDescriptorDataEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferOpaqueCaptureDescriptorDataEXT", "vkGetBufferOpaqueCaptureDescriptorDataEXT");
            const pfn = tbl(self.dispatch).getBufferOpaqueCaptureDescriptorDataEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetImageOpaqueCaptureDescriptorDataEXT`
        pub fn getImageOpaqueCaptureDescriptorDataEXT(self: @This(), info: *const raw.ImageCaptureDescriptorDataInfoEXT, data: *anyopaque) GetImageOpaqueCaptureDescriptorDataEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageOpaqueCaptureDescriptorDataEXT", "vkGetImageOpaqueCaptureDescriptorDataEXT");
            const pfn = tbl(self.dispatch).getImageOpaqueCaptureDescriptorDataEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetImageViewOpaqueCaptureDescriptorDataEXT`
        pub fn getImageViewOpaqueCaptureDescriptorDataEXT(self: @This(), info: *const raw.ImageViewCaptureDescriptorDataInfoEXT, data: *anyopaque) GetImageViewOpaqueCaptureDescriptorDataEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageViewOpaqueCaptureDescriptorDataEXT", "vkGetImageViewOpaqueCaptureDescriptorDataEXT");
            const pfn = tbl(self.dispatch).getImageViewOpaqueCaptureDescriptorDataEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetSamplerOpaqueCaptureDescriptorDataEXT`
        pub fn getSamplerOpaqueCaptureDescriptorDataEXT(self: @This(), info: *const raw.SamplerCaptureDescriptorDataInfoEXT, data: *anyopaque) GetSamplerOpaqueCaptureDescriptorDataEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSamplerOpaqueCaptureDescriptorDataEXT", "vkGetSamplerOpaqueCaptureDescriptorDataEXT");
            const pfn = tbl(self.dispatch).getSamplerOpaqueCaptureDescriptorDataEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetAccelerationStructureOpaqueCaptureDescriptorDataEXT`
        pub fn getAccelerationStructureOpaqueCaptureDescriptorDataEXT(self: @This(), info: *const raw.AccelerationStructureCaptureDescriptorDataInfoEXT, data: *anyopaque) GetAccelerationStructureOpaqueCaptureDescriptorDataEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getAccelerationStructureOpaqueCaptureDescriptorDataEXT", "vkGetAccelerationStructureOpaqueCaptureDescriptorDataEXT");
            const pfn = tbl(self.dispatch).getAccelerationStructureOpaqueCaptureDescriptorDataEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateAccelerationStructure2KHR`
        pub fn createAccelerationStructure2KHR(self: @This(), create_info: *const raw.AccelerationStructureCreateInfo2KHR, allocator: ?*const raw.AllocationCallbacks) CreateAccelerationStructure2KHRError!raw.AccelerationStructureKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createAccelerationStructure2KHR", "vkCreateAccelerationStructure2KHR");
            const pfn = tbl(self.dispatch).createAccelerationStructure2KHR orelse return error.CommandNotLoaded;
            var out: raw.AccelerationStructureKHR = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_validation_failed => return error.ValidationFailed,
                .error_unknown => return error.Unknown,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetDeviceFaultInfoEXT`
        pub fn getDeviceFaultInfoEXT(self: @This(), fault_counts: *raw.DeviceFaultCountsEXT, fault_info: ?*raw.DeviceFaultInfoEXT) GetDeviceFaultInfoEXTError!GetDeviceFaultInfoEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceFaultInfoEXT", "vkGetDeviceFaultInfoEXT");
            const pfn = tbl(self.dispatch).getDeviceFaultInfoEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, fault_counts, fault_info);
            const status: GetDeviceFaultInfoEXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetMemoryZirconHandleFUCHSIA`
        pub fn getMemoryZirconHandleFUCHSIA(self: @This(), get_zircon_handle_info: *const raw.MemoryGetZirconHandleInfoFUCHSIA, zircon_handle: *platform.zx_handle_t) GetMemoryZirconHandleFUCHSIAError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryZirconHandleFUCHSIA", "vkGetMemoryZirconHandleFUCHSIA");
            const pfn = tbl(self.dispatch).getMemoryZirconHandleFUCHSIA orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, get_zircon_handle_info, zircon_handle);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetMemoryZirconHandlePropertiesFUCHSIA`
        pub fn getMemoryZirconHandlePropertiesFUCHSIA(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, zircon_handle: platform.zx_handle_t) GetMemoryZirconHandlePropertiesFUCHSIAError!raw.MemoryZirconHandlePropertiesFUCHSIA {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryZirconHandlePropertiesFUCHSIA", "vkGetMemoryZirconHandlePropertiesFUCHSIA");
            const pfn = tbl(self.dispatch).getMemoryZirconHandlePropertiesFUCHSIA orelse return error.CommandNotLoaded;
            var out: raw.MemoryZirconHandlePropertiesFUCHSIA = undefined;
            out.s_type = .memory_zircon_handle_properties_fuchsia;
            out.p_next = null;
            const result = pfn(self.handle, handle_type, zircon_handle, &out);
            switch (result) {
                .success => {},
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryZirconHandlePropertiesFUCHSIA`
        pub fn getMemoryZirconHandlePropertiesFUCHSIAInto(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, zircon_handle: platform.zx_handle_t, out: *raw.MemoryZirconHandlePropertiesFUCHSIA) GetMemoryZirconHandlePropertiesFUCHSIAError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryZirconHandlePropertiesFUCHSIA", "vkGetMemoryZirconHandlePropertiesFUCHSIA");
            const pfn = tbl(self.dispatch).getMemoryZirconHandlePropertiesFUCHSIA orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, handle_type, zircon_handle, out);
            switch (result) {
                .success => {},
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkImportSemaphoreZirconHandleFUCHSIA`
        pub fn importSemaphoreZirconHandleFUCHSIA(self: @This(), import_semaphore_zircon_handle_info: *const raw.ImportSemaphoreZirconHandleInfoFUCHSIA) ImportSemaphoreZirconHandleFUCHSIAError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "importSemaphoreZirconHandleFUCHSIA", "vkImportSemaphoreZirconHandleFUCHSIA");
            const pfn = tbl(self.dispatch).importSemaphoreZirconHandleFUCHSIA orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, import_semaphore_zircon_handle_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetSemaphoreZirconHandleFUCHSIA`
        pub fn getSemaphoreZirconHandleFUCHSIA(self: @This(), get_zircon_handle_info: *const raw.SemaphoreGetZirconHandleInfoFUCHSIA, zircon_handle: *platform.zx_handle_t) GetSemaphoreZirconHandleFUCHSIAError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getSemaphoreZirconHandleFUCHSIA", "vkGetSemaphoreZirconHandleFUCHSIA");
            const pfn = tbl(self.dispatch).getSemaphoreZirconHandleFUCHSIA orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, get_zircon_handle_info, zircon_handle);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCreateBufferCollectionFUCHSIA`
        pub fn createBufferCollectionFUCHSIA(self: @This(), create_info: *const raw.BufferCollectionCreateInfoFUCHSIA, allocator: ?*const raw.AllocationCallbacks) CreateBufferCollectionFUCHSIAError!raw.BufferCollectionFUCHSIA {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createBufferCollectionFUCHSIA", "vkCreateBufferCollectionFUCHSIA");
            const pfn = tbl(self.dispatch).createBufferCollectionFUCHSIA orelse return error.CommandNotLoaded;
            var out: raw.BufferCollectionFUCHSIA = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkSetBufferCollectionImageConstraintsFUCHSIA`
        pub fn setBufferCollectionImageConstraintsFUCHSIA(self: @This(), collection: raw.BufferCollectionFUCHSIA, image_constraints_info: *const raw.ImageConstraintsInfoFUCHSIA) SetBufferCollectionImageConstraintsFUCHSIAError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setBufferCollectionImageConstraintsFUCHSIA", "vkSetBufferCollectionImageConstraintsFUCHSIA");
            const pfn = tbl(self.dispatch).setBufferCollectionImageConstraintsFUCHSIA orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, collection, image_constraints_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkSetBufferCollectionBufferConstraintsFUCHSIA`
        pub fn setBufferCollectionBufferConstraintsFUCHSIA(self: @This(), collection: raw.BufferCollectionFUCHSIA, buffer_constraints_info: *const raw.BufferConstraintsInfoFUCHSIA) SetBufferCollectionBufferConstraintsFUCHSIAError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setBufferCollectionBufferConstraintsFUCHSIA", "vkSetBufferCollectionBufferConstraintsFUCHSIA");
            const pfn = tbl(self.dispatch).setBufferCollectionBufferConstraintsFUCHSIA orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, collection, buffer_constraints_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_format_not_supported => return error.FormatNotSupported,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkDestroyBufferCollectionFUCHSIA`
        pub inline fn destroyBufferCollectionFUCHSIA(self: @This(), collection: raw.BufferCollectionFUCHSIA, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyBufferCollectionFUCHSIA", "vkDestroyBufferCollectionFUCHSIA");
            const pfn = tbl(self.dispatch).destroyBufferCollectionFUCHSIA.?;
            pfn(self.handle, collection, allocator);
        }

        /// `vkGetBufferCollectionPropertiesFUCHSIA`
        pub fn getBufferCollectionPropertiesFUCHSIA(self: @This(), collection: raw.BufferCollectionFUCHSIA) GetBufferCollectionPropertiesFUCHSIAError!raw.BufferCollectionPropertiesFUCHSIA {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferCollectionPropertiesFUCHSIA", "vkGetBufferCollectionPropertiesFUCHSIA");
            const pfn = tbl(self.dispatch).getBufferCollectionPropertiesFUCHSIA orelse return error.CommandNotLoaded;
            var out: raw.BufferCollectionPropertiesFUCHSIA = undefined;
            out.s_type = .buffer_collection_properties_fuchsia;
            out.p_next = null;
            const result = pfn(self.handle, collection, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetBufferCollectionPropertiesFUCHSIA`
        pub fn getBufferCollectionPropertiesFUCHSIAInto(self: @This(), collection: raw.BufferCollectionFUCHSIA, out: *raw.BufferCollectionPropertiesFUCHSIA) GetBufferCollectionPropertiesFUCHSIAError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getBufferCollectionPropertiesFUCHSIA", "vkGetBufferCollectionPropertiesFUCHSIA");
            const pfn = tbl(self.dispatch).getBufferCollectionPropertiesFUCHSIA orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, collection, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetDeviceSubpassShadingMaxWorkgroupSizeHUAWEI`
        pub fn getDeviceSubpassShadingMaxWorkgroupSizeHUAWEI(self: @This(), renderpass: raw.RenderPass) GetDeviceSubpassShadingMaxWorkgroupSizeHUAWEIError!raw.Extent2D {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceSubpassShadingMaxWorkgroupSizeHUAWEI", "vkGetDeviceSubpassShadingMaxWorkgroupSizeHUAWEI");
            const pfn = tbl(self.dispatch).getDeviceSubpassShadingMaxWorkgroupSizeHUAWEI orelse return error.CommandNotLoaded;
            var out: raw.Extent2D = undefined;
            const result = pfn(self.handle, renderpass, @ptrCast(&out));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryRemoteAddressNV`
        pub fn getMemoryRemoteAddressNV(self: @This(), memory_get_remote_address_info: *const raw.MemoryGetRemoteAddressInfoNV) GetMemoryRemoteAddressNVError!raw.RemoteAddressNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryRemoteAddressNV", "vkGetMemoryRemoteAddressNV");
            const pfn = tbl(self.dispatch).getMemoryRemoteAddressNV orelse return error.CommandNotLoaded;
            var out: raw.RemoteAddressNV = undefined;
            const result = pfn(self.handle, memory_get_remote_address_info, &out);
            switch (result) {
                .success => {},
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPipelinePropertiesEXT`
        pub fn getPipelinePropertiesEXT(self: @This(), pipeline_info: *const raw.PipelineInfoKHR) GetPipelinePropertiesEXTError!raw.BaseOutStructure {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelinePropertiesEXT", "vkGetPipelinePropertiesEXT");
            const pfn = tbl(self.dispatch).getPipelinePropertiesEXT orelse return error.CommandNotLoaded;
            var out: raw.BaseOutStructure = undefined;
            const result = pfn(self.handle, pipeline_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateMicromapEXT`
        pub fn createMicromapEXT(self: @This(), create_info: *const raw.MicromapCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateMicromapEXTError!raw.MicromapEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createMicromapEXT", "vkCreateMicromapEXT");
            const pfn = tbl(self.dispatch).createMicromapEXT orelse return error.CommandNotLoaded;
            var out: raw.MicromapEXT = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_opaque_capture_address => return error.InvalidOpaqueCaptureAddress,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyMicromapEXT`
        pub inline fn destroyMicromapEXT(self: @This(), micromap: raw.MicromapEXT, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyMicromapEXT", "vkDestroyMicromapEXT");
            const pfn = tbl(self.dispatch).destroyMicromapEXT.?;
            pfn(self.handle, micromap, allocator);
        }

        /// `vkBuildMicromapsEXT`
        pub fn buildMicromapsEXT(self: @This(), deferred_operation: raw.DeferredOperationKHR, infos: []const raw.MicromapBuildInfoEXT) BuildMicromapsEXTError!BuildMicromapsEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "buildMicromapsEXT", "vkBuildMicromapsEXT");
            const pfn = tbl(self.dispatch).buildMicromapsEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, deferred_operation, @intCast(infos.len), infos.ptr);
            const status: BuildMicromapsEXTStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCopyMicromapEXT`
        pub fn copyMicromapEXT(self: @This(), deferred_operation: raw.DeferredOperationKHR, info: *const raw.CopyMicromapInfoEXT) CopyMicromapEXTError!CopyMicromapEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyMicromapEXT", "vkCopyMicromapEXT");
            const pfn = tbl(self.dispatch).copyMicromapEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, deferred_operation, info);
            const status: CopyMicromapEXTStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCopyMicromapToMemoryEXT`
        pub fn copyMicromapToMemoryEXT(self: @This(), deferred_operation: raw.DeferredOperationKHR, info: *const raw.CopyMicromapToMemoryInfoEXT) CopyMicromapToMemoryEXTError!CopyMicromapToMemoryEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyMicromapToMemoryEXT", "vkCopyMicromapToMemoryEXT");
            const pfn = tbl(self.dispatch).copyMicromapToMemoryEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, deferred_operation, info);
            const status: CopyMicromapToMemoryEXTStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCopyMemoryToMicromapEXT`
        pub fn copyMemoryToMicromapEXT(self: @This(), deferred_operation: raw.DeferredOperationKHR, info: *const raw.CopyMemoryToMicromapInfoEXT) CopyMemoryToMicromapEXTError!CopyMemoryToMicromapEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "copyMemoryToMicromapEXT", "vkCopyMemoryToMicromapEXT");
            const pfn = tbl(self.dispatch).copyMemoryToMicromapEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, deferred_operation, info);
            const status: CopyMemoryToMicromapEXTStatus = switch (result) {
                .success => .success,
                .operation_deferred_khr => .operation_deferred_khr,
                .operation_not_deferred_khr => .operation_not_deferred_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkWriteMicromapsPropertiesEXT`
        pub fn writeMicromapsPropertiesEXT(self: @This(), micromaps: []const raw.MicromapEXT, query_type: raw.QueryType, data: []u8, stride: usize) WriteMicromapsPropertiesEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "writeMicromapsPropertiesEXT", "vkWriteMicromapsPropertiesEXT");
            const pfn = tbl(self.dispatch).writeMicromapsPropertiesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(micromaps.len), micromaps.ptr, query_type, @intCast(data.len), @ptrCast(data.ptr), stride);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDeviceMicromapCompatibilityEXT`
        pub fn getDeviceMicromapCompatibilityEXT(self: @This(), version_info: *const raw.MicromapVersionInfoEXT) raw.AccelerationStructureCompatibilityKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceMicromapCompatibilityEXT", "vkGetDeviceMicromapCompatibilityEXT");
            const pfn = tbl(self.dispatch).getDeviceMicromapCompatibilityEXT.?;
            var out: raw.AccelerationStructureCompatibilityKHR = undefined;
            pfn(self.handle, version_info, &out);
            return out;
        }

        /// `vkGetMicromapBuildSizesEXT`
        pub fn getMicromapBuildSizesEXT(self: @This(), build_type: raw.AccelerationStructureBuildTypeKHR, build_info: *const raw.MicromapBuildInfoEXT) raw.MicromapBuildSizesInfoEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMicromapBuildSizesEXT", "vkGetMicromapBuildSizesEXT");
            const pfn = tbl(self.dispatch).getMicromapBuildSizesEXT.?;
            var out: raw.MicromapBuildSizesInfoEXT = undefined;
            out.s_type = .micromap_build_sizes_info_ext;
            out.p_next = null;
            pfn(self.handle, build_type, build_info, &out);
            return out;
        }

        /// `vkGetMicromapBuildSizesEXT`
        pub fn getMicromapBuildSizesEXTInto(self: @This(), build_type: raw.AccelerationStructureBuildTypeKHR, build_info: *const raw.MicromapBuildInfoEXT, out: *raw.MicromapBuildSizesInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMicromapBuildSizesEXT", "vkGetMicromapBuildSizesEXT");
            const pfn = tbl(self.dispatch).getMicromapBuildSizesEXT.?;
            pfn(self.handle, build_type, build_info, out);
        }
        /// `vkSetDeviceMemoryPriorityEXT`
        pub inline fn setDeviceMemoryPriorityEXT(self: @This(), memory: raw.DeviceMemory, priority: f32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setDeviceMemoryPriorityEXT", "vkSetDeviceMemoryPriorityEXT");
            const pfn = tbl(self.dispatch).setDeviceMemoryPriorityEXT.?;
            pfn(self.handle, memory, priority);
        }

        /// `vkGetDeviceBufferMemoryRequirementsKHR`
        pub fn getDeviceBufferMemoryRequirementsKHR(self: @This(), info: *const raw.DeviceBufferMemoryRequirements) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceBufferMemoryRequirementsKHR", "vkGetDeviceBufferMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getDeviceBufferMemoryRequirementsKHR.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDeviceBufferMemoryRequirementsKHR`
        pub fn getDeviceBufferMemoryRequirementsKHRInto(self: @This(), info: *const raw.DeviceBufferMemoryRequirements, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceBufferMemoryRequirementsKHR", "vkGetDeviceBufferMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getDeviceBufferMemoryRequirementsKHR.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetDeviceImageMemoryRequirementsKHR`
        pub fn getDeviceImageMemoryRequirementsKHR(self: @This(), info: *const raw.DeviceImageMemoryRequirements) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageMemoryRequirementsKHR", "vkGetDeviceImageMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getDeviceImageMemoryRequirementsKHR.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDeviceImageMemoryRequirementsKHR`
        pub fn getDeviceImageMemoryRequirementsKHRInto(self: @This(), info: *const raw.DeviceImageMemoryRequirements, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageMemoryRequirementsKHR", "vkGetDeviceImageMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getDeviceImageMemoryRequirementsKHR.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetDeviceImageSparseMemoryRequirementsKHR`
        pub fn getDeviceImageSparseMemoryRequirementsKHR(self: @This(), info: *const raw.DeviceImageMemoryRequirements, sparse_memory_requirements: []raw.SparseImageMemoryRequirements2) []raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSparseMemoryRequirementsKHR", "vkGetDeviceImageSparseMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getDeviceImageSparseMemoryRequirementsKHR.?;
            var count: u32 = @intCast(sparse_memory_requirements.len);
            pfn(self.handle, info, &count, sparse_memory_requirements.ptr);
            return sparse_memory_requirements[0..count];
        }

        /// `vkGetDeviceImageSparseMemoryRequirementsKHR`
        pub fn getDeviceImageSparseMemoryRequirementsKHRAlloc(self: @This(), gpa: Allocator, info: *const raw.DeviceImageMemoryRequirements) Allocator.Error![]raw.SparseImageMemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSparseMemoryRequirementsKHR", "vkGetDeviceImageSparseMemoryRequirementsKHR");
            const pfn = tbl(self.dispatch).getDeviceImageSparseMemoryRequirementsKHR.?;
            var count: u32 = 0;
            pfn(self.handle, info, &count, null);
            const buf = try gpa.alloc(raw.SparseImageMemoryRequirements2, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, info, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetDescriptorSetLayoutHostMappingInfoVALVE`
        pub fn getDescriptorSetLayoutHostMappingInfoVALVE(self: @This(), binding_reference: *const raw.DescriptorSetBindingReferenceVALVE) raw.DescriptorSetLayoutHostMappingInfoVALVE {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutHostMappingInfoVALVE", "vkGetDescriptorSetLayoutHostMappingInfoVALVE");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutHostMappingInfoVALVE.?;
            var out: raw.DescriptorSetLayoutHostMappingInfoVALVE = undefined;
            out.s_type = .descriptor_set_layout_host_mapping_info_valve;
            out.p_next = null;
            pfn(self.handle, binding_reference, &out);
            return out;
        }

        /// `vkGetDescriptorSetLayoutHostMappingInfoVALVE`
        pub fn getDescriptorSetLayoutHostMappingInfoVALVEInto(self: @This(), binding_reference: *const raw.DescriptorSetBindingReferenceVALVE, out: *raw.DescriptorSetLayoutHostMappingInfoVALVE) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetLayoutHostMappingInfoVALVE", "vkGetDescriptorSetLayoutHostMappingInfoVALVE");
            const pfn = tbl(self.dispatch).getDescriptorSetLayoutHostMappingInfoVALVE.?;
            pfn(self.handle, binding_reference, out);
        }
        /// `vkGetDescriptorSetHostMappingVALVE`
        pub fn getDescriptorSetHostMappingVALVE(self: @This(), descriptor_set: raw.DescriptorSet) *anyopaque {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDescriptorSetHostMappingVALVE", "vkGetDescriptorSetHostMappingVALVE");
            const pfn = tbl(self.dispatch).getDescriptorSetHostMappingVALVE.?;
            var out: *anyopaque = undefined;
            pfn(self.handle, descriptor_set, @ptrCast(&out));
            return out;
        }

        /// `vkGetPipelineIndirectMemoryRequirementsNV`
        pub fn getPipelineIndirectMemoryRequirementsNV(self: @This(), create_info: *const raw.ComputePipelineCreateInfo) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineIndirectMemoryRequirementsNV", "vkGetPipelineIndirectMemoryRequirementsNV");
            const pfn = tbl(self.dispatch).getPipelineIndirectMemoryRequirementsNV.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, create_info, &out);
            return out;
        }

        /// `vkGetPipelineIndirectMemoryRequirementsNV`
        pub fn getPipelineIndirectMemoryRequirementsNVInto(self: @This(), create_info: *const raw.ComputePipelineCreateInfo, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineIndirectMemoryRequirementsNV", "vkGetPipelineIndirectMemoryRequirementsNV");
            const pfn = tbl(self.dispatch).getPipelineIndirectMemoryRequirementsNV.?;
            pfn(self.handle, create_info, out);
        }
        /// `vkGetPipelineIndirectDeviceAddressNV`
        pub inline fn getPipelineIndirectDeviceAddressNV(self: @This(), info: *const raw.PipelineIndirectDeviceAddressInfoNV) raw.DeviceAddress {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineIndirectDeviceAddressNV", "vkGetPipelineIndirectDeviceAddressNV");
            const pfn = tbl(self.dispatch).getPipelineIndirectDeviceAddressNV.?;
            return pfn(self.handle, info);
        }

        /// `vkGetNativeBufferPropertiesOHOS`
        pub fn getNativeBufferPropertiesOHOS(self: @This(), buffer: *const platform.OH_NativeBuffer) GetNativeBufferPropertiesOHOSError!raw.NativeBufferPropertiesOHOS {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getNativeBufferPropertiesOHOS", "vkGetNativeBufferPropertiesOHOS");
            const pfn = tbl(self.dispatch).getNativeBufferPropertiesOHOS orelse return error.CommandNotLoaded;
            var out: raw.NativeBufferPropertiesOHOS = undefined;
            out.s_type = .native_buffer_properties_ohos;
            out.p_next = null;
            const result = pfn(self.handle, buffer, &out);
            switch (result) {
                .success => {},
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetNativeBufferPropertiesOHOS`
        pub fn getNativeBufferPropertiesOHOSInto(self: @This(), buffer: *const platform.OH_NativeBuffer, out: *raw.NativeBufferPropertiesOHOS) GetNativeBufferPropertiesOHOSError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getNativeBufferPropertiesOHOS", "vkGetNativeBufferPropertiesOHOS");
            const pfn = tbl(self.dispatch).getNativeBufferPropertiesOHOS orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, buffer, out);
            switch (result) {
                .success => {},
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetMemoryNativeBufferOHOS`
        pub fn getMemoryNativeBufferOHOS(self: @This(), info: *const raw.MemoryGetNativeBufferInfoOHOS) GetMemoryNativeBufferOHOSError!*platform.OH_NativeBuffer {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryNativeBufferOHOS", "vkGetMemoryNativeBufferOHOS");
            const pfn = tbl(self.dispatch).getMemoryNativeBufferOHOS orelse return error.CommandNotLoaded;
            var out: *platform.OH_NativeBuffer = undefined;
            const result = pfn(self.handle, info, @ptrCast(&out));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateTensorARM`
        pub fn createTensorARM(self: @This(), create_info: *const raw.TensorCreateInfoARM, allocator: ?*const raw.AllocationCallbacks) CreateTensorARMError!raw.TensorARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createTensorARM", "vkCreateTensorARM");
            const pfn = tbl(self.dispatch).createTensorARM orelse return error.CommandNotLoaded;
            var out: raw.TensorARM = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyTensorARM`
        pub inline fn destroyTensorARM(self: @This(), tensor: raw.TensorARM, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyTensorARM", "vkDestroyTensorARM");
            const pfn = tbl(self.dispatch).destroyTensorARM.?;
            pfn(self.handle, tensor, allocator);
        }

        /// `vkCreateTensorViewARM`
        pub fn createTensorViewARM(self: @This(), create_info: *const raw.TensorViewCreateInfoARM, allocator: ?*const raw.AllocationCallbacks) CreateTensorViewARMError!raw.TensorViewARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createTensorViewARM", "vkCreateTensorViewARM");
            const pfn = tbl(self.dispatch).createTensorViewARM orelse return error.CommandNotLoaded;
            var out: raw.TensorViewARM = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyTensorViewARM`
        pub inline fn destroyTensorViewARM(self: @This(), tensor_view: raw.TensorViewARM, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyTensorViewARM", "vkDestroyTensorViewARM");
            const pfn = tbl(self.dispatch).destroyTensorViewARM.?;
            pfn(self.handle, tensor_view, allocator);
        }

        /// `vkGetTensorMemoryRequirementsARM`
        pub fn getTensorMemoryRequirementsARM(self: @This(), info: *const raw.TensorMemoryRequirementsInfoARM) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getTensorMemoryRequirementsARM", "vkGetTensorMemoryRequirementsARM");
            const pfn = tbl(self.dispatch).getTensorMemoryRequirementsARM.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetTensorMemoryRequirementsARM`
        pub fn getTensorMemoryRequirementsARMInto(self: @This(), info: *const raw.TensorMemoryRequirementsInfoARM, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getTensorMemoryRequirementsARM", "vkGetTensorMemoryRequirementsARM");
            const pfn = tbl(self.dispatch).getTensorMemoryRequirementsARM.?;
            pfn(self.handle, info, out);
        }
        /// `vkBindTensorMemoryARM`
        pub fn bindTensorMemoryARM(self: @This(), bind_infos: []const raw.BindTensorMemoryInfoARM) BindTensorMemoryARMError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindTensorMemoryARM", "vkBindTensorMemoryARM");
            const pfn = tbl(self.dispatch).bindTensorMemoryARM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_infos.len), bind_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetDeviceTensorMemoryRequirementsARM`
        pub fn getDeviceTensorMemoryRequirementsARM(self: @This(), info: *const raw.DeviceTensorMemoryRequirementsARM) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceTensorMemoryRequirementsARM", "vkGetDeviceTensorMemoryRequirementsARM");
            const pfn = tbl(self.dispatch).getDeviceTensorMemoryRequirementsARM.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDeviceTensorMemoryRequirementsARM`
        pub fn getDeviceTensorMemoryRequirementsARMInto(self: @This(), info: *const raw.DeviceTensorMemoryRequirementsARM, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceTensorMemoryRequirementsARM", "vkGetDeviceTensorMemoryRequirementsARM");
            const pfn = tbl(self.dispatch).getDeviceTensorMemoryRequirementsARM.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetTensorOpaqueCaptureDescriptorDataARM`
        pub fn getTensorOpaqueCaptureDescriptorDataARM(self: @This(), info: *const raw.TensorCaptureDescriptorDataInfoARM, data: *anyopaque) GetTensorOpaqueCaptureDescriptorDataARMError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getTensorOpaqueCaptureDescriptorDataARM", "vkGetTensorOpaqueCaptureDescriptorDataARM");
            const pfn = tbl(self.dispatch).getTensorOpaqueCaptureDescriptorDataARM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetTensorViewOpaqueCaptureDescriptorDataARM`
        pub fn getTensorViewOpaqueCaptureDescriptorDataARM(self: @This(), info: *const raw.TensorViewCaptureDescriptorDataInfoARM, data: *anyopaque) GetTensorViewOpaqueCaptureDescriptorDataARMError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getTensorViewOpaqueCaptureDescriptorDataARM", "vkGetTensorViewOpaqueCaptureDescriptorDataARM");
            const pfn = tbl(self.dispatch).getTensorViewOpaqueCaptureDescriptorDataARM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, data);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetShaderModuleIdentifierEXT`
        pub fn getShaderModuleIdentifierEXT(self: @This(), shader_module: raw.ShaderModule) raw.ShaderModuleIdentifierEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderModuleIdentifierEXT", "vkGetShaderModuleIdentifierEXT");
            const pfn = tbl(self.dispatch).getShaderModuleIdentifierEXT.?;
            var out: raw.ShaderModuleIdentifierEXT = undefined;
            out.s_type = .shader_module_identifier_ext;
            out.p_next = null;
            pfn(self.handle, shader_module, &out);
            return out;
        }

        /// `vkGetShaderModuleIdentifierEXT`
        pub fn getShaderModuleIdentifierEXTInto(self: @This(), shader_module: raw.ShaderModule, out: *raw.ShaderModuleIdentifierEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderModuleIdentifierEXT", "vkGetShaderModuleIdentifierEXT");
            const pfn = tbl(self.dispatch).getShaderModuleIdentifierEXT.?;
            pfn(self.handle, shader_module, out);
        }
        /// `vkGetShaderModuleCreateInfoIdentifierEXT`
        pub fn getShaderModuleCreateInfoIdentifierEXT(self: @This(), create_info: *const raw.ShaderModuleCreateInfo) raw.ShaderModuleIdentifierEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderModuleCreateInfoIdentifierEXT", "vkGetShaderModuleCreateInfoIdentifierEXT");
            const pfn = tbl(self.dispatch).getShaderModuleCreateInfoIdentifierEXT.?;
            var out: raw.ShaderModuleIdentifierEXT = undefined;
            out.s_type = .shader_module_identifier_ext;
            out.p_next = null;
            pfn(self.handle, create_info, &out);
            return out;
        }

        /// `vkGetShaderModuleCreateInfoIdentifierEXT`
        pub fn getShaderModuleCreateInfoIdentifierEXTInto(self: @This(), create_info: *const raw.ShaderModuleCreateInfo, out: *raw.ShaderModuleIdentifierEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderModuleCreateInfoIdentifierEXT", "vkGetShaderModuleCreateInfoIdentifierEXT");
            const pfn = tbl(self.dispatch).getShaderModuleCreateInfoIdentifierEXT.?;
            pfn(self.handle, create_info, out);
        }
        /// `vkCreateOpticalFlowSessionNV`
        pub fn createOpticalFlowSessionNV(self: @This(), create_info: *const raw.OpticalFlowSessionCreateInfoNV, allocator: ?*const raw.AllocationCallbacks) CreateOpticalFlowSessionNVError!raw.OpticalFlowSessionNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createOpticalFlowSessionNV", "vkCreateOpticalFlowSessionNV");
            const pfn = tbl(self.dispatch).createOpticalFlowSessionNV orelse return error.CommandNotLoaded;
            var out: raw.OpticalFlowSessionNV = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyOpticalFlowSessionNV`
        pub inline fn destroyOpticalFlowSessionNV(self: @This(), session: raw.OpticalFlowSessionNV, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyOpticalFlowSessionNV", "vkDestroyOpticalFlowSessionNV");
            const pfn = tbl(self.dispatch).destroyOpticalFlowSessionNV.?;
            pfn(self.handle, session, allocator);
        }

        /// `vkBindOpticalFlowSessionImageNV`
        pub fn bindOpticalFlowSessionImageNV(self: @This(), session: raw.OpticalFlowSessionNV, binding_point: raw.OpticalFlowSessionBindingPointNV, view: raw.ImageView, layout: raw.ImageLayout) BindOpticalFlowSessionImageNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindOpticalFlowSessionImageNV", "vkBindOpticalFlowSessionImageNV");
            const pfn = tbl(self.dispatch).bindOpticalFlowSessionImageNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, session, binding_point, view, layout);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetRenderingAreaGranularityKHR`
        pub fn getRenderingAreaGranularityKHR(self: @This(), rendering_area_info: *const raw.RenderingAreaInfo) raw.Extent2D {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getRenderingAreaGranularityKHR", "vkGetRenderingAreaGranularityKHR");
            const pfn = tbl(self.dispatch).getRenderingAreaGranularityKHR.?;
            var out: raw.Extent2D = undefined;
            pfn(self.handle, rendering_area_info, &out);
            return out;
        }

        /// `vkGetDeviceImageSubresourceLayoutKHR`
        pub fn getDeviceImageSubresourceLayoutKHR(self: @This(), info: *const raw.DeviceImageSubresourceInfo) raw.SubresourceLayout2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSubresourceLayoutKHR", "vkGetDeviceImageSubresourceLayoutKHR");
            const pfn = tbl(self.dispatch).getDeviceImageSubresourceLayoutKHR.?;
            var out: raw.SubresourceLayout2 = undefined;
            out.s_type = .subresource_layout_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDeviceImageSubresourceLayoutKHR`
        pub fn getDeviceImageSubresourceLayoutKHRInto(self: @This(), info: *const raw.DeviceImageSubresourceInfo, out: *raw.SubresourceLayout2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceImageSubresourceLayoutKHR", "vkGetDeviceImageSubresourceLayoutKHR");
            const pfn = tbl(self.dispatch).getDeviceImageSubresourceLayoutKHR.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetImageSubresourceLayout2KHR`
        pub fn getImageSubresourceLayout2KHR(self: @This(), image: raw.Image, subresource: *const raw.ImageSubresource2) raw.SubresourceLayout2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSubresourceLayout2KHR", "vkGetImageSubresourceLayout2KHR");
            const pfn = tbl(self.dispatch).getImageSubresourceLayout2KHR.?;
            var out: raw.SubresourceLayout2 = undefined;
            out.s_type = .subresource_layout_2;
            out.p_next = null;
            pfn(self.handle, image, subresource, &out);
            return out;
        }

        /// `vkGetImageSubresourceLayout2KHR`
        pub fn getImageSubresourceLayout2KHRInto(self: @This(), image: raw.Image, subresource: *const raw.ImageSubresource2, out: *raw.SubresourceLayout2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getImageSubresourceLayout2KHR", "vkGetImageSubresourceLayout2KHR");
            const pfn = tbl(self.dispatch).getImageSubresourceLayout2KHR.?;
            pfn(self.handle, image, subresource, out);
        }
        /// `vkAntiLagUpdateAMD`
        pub inline fn antiLagUpdateAMD(self: @This(), data: *const raw.AntiLagDataAMD) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "antiLagUpdateAMD", "vkAntiLagUpdateAMD");
            const pfn = tbl(self.dispatch).antiLagUpdateAMD.?;
            pfn(self.handle, data);
        }

        /// `vkWaitForPresent2KHR`
        pub fn waitForPresent2KHR(self: @This(), swapchain: raw.SwapchainKHR, present_wait2_info: *const raw.PresentWait2InfoKHR) WaitForPresent2KHRError!WaitForPresent2KHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "waitForPresent2KHR", "vkWaitForPresent2KHR");
            const pfn = tbl(self.dispatch).waitForPresent2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain, present_wait2_info);
            const status: WaitForPresent2KHRStatus = switch (result) {
                .success => .success,
                .timeout => .timeout,
                .suboptimal_khr => .suboptimal_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_full_screen_exclusive_mode_lost_ext => return error.FullScreenExclusiveModeLostEXT,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCreateShadersEXT`
        pub fn createShadersEXT(self: @This(), create_infos: []const raw.ShaderCreateInfoEXT, shaders: []raw.ShaderEXT, allocator: ?*const raw.AllocationCallbacks) CreateShadersEXTError!CreateShadersEXTStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createShadersEXT", "vkCreateShadersEXT");
            const pfn = tbl(self.dispatch).createShadersEXT orelse return error.CommandNotLoaded;
            std.debug.assert(shaders.len == create_infos.len);
            const result = pfn(self.handle, @intCast(create_infos.len), create_infos.ptr, allocator, shaders.ptr);
            const status: CreateShadersEXTStatus = switch (result) {
                .success => .success,
                .incompatible_shader_binary_ext => .incompatible_shader_binary_ext,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkDestroyShaderEXT`
        pub inline fn destroyShaderEXT(self: @This(), shader: raw.ShaderEXT, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyShaderEXT", "vkDestroyShaderEXT");
            const pfn = tbl(self.dispatch).destroyShaderEXT.?;
            pfn(self.handle, shader, allocator);
        }

        /// `vkGetShaderBinaryDataEXT`
        pub fn getShaderBinaryDataEXT(self: @This(), shader: raw.ShaderEXT, data: []u8) GetShaderBinaryDataEXTError!GetShaderBinaryDataEXTResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderBinaryDataEXT", "vkGetShaderBinaryDataEXT");
            const pfn = tbl(self.dispatch).getShaderBinaryDataEXT orelse return error.CommandNotLoaded;
            var count: usize = @intCast(data.len);
            const result = pfn(self.handle, shader, &count, @ptrCast(data.ptr));
            const status: GetShaderBinaryDataEXTStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = data[0..count], .status = status };
        }

        /// `vkGetShaderBinaryDataEXT`
        pub fn getShaderBinaryDataEXTAlloc(self: @This(), gpa: Allocator, shader: raw.ShaderEXT) (GetShaderBinaryDataEXTError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderBinaryDataEXT", "vkGetShaderBinaryDataEXT");
            const pfn = tbl(self.dispatch).getShaderBinaryDataEXT orelse return error.CommandNotLoaded;
            while (true) {
                var count: usize = 0;
                switch (pfn(self.handle, shader, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(u8, count);
                errdefer gpa.free(buf);
                var n: usize = count;
                switch (pfn(self.handle, shader, &n, @ptrCast(buf.ptr))) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkCreatePipelineBinariesKHR`
        pub fn createPipelineBinariesKHR(self: @This(), create_info: *const raw.PipelineBinaryCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks) CreatePipelineBinariesKHRError!CreatePipelineBinariesKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createPipelineBinariesKHR", "vkCreatePipelineBinariesKHR");
            const pfn = tbl(self.dispatch).createPipelineBinariesKHR orelse return error.CommandNotLoaded;
            var out: raw.PipelineBinaryHandlesInfoKHR = undefined;
            out.s_type = .pipeline_binary_handles_info_khr;
            out.p_next = null;
            const result = pfn(self.handle, create_info, allocator, &out);
            const status: CreatePipelineBinariesKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .pipeline_binary_missing_khr => .pipeline_binary_missing_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = out, .status = status };
        }

        /// `vkCreatePipelineBinariesKHR`
        pub fn createPipelineBinariesKHRInto(self: @This(), create_info: *const raw.PipelineBinaryCreateInfoKHR, allocator: ?*const raw.AllocationCallbacks, out: *raw.PipelineBinaryHandlesInfoKHR) CreatePipelineBinariesKHRError!CreatePipelineBinariesKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createPipelineBinariesKHR", "vkCreatePipelineBinariesKHR");
            const pfn = tbl(self.dispatch).createPipelineBinariesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, create_info, allocator, out);
            switch (result) {
                .success => return .success,
                .incomplete => return .incomplete,
                .pipeline_binary_missing_khr => return .pipeline_binary_missing_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkDestroyPipelineBinaryKHR`
        pub inline fn destroyPipelineBinaryKHR(self: @This(), pipeline_binary: raw.PipelineBinaryKHR, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyPipelineBinaryKHR", "vkDestroyPipelineBinaryKHR");
            const pfn = tbl(self.dispatch).destroyPipelineBinaryKHR.?;
            pfn(self.handle, pipeline_binary, allocator);
        }

        /// `vkGetPipelineKeyKHR`
        pub fn getPipelineKeyKHR(self: @This(), pipeline_create_info: ?*const raw.PipelineCreateInfoKHR) GetPipelineKeyKHRError!raw.PipelineBinaryKeyKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineKeyKHR", "vkGetPipelineKeyKHR");
            const pfn = tbl(self.dispatch).getPipelineKeyKHR orelse return error.CommandNotLoaded;
            var out: raw.PipelineBinaryKeyKHR = undefined;
            out.s_type = .pipeline_binary_key_khr;
            out.p_next = null;
            const result = pfn(self.handle, pipeline_create_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetPipelineKeyKHR`
        pub fn getPipelineKeyKHRInto(self: @This(), pipeline_create_info: ?*const raw.PipelineCreateInfoKHR, out: *raw.PipelineBinaryKeyKHR) GetPipelineKeyKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineKeyKHR", "vkGetPipelineKeyKHR");
            const pfn = tbl(self.dispatch).getPipelineKeyKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, pipeline_create_info, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetPipelineBinaryDataKHR`
        pub fn getPipelineBinaryDataKHR(self: @This(), info: *const raw.PipelineBinaryDataInfoKHR, pipeline_binary_key: *raw.PipelineBinaryKeyKHR, pipeline_binary_data: []u8) GetPipelineBinaryDataKHRError![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineBinaryDataKHR", "vkGetPipelineBinaryDataKHR");
            const pfn = tbl(self.dispatch).getPipelineBinaryDataKHR orelse return error.CommandNotLoaded;
            var count: usize = @intCast(pipeline_binary_data.len);
            const result = pfn(self.handle, info, pipeline_binary_key, &count, @ptrCast(pipeline_binary_data.ptr));
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_not_enough_space_khr => return error.NotEnoughSpaceKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return pipeline_binary_data[0..count];
        }

        /// `vkGetPipelineBinaryDataKHR`
        pub fn getPipelineBinaryDataKHRAlloc(self: @This(), gpa: Allocator, info: *const raw.PipelineBinaryDataInfoKHR, pipeline_binary_key: *raw.PipelineBinaryKeyKHR) (GetPipelineBinaryDataKHRError || Allocator.Error)![]u8 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPipelineBinaryDataKHR", "vkGetPipelineBinaryDataKHR");
            const pfn = tbl(self.dispatch).getPipelineBinaryDataKHR orelse return error.CommandNotLoaded;
            var count: usize = 0;
            switch (pfn(self.handle, info, pipeline_binary_key, &count, null)) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_not_enough_space_khr => return error.NotEnoughSpaceKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            const buf = try gpa.alloc(u8, count);
            errdefer gpa.free(buf);
            var n: usize = count;
            switch (pfn(self.handle, info, pipeline_binary_key, &n, @ptrCast(buf.ptr))) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_not_enough_space_khr => return error.NotEnoughSpaceKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkReleaseCapturedPipelineDataKHR`
        pub fn releaseCapturedPipelineDataKHR(self: @This(), info: *const raw.ReleaseCapturedPipelineDataInfoKHR, allocator: ?*const raw.AllocationCallbacks) ReleaseCapturedPipelineDataKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "releaseCapturedPipelineDataKHR", "vkReleaseCapturedPipelineDataKHR");
            const pfn = tbl(self.dispatch).releaseCapturedPipelineDataKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info, allocator);
            switch (result) {
                .success => {},
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkGetFramebufferTilePropertiesQCOM`
        pub fn getFramebufferTilePropertiesQCOM(self: @This(), framebuffer: raw.Framebuffer, properties: []raw.TilePropertiesQCOM) GetFramebufferTilePropertiesQCOMError!GetFramebufferTilePropertiesQCOMResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getFramebufferTilePropertiesQCOM", "vkGetFramebufferTilePropertiesQCOM");
            const pfn = tbl(self.dispatch).getFramebufferTilePropertiesQCOM orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, framebuffer, &count, properties.ptr);
            const status: GetFramebufferTilePropertiesQCOMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetFramebufferTilePropertiesQCOM`
        pub fn getFramebufferTilePropertiesQCOMAlloc(self: @This(), gpa: Allocator, framebuffer: raw.Framebuffer) (GetFramebufferTilePropertiesQCOMError || Allocator.Error)![]raw.TilePropertiesQCOM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getFramebufferTilePropertiesQCOM", "vkGetFramebufferTilePropertiesQCOM");
            const pfn = tbl(self.dispatch).getFramebufferTilePropertiesQCOM orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, framebuffer, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.TilePropertiesQCOM, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, framebuffer, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetDynamicRenderingTilePropertiesQCOM`
        pub fn getDynamicRenderingTilePropertiesQCOM(self: @This(), rendering_info: *const raw.RenderingInfo) GetDynamicRenderingTilePropertiesQCOMError!raw.TilePropertiesQCOM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDynamicRenderingTilePropertiesQCOM", "vkGetDynamicRenderingTilePropertiesQCOM");
            const pfn = tbl(self.dispatch).getDynamicRenderingTilePropertiesQCOM orelse return error.CommandNotLoaded;
            var out: raw.TilePropertiesQCOM = undefined;
            out.s_type = .tile_properties_qcom;
            out.p_next = null;
            const result = pfn(self.handle, rendering_info, &out);
            switch (result) {
                .success => {},
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetDynamicRenderingTilePropertiesQCOM`
        pub fn getDynamicRenderingTilePropertiesQCOMInto(self: @This(), rendering_info: *const raw.RenderingInfo, out: *raw.TilePropertiesQCOM) GetDynamicRenderingTilePropertiesQCOMError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDynamicRenderingTilePropertiesQCOM", "vkGetDynamicRenderingTilePropertiesQCOM");
            const pfn = tbl(self.dispatch).getDynamicRenderingTilePropertiesQCOM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, rendering_info, out);
            switch (result) {
                .success => {},
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkReleaseSwapchainImagesKHR`
        pub fn releaseSwapchainImagesKHR(self: @This(), release_info: *const raw.ReleaseSwapchainImagesInfoKHR) ReleaseSwapchainImagesKHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "releaseSwapchainImagesKHR", "vkReleaseSwapchainImagesKHR");
            const pfn = tbl(self.dispatch).releaseSwapchainImagesKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, release_info);
            switch (result) {
                .success => {},
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkConvertCooperativeVectorMatrixNV`
        pub fn convertCooperativeVectorMatrixNV(self: @This(), info: *const raw.ConvertCooperativeVectorMatrixInfoNV) ConvertCooperativeVectorMatrixNVError!ConvertCooperativeVectorMatrixNVStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "convertCooperativeVectorMatrixNV", "vkConvertCooperativeVectorMatrixNV");
            const pfn = tbl(self.dispatch).convertCooperativeVectorMatrixNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, info);
            const status: ConvertCooperativeVectorMatrixNVStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkSetLatencySleepModeNV`
        pub fn setLatencySleepModeNV(self: @This(), swapchain: raw.SwapchainKHR, sleep_mode_info: *const raw.LatencySleepModeInfoNV) SetLatencySleepModeNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setLatencySleepModeNV", "vkSetLatencySleepModeNV");
            const pfn = tbl(self.dispatch).setLatencySleepModeNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain, sleep_mode_info);
            switch (result) {
                .success => {},
                .error_initialization_failed => return error.InitializationFailed,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkLatencySleepNV`
        pub fn latencySleepNV(self: @This(), swapchain: raw.SwapchainKHR, sleep_info: *const raw.LatencySleepInfoNV) LatencySleepNVError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "latencySleepNV", "vkLatencySleepNV");
            const pfn = tbl(self.dispatch).latencySleepNV orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, swapchain, sleep_info);
            switch (result) {
                .success => {},
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkSetLatencyMarkerNV`
        pub inline fn setLatencyMarkerNV(self: @This(), swapchain: raw.SwapchainKHR, latency_marker_info: *const raw.SetLatencyMarkerInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "setLatencyMarkerNV", "vkSetLatencyMarkerNV");
            const pfn = tbl(self.dispatch).setLatencyMarkerNV.?;
            pfn(self.handle, swapchain, latency_marker_info);
        }

        /// `vkGetLatencyTimingsNV`
        pub fn getLatencyTimingsNV(self: @This(), swapchain: raw.SwapchainKHR) raw.GetLatencyMarkerInfoNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getLatencyTimingsNV", "vkGetLatencyTimingsNV");
            const pfn = tbl(self.dispatch).getLatencyTimingsNV.?;
            var out: raw.GetLatencyMarkerInfoNV = undefined;
            out.s_type = .get_latency_marker_info_nv;
            out.p_next = null;
            pfn(self.handle, swapchain, &out);
            return out;
        }

        /// `vkGetLatencyTimingsNV`
        pub fn getLatencyTimingsNVInto(self: @This(), swapchain: raw.SwapchainKHR, out: *raw.GetLatencyMarkerInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getLatencyTimingsNV", "vkGetLatencyTimingsNV");
            const pfn = tbl(self.dispatch).getLatencyTimingsNV.?;
            pfn(self.handle, swapchain, out);
        }
        /// `vkCreateDataGraphPipelinesARM`
        pub fn createDataGraphPipelinesARM(self: @This(), deferred_operation: raw.DeferredOperationKHR, pipeline_cache: raw.PipelineCache, create_infos: []const raw.DataGraphPipelineCreateInfoARM, pipelines: []raw.Pipeline, allocator: ?*const raw.AllocationCallbacks) CreateDataGraphPipelinesARMError!CreateDataGraphPipelinesARMStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDataGraphPipelinesARM", "vkCreateDataGraphPipelinesARM");
            const pfn = tbl(self.dispatch).createDataGraphPipelinesARM orelse return error.CommandNotLoaded;
            std.debug.assert(pipelines.len == create_infos.len);
            const result = pfn(self.handle, deferred_operation, pipeline_cache, @intCast(create_infos.len), create_infos.ptr, allocator, pipelines.ptr);
            const status: CreateDataGraphPipelinesARMStatus = switch (result) {
                .success => .success,
                .pipeline_compile_required => .pipeline_compile_required,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkCreateDataGraphPipelineSessionARM`
        pub fn createDataGraphPipelineSessionARM(self: @This(), create_info: *const raw.DataGraphPipelineSessionCreateInfoARM, allocator: ?*const raw.AllocationCallbacks) CreateDataGraphPipelineSessionARMError!raw.DataGraphPipelineSessionARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createDataGraphPipelineSessionARM", "vkCreateDataGraphPipelineSessionARM");
            const pfn = tbl(self.dispatch).createDataGraphPipelineSessionARM orelse return error.CommandNotLoaded;
            var out: raw.DataGraphPipelineSessionARM = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetDataGraphPipelineSessionBindPointRequirementsARM`
        pub fn getDataGraphPipelineSessionBindPointRequirementsARM(self: @This(), info: *const raw.DataGraphPipelineSessionBindPointRequirementsInfoARM, bind_point_requirements: []raw.DataGraphPipelineSessionBindPointRequirementARM) GetDataGraphPipelineSessionBindPointRequirementsARMError!GetDataGraphPipelineSessionBindPointRequirementsARMResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDataGraphPipelineSessionBindPointRequirementsARM", "vkGetDataGraphPipelineSessionBindPointRequirementsARM");
            const pfn = tbl(self.dispatch).getDataGraphPipelineSessionBindPointRequirementsARM orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(bind_point_requirements.len);
            const result = pfn(self.handle, info, &count, bind_point_requirements.ptr);
            const status: GetDataGraphPipelineSessionBindPointRequirementsARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = bind_point_requirements[0..count], .status = status };
        }

        /// `vkGetDataGraphPipelineSessionBindPointRequirementsARM`
        pub fn getDataGraphPipelineSessionBindPointRequirementsARMAlloc(self: @This(), gpa: Allocator, info: *const raw.DataGraphPipelineSessionBindPointRequirementsInfoARM) (GetDataGraphPipelineSessionBindPointRequirementsARMError || Allocator.Error)![]raw.DataGraphPipelineSessionBindPointRequirementARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDataGraphPipelineSessionBindPointRequirementsARM", "vkGetDataGraphPipelineSessionBindPointRequirementsARM");
            const pfn = tbl(self.dispatch).getDataGraphPipelineSessionBindPointRequirementsARM orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DataGraphPipelineSessionBindPointRequirementARM, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetDataGraphPipelineSessionMemoryRequirementsARM`
        pub fn getDataGraphPipelineSessionMemoryRequirementsARM(self: @This(), info: *const raw.DataGraphPipelineSessionMemoryRequirementsInfoARM) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDataGraphPipelineSessionMemoryRequirementsARM", "vkGetDataGraphPipelineSessionMemoryRequirementsARM");
            const pfn = tbl(self.dispatch).getDataGraphPipelineSessionMemoryRequirementsARM.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetDataGraphPipelineSessionMemoryRequirementsARM`
        pub fn getDataGraphPipelineSessionMemoryRequirementsARMInto(self: @This(), info: *const raw.DataGraphPipelineSessionMemoryRequirementsInfoARM, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDataGraphPipelineSessionMemoryRequirementsARM", "vkGetDataGraphPipelineSessionMemoryRequirementsARM");
            const pfn = tbl(self.dispatch).getDataGraphPipelineSessionMemoryRequirementsARM.?;
            pfn(self.handle, info, out);
        }
        /// `vkBindDataGraphPipelineSessionMemoryARM`
        pub fn bindDataGraphPipelineSessionMemoryARM(self: @This(), bind_infos: []const raw.BindDataGraphPipelineSessionMemoryInfoARM) BindDataGraphPipelineSessionMemoryARMError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "bindDataGraphPipelineSessionMemoryARM", "vkBindDataGraphPipelineSessionMemoryARM");
            const pfn = tbl(self.dispatch).bindDataGraphPipelineSessionMemoryARM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_infos.len), bind_infos.ptr);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkDestroyDataGraphPipelineSessionARM`
        pub inline fn destroyDataGraphPipelineSessionARM(self: @This(), session: raw.DataGraphPipelineSessionARM, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyDataGraphPipelineSessionARM", "vkDestroyDataGraphPipelineSessionARM");
            const pfn = tbl(self.dispatch).destroyDataGraphPipelineSessionARM.?;
            pfn(self.handle, session, allocator);
        }

        /// `vkGetDataGraphPipelineAvailablePropertiesARM`
        pub fn getDataGraphPipelineAvailablePropertiesARM(self: @This(), pipeline_info: *const raw.DataGraphPipelineInfoARM, properties: []raw.DataGraphPipelinePropertyARM) GetDataGraphPipelineAvailablePropertiesARMError!GetDataGraphPipelineAvailablePropertiesARMResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDataGraphPipelineAvailablePropertiesARM", "vkGetDataGraphPipelineAvailablePropertiesARM");
            const pfn = tbl(self.dispatch).getDataGraphPipelineAvailablePropertiesARM orelse return error.CommandNotLoaded;
            var count: u32 = @intCast(properties.len);
            const result = pfn(self.handle, pipeline_info, &count, properties.ptr);
            const status: GetDataGraphPipelineAvailablePropertiesARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = properties[0..count], .status = status };
        }

        /// `vkGetDataGraphPipelineAvailablePropertiesARM`
        pub fn getDataGraphPipelineAvailablePropertiesARMAlloc(self: @This(), gpa: Allocator, pipeline_info: *const raw.DataGraphPipelineInfoARM) (GetDataGraphPipelineAvailablePropertiesARMError || Allocator.Error)![]raw.DataGraphPipelinePropertyARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDataGraphPipelineAvailablePropertiesARM", "vkGetDataGraphPipelineAvailablePropertiesARM");
            const pfn = tbl(self.dispatch).getDataGraphPipelineAvailablePropertiesARM orelse return error.CommandNotLoaded;
            while (true) {
                var count: u32 = 0;
                switch (pfn(self.handle, pipeline_info, &count, null)) {
                    .success => {},
                    .incomplete => {},
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                const buf = try gpa.alloc(raw.DataGraphPipelinePropertyARM, count);
                errdefer gpa.free(buf);
                var n: u32 = count;
                switch (pfn(self.handle, pipeline_info, &n, buf.ptr)) {
                    .success => {},
                    .incomplete => {
                        gpa.free(buf);
                        continue;
                    },
                    .error_out_of_host_memory => return error.OutOfHostMemory,
                    .error_out_of_device_memory => return error.OutOfDeviceMemory,
                    .error_unknown => return error.Unknown,
                    .error_validation_failed => return error.ValidationFailed,
                    else => return error.Unknown,
                }
                if (n == buf.len) return buf;
                return try gpa.realloc(buf, n);
            }
        }

        /// `vkGetDataGraphPipelinePropertiesARM`
        pub fn getDataGraphPipelinePropertiesARM(self: @This(), pipeline_info: *const raw.DataGraphPipelineInfoARM, properties: []raw.DataGraphPipelinePropertyQueryResultARM) GetDataGraphPipelinePropertiesARMError!GetDataGraphPipelinePropertiesARMStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDataGraphPipelinePropertiesARM", "vkGetDataGraphPipelinePropertiesARM");
            const pfn = tbl(self.dispatch).getDataGraphPipelinePropertiesARM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, pipeline_info, @intCast(properties.len), properties.ptr);
            const status: GetDataGraphPipelinePropertiesARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetScreenBufferPropertiesQNX`
        pub fn getScreenBufferPropertiesQNX(self: @This(), buffer: *const platform._screen_buffer) GetScreenBufferPropertiesQNXError!raw.ScreenBufferPropertiesQNX {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getScreenBufferPropertiesQNX", "vkGetScreenBufferPropertiesQNX");
            const pfn = tbl(self.dispatch).getScreenBufferPropertiesQNX orelse return error.CommandNotLoaded;
            var out: raw.ScreenBufferPropertiesQNX = undefined;
            out.s_type = .screen_buffer_properties_qnx;
            out.p_next = null;
            const result = pfn(self.handle, buffer, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetScreenBufferPropertiesQNX`
        pub fn getScreenBufferPropertiesQNXInto(self: @This(), buffer: *const platform._screen_buffer, out: *raw.ScreenBufferPropertiesQNX) GetScreenBufferPropertiesQNXError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getScreenBufferPropertiesQNX", "vkGetScreenBufferPropertiesQNX");
            const pfn = tbl(self.dispatch).getScreenBufferPropertiesQNX orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, buffer, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetCalibratedTimestampsKHR`
        pub fn getCalibratedTimestampsKHR(self: @This(), timestamp_infos: []const raw.CalibratedTimestampInfoKHR, timestamps: []u64) GetCalibratedTimestampsKHRError!u64 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getCalibratedTimestampsKHR", "vkGetCalibratedTimestampsKHR");
            const pfn = tbl(self.dispatch).getCalibratedTimestampsKHR orelse return error.CommandNotLoaded;
            std.debug.assert(timestamps.len == timestamp_infos.len);
            var out: u64 = undefined;
            const result = pfn(self.handle, @intCast(timestamp_infos.len), timestamp_infos.ptr, timestamps.ptr, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCreateExternalComputeQueueNV`
        pub fn createExternalComputeQueueNV(self: @This(), create_info: *const raw.ExternalComputeQueueCreateInfoNV, allocator: ?*const raw.AllocationCallbacks) CreateExternalComputeQueueNVError!raw.ExternalComputeQueueNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createExternalComputeQueueNV", "vkCreateExternalComputeQueueNV");
            const pfn = tbl(self.dispatch).createExternalComputeQueueNV orelse return error.CommandNotLoaded;
            var out: raw.ExternalComputeQueueNV = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_too_many_objects => return error.TooManyObjects,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyExternalComputeQueueNV`
        pub inline fn destroyExternalComputeQueueNV(self: @This(), external_queue: raw.ExternalComputeQueueNV, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyExternalComputeQueueNV", "vkDestroyExternalComputeQueueNV");
            const pfn = tbl(self.dispatch).destroyExternalComputeQueueNV.?;
            pfn(self.handle, external_queue, allocator);
        }

        /// `vkGetClusterAccelerationStructureBuildSizesNV`
        pub fn getClusterAccelerationStructureBuildSizesNV(self: @This(), info: *const raw.ClusterAccelerationStructureInputInfoNV) raw.AccelerationStructureBuildSizesInfoKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getClusterAccelerationStructureBuildSizesNV", "vkGetClusterAccelerationStructureBuildSizesNV");
            const pfn = tbl(self.dispatch).getClusterAccelerationStructureBuildSizesNV.?;
            var out: raw.AccelerationStructureBuildSizesInfoKHR = undefined;
            out.s_type = .acceleration_structure_build_sizes_info_khr;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetClusterAccelerationStructureBuildSizesNV`
        pub fn getClusterAccelerationStructureBuildSizesNVInto(self: @This(), info: *const raw.ClusterAccelerationStructureInputInfoNV, out: *raw.AccelerationStructureBuildSizesInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getClusterAccelerationStructureBuildSizesNV", "vkGetClusterAccelerationStructureBuildSizesNV");
            const pfn = tbl(self.dispatch).getClusterAccelerationStructureBuildSizesNV.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetPartitionedAccelerationStructuresBuildSizesNV`
        pub fn getPartitionedAccelerationStructuresBuildSizesNV(self: @This(), info: *const raw.PartitionedAccelerationStructureInstancesInputNV) raw.AccelerationStructureBuildSizesInfoKHR {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPartitionedAccelerationStructuresBuildSizesNV", "vkGetPartitionedAccelerationStructuresBuildSizesNV");
            const pfn = tbl(self.dispatch).getPartitionedAccelerationStructuresBuildSizesNV.?;
            var out: raw.AccelerationStructureBuildSizesInfoKHR = undefined;
            out.s_type = .acceleration_structure_build_sizes_info_khr;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetPartitionedAccelerationStructuresBuildSizesNV`
        pub fn getPartitionedAccelerationStructuresBuildSizesNVInto(self: @This(), info: *const raw.PartitionedAccelerationStructureInstancesInputNV, out: *raw.AccelerationStructureBuildSizesInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getPartitionedAccelerationStructuresBuildSizesNV", "vkGetPartitionedAccelerationStructuresBuildSizesNV");
            const pfn = tbl(self.dispatch).getPartitionedAccelerationStructuresBuildSizesNV.?;
            pfn(self.handle, info, out);
        }
        /// `vkGetGeneratedCommandsMemoryRequirementsEXT`
        pub fn getGeneratedCommandsMemoryRequirementsEXT(self: @This(), info: *const raw.GeneratedCommandsMemoryRequirementsInfoEXT) raw.MemoryRequirements2 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGeneratedCommandsMemoryRequirementsEXT", "vkGetGeneratedCommandsMemoryRequirementsEXT");
            const pfn = tbl(self.dispatch).getGeneratedCommandsMemoryRequirementsEXT.?;
            var out: raw.MemoryRequirements2 = undefined;
            out.s_type = .memory_requirements_2;
            out.p_next = null;
            pfn(self.handle, info, &out);
            return out;
        }

        /// `vkGetGeneratedCommandsMemoryRequirementsEXT`
        pub fn getGeneratedCommandsMemoryRequirementsEXTInto(self: @This(), info: *const raw.GeneratedCommandsMemoryRequirementsInfoEXT, out: *raw.MemoryRequirements2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getGeneratedCommandsMemoryRequirementsEXT", "vkGetGeneratedCommandsMemoryRequirementsEXT");
            const pfn = tbl(self.dispatch).getGeneratedCommandsMemoryRequirementsEXT.?;
            pfn(self.handle, info, out);
        }
        /// `vkCreateIndirectCommandsLayoutEXT`
        pub fn createIndirectCommandsLayoutEXT(self: @This(), create_info: *const raw.IndirectCommandsLayoutCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateIndirectCommandsLayoutEXTError!raw.IndirectCommandsLayoutEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createIndirectCommandsLayoutEXT", "vkCreateIndirectCommandsLayoutEXT");
            const pfn = tbl(self.dispatch).createIndirectCommandsLayoutEXT orelse return error.CommandNotLoaded;
            var out: raw.IndirectCommandsLayoutEXT = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyIndirectCommandsLayoutEXT`
        pub inline fn destroyIndirectCommandsLayoutEXT(self: @This(), indirect_commands_layout: raw.IndirectCommandsLayoutEXT, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyIndirectCommandsLayoutEXT", "vkDestroyIndirectCommandsLayoutEXT");
            const pfn = tbl(self.dispatch).destroyIndirectCommandsLayoutEXT.?;
            pfn(self.handle, indirect_commands_layout, allocator);
        }

        /// `vkCreateIndirectExecutionSetEXT`
        pub fn createIndirectExecutionSetEXT(self: @This(), create_info: *const raw.IndirectExecutionSetCreateInfoEXT, allocator: ?*const raw.AllocationCallbacks) CreateIndirectExecutionSetEXTError!raw.IndirectExecutionSetEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createIndirectExecutionSetEXT", "vkCreateIndirectExecutionSetEXT");
            const pfn = tbl(self.dispatch).createIndirectExecutionSetEXT orelse return error.CommandNotLoaded;
            var out: raw.IndirectExecutionSetEXT = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyIndirectExecutionSetEXT`
        pub inline fn destroyIndirectExecutionSetEXT(self: @This(), indirect_execution_set: raw.IndirectExecutionSetEXT, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyIndirectExecutionSetEXT", "vkDestroyIndirectExecutionSetEXT");
            const pfn = tbl(self.dispatch).destroyIndirectExecutionSetEXT.?;
            pfn(self.handle, indirect_execution_set, allocator);
        }

        /// `vkUpdateIndirectExecutionSetPipelineEXT`
        pub inline fn updateIndirectExecutionSetPipelineEXT(self: @This(), indirect_execution_set: raw.IndirectExecutionSetEXT, execution_set_writes: []const raw.WriteIndirectExecutionSetPipelineEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "updateIndirectExecutionSetPipelineEXT", "vkUpdateIndirectExecutionSetPipelineEXT");
            const pfn = tbl(self.dispatch).updateIndirectExecutionSetPipelineEXT.?;
            pfn(self.handle, indirect_execution_set, @intCast(execution_set_writes.len), execution_set_writes.ptr);
        }

        /// `vkUpdateIndirectExecutionSetShaderEXT`
        pub inline fn updateIndirectExecutionSetShaderEXT(self: @This(), indirect_execution_set: raw.IndirectExecutionSetEXT, execution_set_writes: []const raw.WriteIndirectExecutionSetShaderEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "updateIndirectExecutionSetShaderEXT", "vkUpdateIndirectExecutionSetShaderEXT");
            const pfn = tbl(self.dispatch).updateIndirectExecutionSetShaderEXT.?;
            pfn(self.handle, indirect_execution_set, @intCast(execution_set_writes.len), execution_set_writes.ptr);
        }

        /// `vkGetDeviceFaultReportsKHR`
        pub fn getDeviceFaultReportsKHR(self: @This(), timeout: u64, fault_counts: *u32, fault_info: ?[*]raw.DeviceFaultInfoKHR) GetDeviceFaultReportsKHRError!GetDeviceFaultReportsKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceFaultReportsKHR", "vkGetDeviceFaultReportsKHR");
            const pfn = tbl(self.dispatch).getDeviceFaultReportsKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, timeout, fault_counts, fault_info);
            const status: GetDeviceFaultReportsKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .timeout => .timeout,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkGetDeviceFaultDebugInfoKHR`
        pub fn getDeviceFaultDebugInfoKHR(self: @This()) GetDeviceFaultDebugInfoKHRError!GetDeviceFaultDebugInfoKHRResult {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceFaultDebugInfoKHR", "vkGetDeviceFaultDebugInfoKHR");
            const pfn = tbl(self.dispatch).getDeviceFaultDebugInfoKHR orelse return error.CommandNotLoaded;
            var out: raw.DeviceFaultDebugInfoKHR = undefined;
            out.s_type = .device_fault_debug_info_khr;
            out.p_next = null;
            const result = pfn(self.handle, &out);
            const status: GetDeviceFaultDebugInfoKHRStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_not_enough_space_khr => return error.NotEnoughSpaceKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return .{ .value = out, .status = status };
        }

        /// `vkGetDeviceFaultDebugInfoKHR`
        pub fn getDeviceFaultDebugInfoKHRInto(self: @This(), out: *raw.DeviceFaultDebugInfoKHR) GetDeviceFaultDebugInfoKHRError!GetDeviceFaultDebugInfoKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getDeviceFaultDebugInfoKHR", "vkGetDeviceFaultDebugInfoKHR");
            const pfn = tbl(self.dispatch).getDeviceFaultDebugInfoKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, out);
            switch (result) {
                .success => return .success,
                .incomplete => return .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_not_enough_space_khr => return error.NotEnoughSpaceKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkGetMemoryMetalHandleEXT`
        pub fn getMemoryMetalHandleEXT(self: @This(), get_metal_handle_info: *const raw.MemoryGetMetalHandleInfoEXT) GetMemoryMetalHandleEXTError!*anyopaque {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryMetalHandleEXT", "vkGetMemoryMetalHandleEXT");
            const pfn = tbl(self.dispatch).getMemoryMetalHandleEXT orelse return error.CommandNotLoaded;
            var out: *anyopaque = undefined;
            const result = pfn(self.handle, get_metal_handle_info, @ptrCast(&out));
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryMetalHandlePropertiesEXT`
        pub fn getMemoryMetalHandlePropertiesEXT(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, handle: *const anyopaque) GetMemoryMetalHandlePropertiesEXTError!raw.MemoryMetalHandlePropertiesEXT {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryMetalHandlePropertiesEXT", "vkGetMemoryMetalHandlePropertiesEXT");
            const pfn = tbl(self.dispatch).getMemoryMetalHandlePropertiesEXT orelse return error.CommandNotLoaded;
            var out: raw.MemoryMetalHandlePropertiesEXT = undefined;
            out.s_type = .memory_metal_handle_properties_ext;
            out.p_next = null;
            const result = pfn(self.handle, handle_type, handle, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkGetMemoryMetalHandlePropertiesEXT`
        pub fn getMemoryMetalHandlePropertiesEXTInto(self: @This(), handle_type: raw.ExternalMemoryHandleTypeFlagBits, handle: *const anyopaque, out: *raw.MemoryMetalHandlePropertiesEXT) GetMemoryMetalHandlePropertiesEXTError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getMemoryMetalHandlePropertiesEXT", "vkGetMemoryMetalHandlePropertiesEXT");
            const pfn = tbl(self.dispatch).getMemoryMetalHandlePropertiesEXT orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, handle_type, handle, out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_invalid_external_handle => return error.InvalidExternalHandle,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
        }
        /// `vkCreateShaderInstrumentationARM`
        pub fn createShaderInstrumentationARM(self: @This(), create_info: *const raw.ShaderInstrumentationCreateInfoARM, allocator: ?*const raw.AllocationCallbacks) CreateShaderInstrumentationARMError!raw.ShaderInstrumentationARM {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "createShaderInstrumentationARM", "vkCreateShaderInstrumentationARM");
            const pfn = tbl(self.dispatch).createShaderInstrumentationARM orelse return error.CommandNotLoaded;
            var out: raw.ShaderInstrumentationARM = undefined;
            const result = pfn(self.handle, create_info, allocator, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkDestroyShaderInstrumentationARM`
        pub inline fn destroyShaderInstrumentationARM(self: @This(), instrumentation: raw.ShaderInstrumentationARM, allocator: ?*const raw.AllocationCallbacks) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "destroyShaderInstrumentationARM", "vkDestroyShaderInstrumentationARM");
            const pfn = tbl(self.dispatch).destroyShaderInstrumentationARM.?;
            pfn(self.handle, instrumentation, allocator);
        }

        /// `vkGetShaderInstrumentationValuesARM`
        pub fn getShaderInstrumentationValuesARM(self: @This(), instrumentation: raw.ShaderInstrumentationARM, metric_block_count: *u32, metric_values: *anyopaque, flags: raw.ShaderInstrumentationValuesFlagsARM) GetShaderInstrumentationValuesARMError!GetShaderInstrumentationValuesARMStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getShaderInstrumentationValuesARM", "vkGetShaderInstrumentationValuesARM");
            const pfn = tbl(self.dispatch).getShaderInstrumentationValuesARM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, instrumentation, metric_block_count, metric_values, flags);
            const status: GetShaderInstrumentationValuesARMStatus = switch (result) {
                .success => .success,
                .incomplete => .incomplete,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkClearShaderInstrumentationMetricsARM`
        pub inline fn clearShaderInstrumentationMetricsARM(self: @This(), instrumentation: raw.ShaderInstrumentationARM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "clearShaderInstrumentationMetricsARM", "vkClearShaderInstrumentationMetricsARM");
            const pfn = tbl(self.dispatch).clearShaderInstrumentationMetricsARM.?;
            pfn(self.handle, instrumentation);
        }
    };
}

pub fn Queue(comptime cfg: Config) type {
    return struct {
        handle: raw.Queue,
        dispatch: *const features.DeviceDispatch(cfg),

        pub const Dispatch = features.DeviceDispatch(cfg);
        pub const config = cfg;

        pub fn init(handle: raw.Queue, dispatch: *const Dispatch) @This() {
            return .{ .handle = handle, .dispatch = dispatch };
        }

        pub inline fn deviceProxy(self: @This(), handle: raw.Device) Device(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn commandBufferProxy(self: @This(), handle: raw.CommandBuffer) CommandBuffer(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn externalComputeQueueNVProxy(self: @This(), handle: raw.ExternalComputeQueueNV) ExternalComputeQueueNV(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        /// `vkQueueSubmit`
        pub fn queueSubmit(self: @This(), submits: []const raw.SubmitInfo, fence: raw.Fence) QueueSubmitError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueSubmit", "vkQueueSubmit");
            const pfn = tbl(self.dispatch).queueSubmit orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(submits.len), submits.ptr, fence);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkQueueWaitIdle`
        pub fn queueWaitIdle(self: @This()) QueueWaitIdleError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueWaitIdle", "vkQueueWaitIdle");
            const pfn = tbl(self.dispatch).queueWaitIdle orelse return error.CommandNotLoaded;
            const result = pfn(self.handle);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkQueueBindSparse`
        pub fn queueBindSparse(self: @This(), bind_info: []const raw.BindSparseInfo, fence: raw.Fence) QueueBindSparseError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueBindSparse", "vkQueueBindSparse");
            const pfn = tbl(self.dispatch).queueBindSparse orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(bind_info.len), bind_info.ptr, fence);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkQueueSubmit2`
        pub fn queueSubmit2(self: @This(), submits: []const raw.SubmitInfo2, fence: raw.Fence) QueueSubmit2Error!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueSubmit2", "vkQueueSubmit2");
            const pfn = tbl(self.dispatch).queueSubmit2 orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(submits.len), submits.ptr, fence);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkQueuePresentKHR`
        pub fn queuePresentKHR(self: @This(), present_info: *const raw.PresentInfoKHR) QueuePresentKHRError!QueuePresentKHRStatus {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queuePresentKHR", "vkQueuePresentKHR");
            const pfn = tbl(self.dispatch).queuePresentKHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, present_info);
            const status: QueuePresentKHRStatus = switch (result) {
                .success => .success,
                .suboptimal_khr => .suboptimal_khr,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_out_of_date_khr => return error.OutOfDateKHR,
                .error_surface_lost_khr => return error.SurfaceLostKHR,
                .error_full_screen_exclusive_mode_lost_ext => return error.FullScreenExclusiveModeLostEXT,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                .error_present_timing_queue_full_ext => return error.PresentTimingQueueFullEXT,
                else => return error.Unknown,
            };
            return status;
        }

        /// `vkQueueBeginDebugUtilsLabelEXT`
        pub inline fn queueBeginDebugUtilsLabelEXT(self: @This(), label_info: *const raw.DebugUtilsLabelEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueBeginDebugUtilsLabelEXT", "vkQueueBeginDebugUtilsLabelEXT");
            const pfn = tbl(self.dispatch).queueBeginDebugUtilsLabelEXT.?;
            pfn(self.handle, label_info);
        }

        /// `vkQueueEndDebugUtilsLabelEXT`
        pub inline fn queueEndDebugUtilsLabelEXT(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueEndDebugUtilsLabelEXT", "vkQueueEndDebugUtilsLabelEXT");
            const pfn = tbl(self.dispatch).queueEndDebugUtilsLabelEXT.?;
            pfn(self.handle);
        }

        /// `vkQueueInsertDebugUtilsLabelEXT`
        pub inline fn queueInsertDebugUtilsLabelEXT(self: @This(), label_info: *const raw.DebugUtilsLabelEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueInsertDebugUtilsLabelEXT", "vkQueueInsertDebugUtilsLabelEXT");
            const pfn = tbl(self.dispatch).queueInsertDebugUtilsLabelEXT.?;
            pfn(self.handle, label_info);
        }

        /// `vkGetQueueCheckpointDataNV`
        pub fn getQueueCheckpointDataNV(self: @This(), checkpoint_data: []raw.CheckpointDataNV) []raw.CheckpointDataNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getQueueCheckpointDataNV", "vkGetQueueCheckpointDataNV");
            const pfn = tbl(self.dispatch).getQueueCheckpointDataNV.?;
            var count: u32 = @intCast(checkpoint_data.len);
            pfn(self.handle, &count, checkpoint_data.ptr);
            return checkpoint_data[0..count];
        }

        /// `vkGetQueueCheckpointDataNV`
        pub fn getQueueCheckpointDataNVAlloc(self: @This(), gpa: Allocator) Allocator.Error![]raw.CheckpointDataNV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getQueueCheckpointDataNV", "vkGetQueueCheckpointDataNV");
            const pfn = tbl(self.dispatch).getQueueCheckpointDataNV.?;
            var count: u32 = 0;
            pfn(self.handle, &count, null);
            const buf = try gpa.alloc(raw.CheckpointDataNV, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkGetQueueCheckpointData2NV`
        pub fn getQueueCheckpointData2NV(self: @This(), checkpoint_data: []raw.CheckpointData2NV) []raw.CheckpointData2NV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getQueueCheckpointData2NV", "vkGetQueueCheckpointData2NV");
            const pfn = tbl(self.dispatch).getQueueCheckpointData2NV.?;
            var count: u32 = @intCast(checkpoint_data.len);
            pfn(self.handle, &count, checkpoint_data.ptr);
            return checkpoint_data[0..count];
        }

        /// `vkGetQueueCheckpointData2NV`
        pub fn getQueueCheckpointData2NVAlloc(self: @This(), gpa: Allocator) Allocator.Error![]raw.CheckpointData2NV {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getQueueCheckpointData2NV", "vkGetQueueCheckpointData2NV");
            const pfn = tbl(self.dispatch).getQueueCheckpointData2NV.?;
            var count: u32 = 0;
            pfn(self.handle, &count, null);
            const buf = try gpa.alloc(raw.CheckpointData2NV, count);
            errdefer gpa.free(buf);
            var n: u32 = count;
            pfn(self.handle, &n, buf.ptr);
            if (n == buf.len) return buf;
            return try gpa.realloc(buf, n);
        }

        /// `vkQueueSetPerformanceConfigurationINTEL`
        pub fn queueSetPerformanceConfigurationINTEL(self: @This(), configuration: raw.PerformanceConfigurationINTEL) QueueSetPerformanceConfigurationINTELError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueSetPerformanceConfigurationINTEL", "vkQueueSetPerformanceConfigurationINTEL");
            const pfn = tbl(self.dispatch).queueSetPerformanceConfigurationINTEL orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, configuration);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkQueueSetPerfHintQCOM`
        pub fn queueSetPerfHintQCOM(self: @This(), perf_hint_info: *const raw.PerfHintInfoQCOM) QueueSetPerfHintQCOMError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueSetPerfHintQCOM", "vkQueueSetPerfHintQCOM");
            const pfn = tbl(self.dispatch).queueSetPerfHintQCOM orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, perf_hint_info);
            switch (result) {
                .success => {},
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkQueueNotifyOutOfBandLegacyNV`
        pub inline fn queueNotifyOutOfBandLegacyNV(self: @This(), queue_type: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueNotifyOutOfBandLegacyNV", "vkQueueNotifyOutOfBandLegacyNV");
            const pfn = tbl(self.dispatch).queueNotifyOutOfBandLegacyNV.?;
            pfn(self.handle, queue_type);
        }

        /// `vkQueueSubmit2KHR`
        pub fn queueSubmit2KHR(self: @This(), submits: []const raw.SubmitInfo2, fence: raw.Fence) QueueSubmit2KHRError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueSubmit2KHR", "vkQueueSubmit2KHR");
            const pfn = tbl(self.dispatch).queueSubmit2KHR orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, @intCast(submits.len), submits.ptr, fence);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_device_lost => return error.DeviceLost,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkQueueNotifyOutOfBandNV`
        pub inline fn queueNotifyOutOfBandNV(self: @This(), queue_type_info: *const raw.OutOfBandQueueTypeInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "queueNotifyOutOfBandNV", "vkQueueNotifyOutOfBandNV");
            const pfn = tbl(self.dispatch).queueNotifyOutOfBandNV.?;
            pfn(self.handle, queue_type_info);
        }
    };
}

pub fn CommandBuffer(comptime cfg: Config) type {
    return struct {
        handle: raw.CommandBuffer,
        dispatch: *const features.DeviceDispatch(cfg),

        pub const Dispatch = features.DeviceDispatch(cfg);
        pub const config = cfg;

        pub fn init(handle: raw.CommandBuffer, dispatch: *const Dispatch) @This() {
            return .{ .handle = handle, .dispatch = dispatch };
        }

        pub inline fn deviceProxy(self: @This(), handle: raw.Device) Device(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn queueProxy(self: @This(), handle: raw.Queue) Queue(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn externalComputeQueueNVProxy(self: @This(), handle: raw.ExternalComputeQueueNV) ExternalComputeQueueNV(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        /// `vkBeginCommandBuffer`
        pub fn beginCommandBuffer(self: @This(), begin_info: *const raw.CommandBufferBeginInfo) BeginCommandBufferError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "beginCommandBuffer", "vkBeginCommandBuffer");
            const pfn = tbl(self.dispatch).beginCommandBuffer orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, begin_info);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkEndCommandBuffer`
        pub fn endCommandBuffer(self: @This()) EndCommandBufferError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "endCommandBuffer", "vkEndCommandBuffer");
            const pfn = tbl(self.dispatch).endCommandBuffer orelse return error.CommandNotLoaded;
            const result = pfn(self.handle);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_invalid_video_std_parameters_khr => return error.InvalidVideoStdParametersKHR,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkResetCommandBuffer`
        pub fn resetCommandBuffer(self: @This(), flags: raw.CommandBufferResetFlags) ResetCommandBufferError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "resetCommandBuffer", "vkResetCommandBuffer");
            const pfn = tbl(self.dispatch).resetCommandBuffer orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, flags);
            switch (result) {
                .success => {},
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCmdCopyBuffer`
        pub inline fn cmdCopyBuffer(self: @This(), src_buffer: raw.Buffer, dst_buffer: raw.Buffer, regions: []const raw.BufferCopy) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyBuffer", "vkCmdCopyBuffer");
            const pfn = tbl(self.dispatch).cmdCopyBuffer.?;
            pfn(self.handle, src_buffer, dst_buffer, @intCast(regions.len), regions.ptr);
        }

        /// `vkCmdCopyImage`
        pub inline fn cmdCopyImage(self: @This(), src_image: raw.Image, src_image_layout: raw.ImageLayout, dst_image: raw.Image, dst_image_layout: raw.ImageLayout, regions: []const raw.ImageCopy) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyImage", "vkCmdCopyImage");
            const pfn = tbl(self.dispatch).cmdCopyImage.?;
            pfn(self.handle, src_image, src_image_layout, dst_image, dst_image_layout, @intCast(regions.len), regions.ptr);
        }

        /// `vkCmdCopyBufferToImage`
        pub inline fn cmdCopyBufferToImage(self: @This(), src_buffer: raw.Buffer, dst_image: raw.Image, dst_image_layout: raw.ImageLayout, regions: []const raw.BufferImageCopy) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyBufferToImage", "vkCmdCopyBufferToImage");
            const pfn = tbl(self.dispatch).cmdCopyBufferToImage.?;
            pfn(self.handle, src_buffer, dst_image, dst_image_layout, @intCast(regions.len), regions.ptr);
        }

        /// `vkCmdCopyImageToBuffer`
        pub inline fn cmdCopyImageToBuffer(self: @This(), src_image: raw.Image, src_image_layout: raw.ImageLayout, dst_buffer: raw.Buffer, regions: []const raw.BufferImageCopy) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyImageToBuffer", "vkCmdCopyImageToBuffer");
            const pfn = tbl(self.dispatch).cmdCopyImageToBuffer.?;
            pfn(self.handle, src_image, src_image_layout, dst_buffer, @intCast(regions.len), regions.ptr);
        }

        /// `vkCmdUpdateBuffer`
        pub inline fn cmdUpdateBuffer(self: @This(), dst_buffer: raw.Buffer, dst_offset: raw.DeviceSize, data: []const u8) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdUpdateBuffer", "vkCmdUpdateBuffer");
            const pfn = tbl(self.dispatch).cmdUpdateBuffer.?;
            pfn(self.handle, dst_buffer, dst_offset, @intCast(data.len), @ptrCast(data.ptr));
        }

        /// `vkCmdFillBuffer`
        pub inline fn cmdFillBuffer(self: @This(), dst_buffer: raw.Buffer, dst_offset: raw.DeviceSize, size: raw.DeviceSize, data: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdFillBuffer", "vkCmdFillBuffer");
            const pfn = tbl(self.dispatch).cmdFillBuffer.?;
            pfn(self.handle, dst_buffer, dst_offset, size, data);
        }

        /// `vkCmdPipelineBarrier`
        pub inline fn cmdPipelineBarrier(self: @This(), src_stage_mask: raw.PipelineStageFlags, dst_stage_mask: raw.PipelineStageFlags, dependency_flags: raw.DependencyFlags, memory_barriers: []const raw.MemoryBarrier, buffer_memory_barriers: []const raw.BufferMemoryBarrier, image_memory_barriers: []const raw.ImageMemoryBarrier) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPipelineBarrier", "vkCmdPipelineBarrier");
            const pfn = tbl(self.dispatch).cmdPipelineBarrier.?;
            pfn(self.handle, src_stage_mask, dst_stage_mask, dependency_flags, @intCast(memory_barriers.len), memory_barriers.ptr, @intCast(buffer_memory_barriers.len), buffer_memory_barriers.ptr, @intCast(image_memory_barriers.len), image_memory_barriers.ptr);
        }

        /// `vkCmdBeginQuery`
        pub inline fn cmdBeginQuery(self: @This(), query_pool: raw.QueryPool, query: u32, flags: raw.QueryControlFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginQuery", "vkCmdBeginQuery");
            const pfn = tbl(self.dispatch).cmdBeginQuery.?;
            pfn(self.handle, query_pool, query, flags);
        }

        /// `vkCmdEndQuery`
        pub inline fn cmdEndQuery(self: @This(), query_pool: raw.QueryPool, query: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndQuery", "vkCmdEndQuery");
            const pfn = tbl(self.dispatch).cmdEndQuery.?;
            pfn(self.handle, query_pool, query);
        }

        /// `vkCmdResetQueryPool`
        pub inline fn cmdResetQueryPool(self: @This(), query_pool: raw.QueryPool, first_query: u32, query_count: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdResetQueryPool", "vkCmdResetQueryPool");
            const pfn = tbl(self.dispatch).cmdResetQueryPool.?;
            pfn(self.handle, query_pool, first_query, query_count);
        }

        /// `vkCmdWriteTimestamp`
        pub inline fn cmdWriteTimestamp(self: @This(), pipeline_stage: raw.PipelineStageFlagBits, query_pool: raw.QueryPool, query: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteTimestamp", "vkCmdWriteTimestamp");
            const pfn = tbl(self.dispatch).cmdWriteTimestamp.?;
            pfn(self.handle, pipeline_stage, query_pool, query);
        }

        /// `vkCmdCopyQueryPoolResults`
        pub inline fn cmdCopyQueryPoolResults(self: @This(), query_pool: raw.QueryPool, first_query: u32, query_count: u32, dst_buffer: raw.Buffer, dst_offset: raw.DeviceSize, stride: raw.DeviceSize, flags: raw.QueryResultFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyQueryPoolResults", "vkCmdCopyQueryPoolResults");
            const pfn = tbl(self.dispatch).cmdCopyQueryPoolResults.?;
            pfn(self.handle, query_pool, first_query, query_count, dst_buffer, dst_offset, stride, flags);
        }

        /// `vkCmdExecuteCommands`
        pub inline fn cmdExecuteCommands(self: @This(), command_buffers: []const raw.CommandBuffer) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdExecuteCommands", "vkCmdExecuteCommands");
            const pfn = tbl(self.dispatch).cmdExecuteCommands.?;
            pfn(self.handle, @intCast(command_buffers.len), command_buffers.ptr);
        }

        /// `vkCmdBindPipeline`
        pub inline fn cmdBindPipeline(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, pipeline: raw.Pipeline) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindPipeline", "vkCmdBindPipeline");
            const pfn = tbl(self.dispatch).cmdBindPipeline.?;
            pfn(self.handle, pipeline_bind_point, pipeline);
        }

        /// `vkCmdBindDescriptorSets`
        pub inline fn cmdBindDescriptorSets(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, layout: raw.PipelineLayout, first_set: u32, descriptor_sets: []const raw.DescriptorSet, dynamic_offsets: []const u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindDescriptorSets", "vkCmdBindDescriptorSets");
            const pfn = tbl(self.dispatch).cmdBindDescriptorSets.?;
            pfn(self.handle, pipeline_bind_point, layout, first_set, @intCast(descriptor_sets.len), descriptor_sets.ptr, @intCast(dynamic_offsets.len), dynamic_offsets.ptr);
        }

        /// `vkCmdClearColorImage`
        pub inline fn cmdClearColorImage(self: @This(), image: raw.Image, image_layout: raw.ImageLayout, color: ?*const raw.ClearColorValue, ranges: []const raw.ImageSubresourceRange) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdClearColorImage", "vkCmdClearColorImage");
            const pfn = tbl(self.dispatch).cmdClearColorImage.?;
            pfn(self.handle, image, image_layout, color, @intCast(ranges.len), ranges.ptr);
        }

        /// `vkCmdDispatch`
        pub inline fn cmdDispatch(self: @This(), group_count_x: u32, group_count_y: u32, group_count_z: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatch", "vkCmdDispatch");
            const pfn = tbl(self.dispatch).cmdDispatch.?;
            pfn(self.handle, group_count_x, group_count_y, group_count_z);
        }

        /// `vkCmdDispatchIndirect`
        pub inline fn cmdDispatchIndirect(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchIndirect", "vkCmdDispatchIndirect");
            const pfn = tbl(self.dispatch).cmdDispatchIndirect.?;
            pfn(self.handle, buffer, offset);
        }

        /// `vkCmdSetEvent`
        pub inline fn cmdSetEvent(self: @This(), event: raw.Event, stage_mask: raw.PipelineStageFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetEvent", "vkCmdSetEvent");
            const pfn = tbl(self.dispatch).cmdSetEvent.?;
            pfn(self.handle, event, stage_mask);
        }

        /// `vkCmdResetEvent`
        pub inline fn cmdResetEvent(self: @This(), event: raw.Event, stage_mask: raw.PipelineStageFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdResetEvent", "vkCmdResetEvent");
            const pfn = tbl(self.dispatch).cmdResetEvent.?;
            pfn(self.handle, event, stage_mask);
        }

        /// `vkCmdWaitEvents`
        pub inline fn cmdWaitEvents(self: @This(), events: []const raw.Event, src_stage_mask: raw.PipelineStageFlags, dst_stage_mask: raw.PipelineStageFlags, memory_barriers: []const raw.MemoryBarrier, buffer_memory_barriers: []const raw.BufferMemoryBarrier, image_memory_barriers: []const raw.ImageMemoryBarrier) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWaitEvents", "vkCmdWaitEvents");
            const pfn = tbl(self.dispatch).cmdWaitEvents.?;
            pfn(self.handle, @intCast(events.len), events.ptr, src_stage_mask, dst_stage_mask, @intCast(memory_barriers.len), memory_barriers.ptr, @intCast(buffer_memory_barriers.len), buffer_memory_barriers.ptr, @intCast(image_memory_barriers.len), image_memory_barriers.ptr);
        }

        /// `vkCmdPushConstants`
        pub inline fn cmdPushConstants(self: @This(), layout: raw.PipelineLayout, stage_flags: raw.ShaderStageFlags, offset: u32, values: []const u8) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushConstants", "vkCmdPushConstants");
            const pfn = tbl(self.dispatch).cmdPushConstants.?;
            pfn(self.handle, layout, stage_flags, offset, @intCast(values.len), @ptrCast(values.ptr));
        }

        /// `vkCmdSetViewport`
        pub inline fn cmdSetViewport(self: @This(), first_viewport: u32, viewports: []const raw.Viewport) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetViewport", "vkCmdSetViewport");
            const pfn = tbl(self.dispatch).cmdSetViewport.?;
            pfn(self.handle, first_viewport, @intCast(viewports.len), viewports.ptr);
        }

        /// `vkCmdSetScissor`
        pub inline fn cmdSetScissor(self: @This(), first_scissor: u32, scissors: []const raw.Rect2D) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetScissor", "vkCmdSetScissor");
            const pfn = tbl(self.dispatch).cmdSetScissor.?;
            pfn(self.handle, first_scissor, @intCast(scissors.len), scissors.ptr);
        }

        /// `vkCmdSetLineWidth`
        pub inline fn cmdSetLineWidth(self: @This(), line_width: f32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLineWidth", "vkCmdSetLineWidth");
            const pfn = tbl(self.dispatch).cmdSetLineWidth.?;
            pfn(self.handle, line_width);
        }

        /// `vkCmdSetDepthBias`
        pub inline fn cmdSetDepthBias(self: @This(), depth_bias_constant_factor: f32, depth_bias_clamp: f32, depth_bias_slope_factor: f32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthBias", "vkCmdSetDepthBias");
            const pfn = tbl(self.dispatch).cmdSetDepthBias.?;
            pfn(self.handle, depth_bias_constant_factor, depth_bias_clamp, depth_bias_slope_factor);
        }

        /// `vkCmdSetBlendConstants`
        pub inline fn cmdSetBlendConstants(self: @This(), blend_constants: [4]f32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetBlendConstants", "vkCmdSetBlendConstants");
            const pfn = tbl(self.dispatch).cmdSetBlendConstants.?;
            pfn(self.handle, blend_constants);
        }

        /// `vkCmdSetDepthBounds`
        pub inline fn cmdSetDepthBounds(self: @This(), min_depth_bounds: f32, max_depth_bounds: f32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthBounds", "vkCmdSetDepthBounds");
            const pfn = tbl(self.dispatch).cmdSetDepthBounds.?;
            pfn(self.handle, min_depth_bounds, max_depth_bounds);
        }

        /// `vkCmdSetStencilCompareMask`
        pub inline fn cmdSetStencilCompareMask(self: @This(), face_mask: raw.StencilFaceFlags, compare_mask: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetStencilCompareMask", "vkCmdSetStencilCompareMask");
            const pfn = tbl(self.dispatch).cmdSetStencilCompareMask.?;
            pfn(self.handle, face_mask, compare_mask);
        }

        /// `vkCmdSetStencilWriteMask`
        pub inline fn cmdSetStencilWriteMask(self: @This(), face_mask: raw.StencilFaceFlags, write_mask: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetStencilWriteMask", "vkCmdSetStencilWriteMask");
            const pfn = tbl(self.dispatch).cmdSetStencilWriteMask.?;
            pfn(self.handle, face_mask, write_mask);
        }

        /// `vkCmdSetStencilReference`
        pub inline fn cmdSetStencilReference(self: @This(), face_mask: raw.StencilFaceFlags, reference: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetStencilReference", "vkCmdSetStencilReference");
            const pfn = tbl(self.dispatch).cmdSetStencilReference.?;
            pfn(self.handle, face_mask, reference);
        }

        /// `vkCmdBindIndexBuffer`
        pub inline fn cmdBindIndexBuffer(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, index_type: raw.IndexType) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindIndexBuffer", "vkCmdBindIndexBuffer");
            const pfn = tbl(self.dispatch).cmdBindIndexBuffer.?;
            pfn(self.handle, buffer, offset, index_type);
        }

        /// `vkCmdBindVertexBuffers`
        pub fn cmdBindVertexBuffers(self: @This(), first_binding: u32, buffers: []const raw.Buffer, offsets: []const raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindVertexBuffers", "vkCmdBindVertexBuffers");
            const pfn = tbl(self.dispatch).cmdBindVertexBuffers.?;
            std.debug.assert(offsets.len == buffers.len);
            pfn(self.handle, first_binding, @intCast(buffers.len), buffers.ptr, offsets.ptr);
        }

        /// `vkCmdDraw`
        pub inline fn cmdDraw(self: @This(), vertex_count: u32, instance_count: u32, first_vertex: u32, first_instance: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDraw", "vkCmdDraw");
            const pfn = tbl(self.dispatch).cmdDraw.?;
            pfn(self.handle, vertex_count, instance_count, first_vertex, first_instance);
        }

        /// `vkCmdDrawIndexed`
        pub inline fn cmdDrawIndexed(self: @This(), index_count: u32, instance_count: u32, first_index: u32, vertex_offset: i32, first_instance: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndexed", "vkCmdDrawIndexed");
            const pfn = tbl(self.dispatch).cmdDrawIndexed.?;
            pfn(self.handle, index_count, instance_count, first_index, vertex_offset, first_instance);
        }

        /// `vkCmdDrawIndirect`
        pub inline fn cmdDrawIndirect(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirect", "vkCmdDrawIndirect");
            const pfn = tbl(self.dispatch).cmdDrawIndirect.?;
            pfn(self.handle, buffer, offset, draw_count, stride);
        }

        /// `vkCmdDrawIndexedIndirect`
        pub inline fn cmdDrawIndexedIndirect(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndexedIndirect", "vkCmdDrawIndexedIndirect");
            const pfn = tbl(self.dispatch).cmdDrawIndexedIndirect.?;
            pfn(self.handle, buffer, offset, draw_count, stride);
        }

        /// `vkCmdBlitImage`
        pub inline fn cmdBlitImage(self: @This(), src_image: raw.Image, src_image_layout: raw.ImageLayout, dst_image: raw.Image, dst_image_layout: raw.ImageLayout, regions: []const raw.ImageBlit, filter: raw.Filter) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBlitImage", "vkCmdBlitImage");
            const pfn = tbl(self.dispatch).cmdBlitImage.?;
            pfn(self.handle, src_image, src_image_layout, dst_image, dst_image_layout, @intCast(regions.len), regions.ptr, filter);
        }

        /// `vkCmdClearDepthStencilImage`
        pub inline fn cmdClearDepthStencilImage(self: @This(), image: raw.Image, image_layout: raw.ImageLayout, depth_stencil: *const raw.ClearDepthStencilValue, ranges: []const raw.ImageSubresourceRange) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdClearDepthStencilImage", "vkCmdClearDepthStencilImage");
            const pfn = tbl(self.dispatch).cmdClearDepthStencilImage.?;
            pfn(self.handle, image, image_layout, depth_stencil, @intCast(ranges.len), ranges.ptr);
        }

        /// `vkCmdClearAttachments`
        pub inline fn cmdClearAttachments(self: @This(), attachments: []const raw.ClearAttachment, rects: []const raw.ClearRect) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdClearAttachments", "vkCmdClearAttachments");
            const pfn = tbl(self.dispatch).cmdClearAttachments.?;
            pfn(self.handle, @intCast(attachments.len), attachments.ptr, @intCast(rects.len), rects.ptr);
        }

        /// `vkCmdResolveImage`
        pub inline fn cmdResolveImage(self: @This(), src_image: raw.Image, src_image_layout: raw.ImageLayout, dst_image: raw.Image, dst_image_layout: raw.ImageLayout, regions: []const raw.ImageResolve) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdResolveImage", "vkCmdResolveImage");
            const pfn = tbl(self.dispatch).cmdResolveImage.?;
            pfn(self.handle, src_image, src_image_layout, dst_image, dst_image_layout, @intCast(regions.len), regions.ptr);
        }

        /// `vkCmdBeginRenderPass`
        pub inline fn cmdBeginRenderPass(self: @This(), render_pass_begin: *const raw.RenderPassBeginInfo, contents: raw.SubpassContents) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginRenderPass", "vkCmdBeginRenderPass");
            const pfn = tbl(self.dispatch).cmdBeginRenderPass.?;
            pfn(self.handle, render_pass_begin, contents);
        }

        /// `vkCmdNextSubpass`
        pub inline fn cmdNextSubpass(self: @This(), contents: raw.SubpassContents) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdNextSubpass", "vkCmdNextSubpass");
            const pfn = tbl(self.dispatch).cmdNextSubpass.?;
            pfn(self.handle, contents);
        }

        /// `vkCmdEndRenderPass`
        pub inline fn cmdEndRenderPass(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndRenderPass", "vkCmdEndRenderPass");
            const pfn = tbl(self.dispatch).cmdEndRenderPass.?;
            pfn(self.handle);
        }

        /// `vkCmdSetDeviceMask`
        pub inline fn cmdSetDeviceMask(self: @This(), device_mask: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDeviceMask", "vkCmdSetDeviceMask");
            const pfn = tbl(self.dispatch).cmdSetDeviceMask.?;
            pfn(self.handle, device_mask);
        }

        /// `vkCmdDispatchBase`
        pub inline fn cmdDispatchBase(self: @This(), base_group_x: u32, base_group_y: u32, base_group_z: u32, group_count_x: u32, group_count_y: u32, group_count_z: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchBase", "vkCmdDispatchBase");
            const pfn = tbl(self.dispatch).cmdDispatchBase.?;
            pfn(self.handle, base_group_x, base_group_y, base_group_z, group_count_x, group_count_y, group_count_z);
        }

        /// `vkCmdDrawIndirectCount`
        pub inline fn cmdDrawIndirectCount(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirectCount", "vkCmdDrawIndirectCount");
            const pfn = tbl(self.dispatch).cmdDrawIndirectCount.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdDrawIndexedIndirectCount`
        pub inline fn cmdDrawIndexedIndirectCount(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndexedIndirectCount", "vkCmdDrawIndexedIndirectCount");
            const pfn = tbl(self.dispatch).cmdDrawIndexedIndirectCount.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdBeginRenderPass2`
        pub inline fn cmdBeginRenderPass2(self: @This(), render_pass_begin: *const raw.RenderPassBeginInfo, subpass_begin_info: *const raw.SubpassBeginInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginRenderPass2", "vkCmdBeginRenderPass2");
            const pfn = tbl(self.dispatch).cmdBeginRenderPass2.?;
            pfn(self.handle, render_pass_begin, subpass_begin_info);
        }

        /// `vkCmdNextSubpass2`
        pub inline fn cmdNextSubpass2(self: @This(), subpass_begin_info: *const raw.SubpassBeginInfo, subpass_end_info: *const raw.SubpassEndInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdNextSubpass2", "vkCmdNextSubpass2");
            const pfn = tbl(self.dispatch).cmdNextSubpass2.?;
            pfn(self.handle, subpass_begin_info, subpass_end_info);
        }

        /// `vkCmdEndRenderPass2`
        pub inline fn cmdEndRenderPass2(self: @This(), subpass_end_info: *const raw.SubpassEndInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndRenderPass2", "vkCmdEndRenderPass2");
            const pfn = tbl(self.dispatch).cmdEndRenderPass2.?;
            pfn(self.handle, subpass_end_info);
        }

        /// `vkCmdPipelineBarrier2`
        pub inline fn cmdPipelineBarrier2(self: @This(), dependency_info: *const raw.DependencyInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPipelineBarrier2", "vkCmdPipelineBarrier2");
            const pfn = tbl(self.dispatch).cmdPipelineBarrier2.?;
            pfn(self.handle, dependency_info);
        }

        /// `vkCmdWriteTimestamp2`
        pub inline fn cmdWriteTimestamp2(self: @This(), stage: raw.PipelineStageFlags2, query_pool: raw.QueryPool, query: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteTimestamp2", "vkCmdWriteTimestamp2");
            const pfn = tbl(self.dispatch).cmdWriteTimestamp2.?;
            pfn(self.handle, stage, query_pool, query);
        }

        /// `vkCmdCopyBuffer2`
        pub inline fn cmdCopyBuffer2(self: @This(), copy_buffer_info: *const raw.CopyBufferInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyBuffer2", "vkCmdCopyBuffer2");
            const pfn = tbl(self.dispatch).cmdCopyBuffer2.?;
            pfn(self.handle, copy_buffer_info);
        }

        /// `vkCmdCopyImage2`
        pub inline fn cmdCopyImage2(self: @This(), copy_image_info: *const raw.CopyImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyImage2", "vkCmdCopyImage2");
            const pfn = tbl(self.dispatch).cmdCopyImage2.?;
            pfn(self.handle, copy_image_info);
        }

        /// `vkCmdCopyBufferToImage2`
        pub inline fn cmdCopyBufferToImage2(self: @This(), copy_buffer_to_image_info: *const raw.CopyBufferToImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyBufferToImage2", "vkCmdCopyBufferToImage2");
            const pfn = tbl(self.dispatch).cmdCopyBufferToImage2.?;
            pfn(self.handle, copy_buffer_to_image_info);
        }

        /// `vkCmdCopyImageToBuffer2`
        pub inline fn cmdCopyImageToBuffer2(self: @This(), copy_image_to_buffer_info: *const raw.CopyImageToBufferInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyImageToBuffer2", "vkCmdCopyImageToBuffer2");
            const pfn = tbl(self.dispatch).cmdCopyImageToBuffer2.?;
            pfn(self.handle, copy_image_to_buffer_info);
        }

        /// `vkCmdSetEvent2`
        pub inline fn cmdSetEvent2(self: @This(), event: raw.Event, dependency_info: *const raw.DependencyInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetEvent2", "vkCmdSetEvent2");
            const pfn = tbl(self.dispatch).cmdSetEvent2.?;
            pfn(self.handle, event, dependency_info);
        }

        /// `vkCmdResetEvent2`
        pub inline fn cmdResetEvent2(self: @This(), event: raw.Event, stage_mask: raw.PipelineStageFlags2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdResetEvent2", "vkCmdResetEvent2");
            const pfn = tbl(self.dispatch).cmdResetEvent2.?;
            pfn(self.handle, event, stage_mask);
        }

        /// `vkCmdWaitEvents2`
        pub fn cmdWaitEvents2(self: @This(), events: []const raw.Event, dependency_infos: []const raw.DependencyInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWaitEvents2", "vkCmdWaitEvents2");
            const pfn = tbl(self.dispatch).cmdWaitEvents2.?;
            std.debug.assert(dependency_infos.len == events.len);
            pfn(self.handle, @intCast(events.len), events.ptr, dependency_infos.ptr);
        }

        /// `vkCmdBlitImage2`
        pub inline fn cmdBlitImage2(self: @This(), blit_image_info: *const raw.BlitImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBlitImage2", "vkCmdBlitImage2");
            const pfn = tbl(self.dispatch).cmdBlitImage2.?;
            pfn(self.handle, blit_image_info);
        }

        /// `vkCmdResolveImage2`
        pub inline fn cmdResolveImage2(self: @This(), resolve_image_info: *const raw.ResolveImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdResolveImage2", "vkCmdResolveImage2");
            const pfn = tbl(self.dispatch).cmdResolveImage2.?;
            pfn(self.handle, resolve_image_info);
        }

        /// `vkCmdBeginRendering`
        pub inline fn cmdBeginRendering(self: @This(), rendering_info: *const raw.RenderingInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginRendering", "vkCmdBeginRendering");
            const pfn = tbl(self.dispatch).cmdBeginRendering.?;
            pfn(self.handle, rendering_info);
        }

        /// `vkCmdEndRendering`
        pub inline fn cmdEndRendering(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndRendering", "vkCmdEndRendering");
            const pfn = tbl(self.dispatch).cmdEndRendering.?;
            pfn(self.handle);
        }

        /// `vkCmdSetCullMode`
        pub inline fn cmdSetCullMode(self: @This(), cull_mode: raw.CullModeFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCullMode", "vkCmdSetCullMode");
            const pfn = tbl(self.dispatch).cmdSetCullMode.?;
            pfn(self.handle, cull_mode);
        }

        /// `vkCmdSetFrontFace`
        pub inline fn cmdSetFrontFace(self: @This(), front_face: raw.FrontFace) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetFrontFace", "vkCmdSetFrontFace");
            const pfn = tbl(self.dispatch).cmdSetFrontFace.?;
            pfn(self.handle, front_face);
        }

        /// `vkCmdSetPrimitiveTopology`
        pub inline fn cmdSetPrimitiveTopology(self: @This(), primitive_topology: raw.PrimitiveTopology) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPrimitiveTopology", "vkCmdSetPrimitiveTopology");
            const pfn = tbl(self.dispatch).cmdSetPrimitiveTopology.?;
            pfn(self.handle, primitive_topology);
        }

        /// `vkCmdSetViewportWithCount`
        pub inline fn cmdSetViewportWithCount(self: @This(), viewports: []const raw.Viewport) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetViewportWithCount", "vkCmdSetViewportWithCount");
            const pfn = tbl(self.dispatch).cmdSetViewportWithCount.?;
            pfn(self.handle, @intCast(viewports.len), viewports.ptr);
        }

        /// `vkCmdSetScissorWithCount`
        pub inline fn cmdSetScissorWithCount(self: @This(), scissors: []const raw.Rect2D) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetScissorWithCount", "vkCmdSetScissorWithCount");
            const pfn = tbl(self.dispatch).cmdSetScissorWithCount.?;
            pfn(self.handle, @intCast(scissors.len), scissors.ptr);
        }

        /// `vkCmdBindVertexBuffers2`
        pub fn cmdBindVertexBuffers2(self: @This(), first_binding: u32, buffers: []const raw.Buffer, offsets: []const raw.DeviceSize, sizes: ?[]const raw.DeviceSize, strides: ?[]const raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindVertexBuffers2", "vkCmdBindVertexBuffers2");
            const pfn = tbl(self.dispatch).cmdBindVertexBuffers2.?;
            std.debug.assert(offsets.len == buffers.len);
            if (sizes) |v| std.debug.assert(v.len == buffers.len);
            if (strides) |v| std.debug.assert(v.len == buffers.len);
            const sizes_ptr = if (sizes) |v| v.ptr else null;
            const strides_ptr = if (strides) |v| v.ptr else null;
            pfn(self.handle, first_binding, @intCast(buffers.len), buffers.ptr, offsets.ptr, sizes_ptr, strides_ptr);
        }

        /// `vkCmdSetDepthTestEnable`
        pub inline fn cmdSetDepthTestEnable(self: @This(), depth_test_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthTestEnable", "vkCmdSetDepthTestEnable");
            const pfn = tbl(self.dispatch).cmdSetDepthTestEnable.?;
            pfn(self.handle, @intFromBool(depth_test_enable));
        }

        /// `vkCmdSetDepthWriteEnable`
        pub inline fn cmdSetDepthWriteEnable(self: @This(), depth_write_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthWriteEnable", "vkCmdSetDepthWriteEnable");
            const pfn = tbl(self.dispatch).cmdSetDepthWriteEnable.?;
            pfn(self.handle, @intFromBool(depth_write_enable));
        }

        /// `vkCmdSetDepthCompareOp`
        pub inline fn cmdSetDepthCompareOp(self: @This(), depth_compare_op: raw.CompareOp) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthCompareOp", "vkCmdSetDepthCompareOp");
            const pfn = tbl(self.dispatch).cmdSetDepthCompareOp.?;
            pfn(self.handle, depth_compare_op);
        }

        /// `vkCmdSetDepthBoundsTestEnable`
        pub inline fn cmdSetDepthBoundsTestEnable(self: @This(), depth_bounds_test_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthBoundsTestEnable", "vkCmdSetDepthBoundsTestEnable");
            const pfn = tbl(self.dispatch).cmdSetDepthBoundsTestEnable.?;
            pfn(self.handle, @intFromBool(depth_bounds_test_enable));
        }

        /// `vkCmdSetStencilTestEnable`
        pub inline fn cmdSetStencilTestEnable(self: @This(), stencil_test_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetStencilTestEnable", "vkCmdSetStencilTestEnable");
            const pfn = tbl(self.dispatch).cmdSetStencilTestEnable.?;
            pfn(self.handle, @intFromBool(stencil_test_enable));
        }

        /// `vkCmdSetStencilOp`
        pub inline fn cmdSetStencilOp(self: @This(), face_mask: raw.StencilFaceFlags, fail_op: raw.StencilOp, pass_op: raw.StencilOp, depth_fail_op: raw.StencilOp, compare_op: raw.CompareOp) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetStencilOp", "vkCmdSetStencilOp");
            const pfn = tbl(self.dispatch).cmdSetStencilOp.?;
            pfn(self.handle, face_mask, fail_op, pass_op, depth_fail_op, compare_op);
        }

        /// `vkCmdSetRasterizerDiscardEnable`
        pub inline fn cmdSetRasterizerDiscardEnable(self: @This(), rasterizer_discard_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRasterizerDiscardEnable", "vkCmdSetRasterizerDiscardEnable");
            const pfn = tbl(self.dispatch).cmdSetRasterizerDiscardEnable.?;
            pfn(self.handle, @intFromBool(rasterizer_discard_enable));
        }

        /// `vkCmdSetDepthBiasEnable`
        pub inline fn cmdSetDepthBiasEnable(self: @This(), depth_bias_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthBiasEnable", "vkCmdSetDepthBiasEnable");
            const pfn = tbl(self.dispatch).cmdSetDepthBiasEnable.?;
            pfn(self.handle, @intFromBool(depth_bias_enable));
        }

        /// `vkCmdSetPrimitiveRestartEnable`
        pub inline fn cmdSetPrimitiveRestartEnable(self: @This(), primitive_restart_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPrimitiveRestartEnable", "vkCmdSetPrimitiveRestartEnable");
            const pfn = tbl(self.dispatch).cmdSetPrimitiveRestartEnable.?;
            pfn(self.handle, @intFromBool(primitive_restart_enable));
        }

        /// `vkCmdPushDescriptorSet`
        pub inline fn cmdPushDescriptorSet(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, layout: raw.PipelineLayout, set: u32, descriptor_writes: []const raw.WriteDescriptorSet) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSet", "vkCmdPushDescriptorSet");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSet.?;
            pfn(self.handle, pipeline_bind_point, layout, set, @intCast(descriptor_writes.len), descriptor_writes.ptr);
        }

        /// `vkCmdPushDescriptorSetWithTemplate`
        pub inline fn cmdPushDescriptorSetWithTemplate(self: @This(), descriptor_update_template: raw.DescriptorUpdateTemplate, layout: raw.PipelineLayout, set: u32, data: ?*const anyopaque) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSetWithTemplate", "vkCmdPushDescriptorSetWithTemplate");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSetWithTemplate.?;
            pfn(self.handle, descriptor_update_template, layout, set, data);
        }

        /// `vkCmdBindDescriptorSets2`
        pub inline fn cmdBindDescriptorSets2(self: @This(), bind_descriptor_sets_info: *const raw.BindDescriptorSetsInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindDescriptorSets2", "vkCmdBindDescriptorSets2");
            const pfn = tbl(self.dispatch).cmdBindDescriptorSets2.?;
            pfn(self.handle, bind_descriptor_sets_info);
        }

        /// `vkCmdPushConstants2`
        pub inline fn cmdPushConstants2(self: @This(), push_constants_info: *const raw.PushConstantsInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushConstants2", "vkCmdPushConstants2");
            const pfn = tbl(self.dispatch).cmdPushConstants2.?;
            pfn(self.handle, push_constants_info);
        }

        /// `vkCmdPushDescriptorSet2`
        pub inline fn cmdPushDescriptorSet2(self: @This(), push_descriptor_set_info: *const raw.PushDescriptorSetInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSet2", "vkCmdPushDescriptorSet2");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSet2.?;
            pfn(self.handle, push_descriptor_set_info);
        }

        /// `vkCmdPushDescriptorSetWithTemplate2`
        pub inline fn cmdPushDescriptorSetWithTemplate2(self: @This(), push_descriptor_set_with_template_info: *const raw.PushDescriptorSetWithTemplateInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSetWithTemplate2", "vkCmdPushDescriptorSetWithTemplate2");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSetWithTemplate2.?;
            pfn(self.handle, push_descriptor_set_with_template_info);
        }

        /// `vkCmdSetLineStipple`
        pub inline fn cmdSetLineStipple(self: @This(), line_stipple_factor: u32, line_stipple_pattern: u16) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLineStipple", "vkCmdSetLineStipple");
            const pfn = tbl(self.dispatch).cmdSetLineStipple.?;
            pfn(self.handle, line_stipple_factor, line_stipple_pattern);
        }

        /// `vkCmdBindIndexBuffer2`
        pub inline fn cmdBindIndexBuffer2(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, size: raw.DeviceSize, index_type: raw.IndexType) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindIndexBuffer2", "vkCmdBindIndexBuffer2");
            const pfn = tbl(self.dispatch).cmdBindIndexBuffer2.?;
            pfn(self.handle, buffer, offset, size, index_type);
        }

        /// `vkCmdSetRenderingAttachmentLocations`
        pub inline fn cmdSetRenderingAttachmentLocations(self: @This(), location_info: *const raw.RenderingAttachmentLocationInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRenderingAttachmentLocations", "vkCmdSetRenderingAttachmentLocations");
            const pfn = tbl(self.dispatch).cmdSetRenderingAttachmentLocations.?;
            pfn(self.handle, location_info);
        }

        /// `vkCmdSetRenderingInputAttachmentIndices`
        pub inline fn cmdSetRenderingInputAttachmentIndices(self: @This(), input_attachment_index_info: *const raw.RenderingInputAttachmentIndexInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRenderingInputAttachmentIndices", "vkCmdSetRenderingInputAttachmentIndices");
            const pfn = tbl(self.dispatch).cmdSetRenderingInputAttachmentIndices.?;
            pfn(self.handle, input_attachment_index_info);
        }

        /// `vkCmdDebugMarkerBeginEXT`
        pub inline fn cmdDebugMarkerBeginEXT(self: @This(), marker_info: *const raw.DebugMarkerMarkerInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDebugMarkerBeginEXT", "vkCmdDebugMarkerBeginEXT");
            const pfn = tbl(self.dispatch).cmdDebugMarkerBeginEXT.?;
            pfn(self.handle, marker_info);
        }

        /// `vkCmdDebugMarkerEndEXT`
        pub inline fn cmdDebugMarkerEndEXT(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDebugMarkerEndEXT", "vkCmdDebugMarkerEndEXT");
            const pfn = tbl(self.dispatch).cmdDebugMarkerEndEXT.?;
            pfn(self.handle);
        }

        /// `vkCmdDebugMarkerInsertEXT`
        pub inline fn cmdDebugMarkerInsertEXT(self: @This(), marker_info: *const raw.DebugMarkerMarkerInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDebugMarkerInsertEXT", "vkCmdDebugMarkerInsertEXT");
            const pfn = tbl(self.dispatch).cmdDebugMarkerInsertEXT.?;
            pfn(self.handle, marker_info);
        }

        /// `vkCmdBeginVideoCodingKHR`
        pub inline fn cmdBeginVideoCodingKHR(self: @This(), begin_info: *const raw.VideoBeginCodingInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginVideoCodingKHR", "vkCmdBeginVideoCodingKHR");
            const pfn = tbl(self.dispatch).cmdBeginVideoCodingKHR.?;
            pfn(self.handle, begin_info);
        }

        /// `vkCmdEndVideoCodingKHR`
        pub inline fn cmdEndVideoCodingKHR(self: @This(), end_coding_info: *const raw.VideoEndCodingInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndVideoCodingKHR", "vkCmdEndVideoCodingKHR");
            const pfn = tbl(self.dispatch).cmdEndVideoCodingKHR.?;
            pfn(self.handle, end_coding_info);
        }

        /// `vkCmdControlVideoCodingKHR`
        pub inline fn cmdControlVideoCodingKHR(self: @This(), coding_control_info: *const raw.VideoCodingControlInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdControlVideoCodingKHR", "vkCmdControlVideoCodingKHR");
            const pfn = tbl(self.dispatch).cmdControlVideoCodingKHR.?;
            pfn(self.handle, coding_control_info);
        }

        /// `vkCmdDecodeVideoKHR`
        pub inline fn cmdDecodeVideoKHR(self: @This(), decode_info: *const raw.VideoDecodeInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDecodeVideoKHR", "vkCmdDecodeVideoKHR");
            const pfn = tbl(self.dispatch).cmdDecodeVideoKHR.?;
            pfn(self.handle, decode_info);
        }

        /// `vkCmdBindTransformFeedbackBuffersEXT`
        pub fn cmdBindTransformFeedbackBuffersEXT(self: @This(), first_binding: u32, buffers: []const raw.Buffer, offsets: []const raw.DeviceSize, sizes: ?[]const raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindTransformFeedbackBuffersEXT", "vkCmdBindTransformFeedbackBuffersEXT");
            const pfn = tbl(self.dispatch).cmdBindTransformFeedbackBuffersEXT.?;
            std.debug.assert(offsets.len == buffers.len);
            if (sizes) |v| std.debug.assert(v.len == buffers.len);
            const sizes_ptr = if (sizes) |v| v.ptr else null;
            pfn(self.handle, first_binding, @intCast(buffers.len), buffers.ptr, offsets.ptr, sizes_ptr);
        }

        /// `vkCmdBeginTransformFeedbackEXT`
        pub fn cmdBeginTransformFeedbackEXT(self: @This(), first_counter_buffer: u32, counter_buffers: []const raw.Buffer, counter_buffer_offsets: ?[]const raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginTransformFeedbackEXT", "vkCmdBeginTransformFeedbackEXT");
            const pfn = tbl(self.dispatch).cmdBeginTransformFeedbackEXT.?;
            if (counter_buffer_offsets) |v| std.debug.assert(v.len == counter_buffers.len);
            const counter_buffer_offsets_ptr = if (counter_buffer_offsets) |v| v.ptr else null;
            pfn(self.handle, first_counter_buffer, @intCast(counter_buffers.len), counter_buffers.ptr, counter_buffer_offsets_ptr);
        }

        /// `vkCmdEndTransformFeedbackEXT`
        pub fn cmdEndTransformFeedbackEXT(self: @This(), first_counter_buffer: u32, counter_buffers: []const raw.Buffer, counter_buffer_offsets: ?[]const raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndTransformFeedbackEXT", "vkCmdEndTransformFeedbackEXT");
            const pfn = tbl(self.dispatch).cmdEndTransformFeedbackEXT.?;
            if (counter_buffer_offsets) |v| std.debug.assert(v.len == counter_buffers.len);
            const counter_buffer_offsets_ptr = if (counter_buffer_offsets) |v| v.ptr else null;
            pfn(self.handle, first_counter_buffer, @intCast(counter_buffers.len), counter_buffers.ptr, counter_buffer_offsets_ptr);
        }

        /// `vkCmdBeginQueryIndexedEXT`
        pub inline fn cmdBeginQueryIndexedEXT(self: @This(), query_pool: raw.QueryPool, query: u32, flags: raw.QueryControlFlags, index: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginQueryIndexedEXT", "vkCmdBeginQueryIndexedEXT");
            const pfn = tbl(self.dispatch).cmdBeginQueryIndexedEXT.?;
            pfn(self.handle, query_pool, query, flags, index);
        }

        /// `vkCmdEndQueryIndexedEXT`
        pub inline fn cmdEndQueryIndexedEXT(self: @This(), query_pool: raw.QueryPool, query: u32, index: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndQueryIndexedEXT", "vkCmdEndQueryIndexedEXT");
            const pfn = tbl(self.dispatch).cmdEndQueryIndexedEXT.?;
            pfn(self.handle, query_pool, query, index);
        }

        /// `vkCmdDrawIndirectByteCountEXT`
        pub inline fn cmdDrawIndirectByteCountEXT(self: @This(), instance_count: u32, first_instance: u32, counter_buffer: raw.Buffer, counter_buffer_offset: raw.DeviceSize, counter_offset: u32, vertex_stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirectByteCountEXT", "vkCmdDrawIndirectByteCountEXT");
            const pfn = tbl(self.dispatch).cmdDrawIndirectByteCountEXT.?;
            pfn(self.handle, instance_count, first_instance, counter_buffer, counter_buffer_offset, counter_offset, vertex_stride);
        }

        /// `vkCmdCuLaunchKernelNVX`
        pub inline fn cmdCuLaunchKernelNVX(self: @This(), launch_info: *const raw.CuLaunchInfoNVX) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCuLaunchKernelNVX", "vkCmdCuLaunchKernelNVX");
            const pfn = tbl(self.dispatch).cmdCuLaunchKernelNVX.?;
            pfn(self.handle, launch_info);
        }

        /// `vkCmdDrawIndirectCountAMD`
        pub inline fn cmdDrawIndirectCountAMD(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirectCountAMD", "vkCmdDrawIndirectCountAMD");
            const pfn = tbl(self.dispatch).cmdDrawIndirectCountAMD.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdDrawIndexedIndirectCountAMD`
        pub inline fn cmdDrawIndexedIndirectCountAMD(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndexedIndirectCountAMD", "vkCmdDrawIndexedIndirectCountAMD");
            const pfn = tbl(self.dispatch).cmdDrawIndexedIndirectCountAMD.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdBeginRenderingKHR`
        pub inline fn cmdBeginRenderingKHR(self: @This(), rendering_info: *const raw.RenderingInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginRenderingKHR", "vkCmdBeginRenderingKHR");
            const pfn = tbl(self.dispatch).cmdBeginRenderingKHR.?;
            pfn(self.handle, rendering_info);
        }

        /// `vkCmdEndRenderingKHR`
        pub inline fn cmdEndRenderingKHR(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndRenderingKHR", "vkCmdEndRenderingKHR");
            const pfn = tbl(self.dispatch).cmdEndRenderingKHR.?;
            pfn(self.handle);
        }

        /// `vkCmdSetDeviceMaskKHR`
        pub inline fn cmdSetDeviceMaskKHR(self: @This(), device_mask: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDeviceMaskKHR", "vkCmdSetDeviceMaskKHR");
            const pfn = tbl(self.dispatch).cmdSetDeviceMaskKHR.?;
            pfn(self.handle, device_mask);
        }

        /// `vkCmdDispatchBaseKHR`
        pub inline fn cmdDispatchBaseKHR(self: @This(), base_group_x: u32, base_group_y: u32, base_group_z: u32, group_count_x: u32, group_count_y: u32, group_count_z: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchBaseKHR", "vkCmdDispatchBaseKHR");
            const pfn = tbl(self.dispatch).cmdDispatchBaseKHR.?;
            pfn(self.handle, base_group_x, base_group_y, base_group_z, group_count_x, group_count_y, group_count_z);
        }

        /// `vkCmdPushDescriptorSetKHR`
        pub inline fn cmdPushDescriptorSetKHR(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, layout: raw.PipelineLayout, set: u32, descriptor_writes: []const raw.WriteDescriptorSet) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSetKHR", "vkCmdPushDescriptorSetKHR");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSetKHR.?;
            pfn(self.handle, pipeline_bind_point, layout, set, @intCast(descriptor_writes.len), descriptor_writes.ptr);
        }

        /// `vkCmdPushDescriptorSetWithTemplateKHR`
        pub inline fn cmdPushDescriptorSetWithTemplateKHR(self: @This(), descriptor_update_template: raw.DescriptorUpdateTemplate, layout: raw.PipelineLayout, set: u32, data: ?*const anyopaque) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSetWithTemplateKHR", "vkCmdPushDescriptorSetWithTemplateKHR");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSetWithTemplateKHR.?;
            pfn(self.handle, descriptor_update_template, layout, set, data);
        }

        /// `vkCmdBeginConditionalRenderingEXT`
        pub inline fn cmdBeginConditionalRenderingEXT(self: @This(), conditional_rendering_begin: *const raw.ConditionalRenderingBeginInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginConditionalRenderingEXT", "vkCmdBeginConditionalRenderingEXT");
            const pfn = tbl(self.dispatch).cmdBeginConditionalRenderingEXT.?;
            pfn(self.handle, conditional_rendering_begin);
        }

        /// `vkCmdEndConditionalRenderingEXT`
        pub inline fn cmdEndConditionalRenderingEXT(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndConditionalRenderingEXT", "vkCmdEndConditionalRenderingEXT");
            const pfn = tbl(self.dispatch).cmdEndConditionalRenderingEXT.?;
            pfn(self.handle);
        }

        /// `vkCmdSetViewportWScalingNV`
        pub inline fn cmdSetViewportWScalingNV(self: @This(), first_viewport: u32, viewport_w_scalings: []const raw.ViewportWScalingNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetViewportWScalingNV", "vkCmdSetViewportWScalingNV");
            const pfn = tbl(self.dispatch).cmdSetViewportWScalingNV.?;
            pfn(self.handle, first_viewport, @intCast(viewport_w_scalings.len), viewport_w_scalings.ptr);
        }

        /// `vkCmdSetDiscardRectangleEXT`
        pub inline fn cmdSetDiscardRectangleEXT(self: @This(), first_discard_rectangle: u32, discard_rectangles: []const raw.Rect2D) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDiscardRectangleEXT", "vkCmdSetDiscardRectangleEXT");
            const pfn = tbl(self.dispatch).cmdSetDiscardRectangleEXT.?;
            pfn(self.handle, first_discard_rectangle, @intCast(discard_rectangles.len), discard_rectangles.ptr);
        }

        /// `vkCmdSetDiscardRectangleEnableEXT`
        pub inline fn cmdSetDiscardRectangleEnableEXT(self: @This(), discard_rectangle_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDiscardRectangleEnableEXT", "vkCmdSetDiscardRectangleEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetDiscardRectangleEnableEXT.?;
            pfn(self.handle, @intFromBool(discard_rectangle_enable));
        }

        /// `vkCmdSetDiscardRectangleModeEXT`
        pub inline fn cmdSetDiscardRectangleModeEXT(self: @This(), discard_rectangle_mode: raw.DiscardRectangleModeEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDiscardRectangleModeEXT", "vkCmdSetDiscardRectangleModeEXT");
            const pfn = tbl(self.dispatch).cmdSetDiscardRectangleModeEXT.?;
            pfn(self.handle, discard_rectangle_mode);
        }

        /// `vkCmdBeginRenderPass2KHR`
        pub inline fn cmdBeginRenderPass2KHR(self: @This(), render_pass_begin: *const raw.RenderPassBeginInfo, subpass_begin_info: *const raw.SubpassBeginInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginRenderPass2KHR", "vkCmdBeginRenderPass2KHR");
            const pfn = tbl(self.dispatch).cmdBeginRenderPass2KHR.?;
            pfn(self.handle, render_pass_begin, subpass_begin_info);
        }

        /// `vkCmdNextSubpass2KHR`
        pub inline fn cmdNextSubpass2KHR(self: @This(), subpass_begin_info: *const raw.SubpassBeginInfo, subpass_end_info: *const raw.SubpassEndInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdNextSubpass2KHR", "vkCmdNextSubpass2KHR");
            const pfn = tbl(self.dispatch).cmdNextSubpass2KHR.?;
            pfn(self.handle, subpass_begin_info, subpass_end_info);
        }

        /// `vkCmdEndRenderPass2KHR`
        pub inline fn cmdEndRenderPass2KHR(self: @This(), subpass_end_info: *const raw.SubpassEndInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndRenderPass2KHR", "vkCmdEndRenderPass2KHR");
            const pfn = tbl(self.dispatch).cmdEndRenderPass2KHR.?;
            pfn(self.handle, subpass_end_info);
        }

        /// `vkCmdBeginDebugUtilsLabelEXT`
        pub inline fn cmdBeginDebugUtilsLabelEXT(self: @This(), label_info: *const raw.DebugUtilsLabelEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginDebugUtilsLabelEXT", "vkCmdBeginDebugUtilsLabelEXT");
            const pfn = tbl(self.dispatch).cmdBeginDebugUtilsLabelEXT.?;
            pfn(self.handle, label_info);
        }

        /// `vkCmdEndDebugUtilsLabelEXT`
        pub inline fn cmdEndDebugUtilsLabelEXT(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndDebugUtilsLabelEXT", "vkCmdEndDebugUtilsLabelEXT");
            const pfn = tbl(self.dispatch).cmdEndDebugUtilsLabelEXT.?;
            pfn(self.handle);
        }

        /// `vkCmdInsertDebugUtilsLabelEXT`
        pub inline fn cmdInsertDebugUtilsLabelEXT(self: @This(), label_info: *const raw.DebugUtilsLabelEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdInsertDebugUtilsLabelEXT", "vkCmdInsertDebugUtilsLabelEXT");
            const pfn = tbl(self.dispatch).cmdInsertDebugUtilsLabelEXT.?;
            pfn(self.handle, label_info);
        }

        /// `vkCmdBeginGpaSessionAMD`
        pub fn cmdBeginGpaSessionAMD(self: @This(), gpa_session: raw.GpaSessionAMD) CmdBeginGpaSessionAMDError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginGpaSessionAMD", "vkCmdBeginGpaSessionAMD");
            const pfn = tbl(self.dispatch).cmdBeginGpaSessionAMD orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, gpa_session);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCmdEndGpaSessionAMD`
        pub fn cmdEndGpaSessionAMD(self: @This(), gpa_session: raw.GpaSessionAMD) CmdEndGpaSessionAMDError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndGpaSessionAMD", "vkCmdEndGpaSessionAMD");
            const pfn = tbl(self.dispatch).cmdEndGpaSessionAMD orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, gpa_session);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCmdBeginGpaSampleAMD`
        pub fn cmdBeginGpaSampleAMD(self: @This(), gpa_session: raw.GpaSessionAMD, gpa_sample_begin_info: *const raw.GpaSampleBeginInfoAMD) CmdBeginGpaSampleAMDError!u32 {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginGpaSampleAMD", "vkCmdBeginGpaSampleAMD");
            const pfn = tbl(self.dispatch).cmdBeginGpaSampleAMD orelse return error.CommandNotLoaded;
            var out: u32 = undefined;
            const result = pfn(self.handle, gpa_session, gpa_sample_begin_info, &out);
            switch (result) {
                .success => {},
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_out_of_device_memory => return error.OutOfDeviceMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return out;
        }

        /// `vkCmdEndGpaSampleAMD`
        pub inline fn cmdEndGpaSampleAMD(self: @This(), gpa_session: raw.GpaSessionAMD, sample_id: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndGpaSampleAMD", "vkCmdEndGpaSampleAMD");
            const pfn = tbl(self.dispatch).cmdEndGpaSampleAMD.?;
            pfn(self.handle, gpa_session, sample_id);
        }

        /// `vkCmdCopyGpaSessionResultsAMD`
        pub inline fn cmdCopyGpaSessionResultsAMD(self: @This(), gpa_session: raw.GpaSessionAMD) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyGpaSessionResultsAMD", "vkCmdCopyGpaSessionResultsAMD");
            const pfn = tbl(self.dispatch).cmdCopyGpaSessionResultsAMD.?;
            pfn(self.handle, gpa_session);
        }

        /// `vkCmdInitializeGraphScratchMemoryAMDX`
        pub inline fn cmdInitializeGraphScratchMemoryAMDX(self: @This(), execution_graph: raw.Pipeline, scratch: raw.DeviceAddress, scratch_size: raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdInitializeGraphScratchMemoryAMDX", "vkCmdInitializeGraphScratchMemoryAMDX");
            const pfn = tbl(self.dispatch).cmdInitializeGraphScratchMemoryAMDX.?;
            pfn(self.handle, execution_graph, scratch, scratch_size);
        }

        /// `vkCmdDispatchGraphAMDX`
        pub inline fn cmdDispatchGraphAMDX(self: @This(), scratch: raw.DeviceAddress, scratch_size: raw.DeviceSize, count_info: *const raw.DispatchGraphCountInfoAMDX) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchGraphAMDX", "vkCmdDispatchGraphAMDX");
            const pfn = tbl(self.dispatch).cmdDispatchGraphAMDX.?;
            pfn(self.handle, scratch, scratch_size, count_info);
        }

        /// `vkCmdDispatchGraphIndirectAMDX`
        pub inline fn cmdDispatchGraphIndirectAMDX(self: @This(), scratch: raw.DeviceAddress, scratch_size: raw.DeviceSize, count_info: *const raw.DispatchGraphCountInfoAMDX) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchGraphIndirectAMDX", "vkCmdDispatchGraphIndirectAMDX");
            const pfn = tbl(self.dispatch).cmdDispatchGraphIndirectAMDX.?;
            pfn(self.handle, scratch, scratch_size, count_info);
        }

        /// `vkCmdDispatchGraphIndirectCountAMDX`
        pub inline fn cmdDispatchGraphIndirectCountAMDX(self: @This(), scratch: raw.DeviceAddress, scratch_size: raw.DeviceSize, count_info: raw.DeviceAddress) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchGraphIndirectCountAMDX", "vkCmdDispatchGraphIndirectCountAMDX");
            const pfn = tbl(self.dispatch).cmdDispatchGraphIndirectCountAMDX.?;
            pfn(self.handle, scratch, scratch_size, count_info);
        }

        /// `vkCmdBindSamplerHeapEXT`
        pub inline fn cmdBindSamplerHeapEXT(self: @This(), bind_info: *const raw.BindHeapInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindSamplerHeapEXT", "vkCmdBindSamplerHeapEXT");
            const pfn = tbl(self.dispatch).cmdBindSamplerHeapEXT.?;
            pfn(self.handle, bind_info);
        }

        /// `vkCmdBindResourceHeapEXT`
        pub inline fn cmdBindResourceHeapEXT(self: @This(), bind_info: *const raw.BindHeapInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindResourceHeapEXT", "vkCmdBindResourceHeapEXT");
            const pfn = tbl(self.dispatch).cmdBindResourceHeapEXT.?;
            pfn(self.handle, bind_info);
        }

        /// `vkCmdPushDataEXT`
        pub inline fn cmdPushDataEXT(self: @This(), push_data_info: *const raw.PushDataInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDataEXT", "vkCmdPushDataEXT");
            const pfn = tbl(self.dispatch).cmdPushDataEXT.?;
            pfn(self.handle, push_data_info);
        }

        /// `vkCmdSetSampleLocationsEXT`
        pub inline fn cmdSetSampleLocationsEXT(self: @This(), sample_locations_info: *const raw.SampleLocationsInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetSampleLocationsEXT", "vkCmdSetSampleLocationsEXT");
            const pfn = tbl(self.dispatch).cmdSetSampleLocationsEXT.?;
            pfn(self.handle, sample_locations_info);
        }

        /// `vkCmdBuildAccelerationStructuresKHR`
        pub fn cmdBuildAccelerationStructuresKHR(self: @This(), infos: []const raw.AccelerationStructureBuildGeometryInfoKHR, build_range_infos: []const *const raw.AccelerationStructureBuildRangeInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBuildAccelerationStructuresKHR", "vkCmdBuildAccelerationStructuresKHR");
            const pfn = tbl(self.dispatch).cmdBuildAccelerationStructuresKHR.?;
            std.debug.assert(build_range_infos.len == infos.len);
            pfn(self.handle, @intCast(infos.len), infos.ptr, build_range_infos.ptr);
        }

        /// `vkCmdBuildAccelerationStructuresIndirectKHR`
        pub fn cmdBuildAccelerationStructuresIndirectKHR(self: @This(), infos: []const raw.AccelerationStructureBuildGeometryInfoKHR, indirect_device_addresses: []const raw.DeviceAddress, indirect_strides: []const u32, max_primitive_counts: []const *const u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBuildAccelerationStructuresIndirectKHR", "vkCmdBuildAccelerationStructuresIndirectKHR");
            const pfn = tbl(self.dispatch).cmdBuildAccelerationStructuresIndirectKHR.?;
            std.debug.assert(indirect_device_addresses.len == infos.len);
            std.debug.assert(indirect_strides.len == infos.len);
            std.debug.assert(max_primitive_counts.len == infos.len);
            pfn(self.handle, @intCast(infos.len), infos.ptr, indirect_device_addresses.ptr, indirect_strides.ptr, max_primitive_counts.ptr);
        }

        /// `vkCmdCopyAccelerationStructureKHR`
        pub inline fn cmdCopyAccelerationStructureKHR(self: @This(), info: *const raw.CopyAccelerationStructureInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyAccelerationStructureKHR", "vkCmdCopyAccelerationStructureKHR");
            const pfn = tbl(self.dispatch).cmdCopyAccelerationStructureKHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdCopyAccelerationStructureToMemoryKHR`
        pub inline fn cmdCopyAccelerationStructureToMemoryKHR(self: @This(), info: *const raw.CopyAccelerationStructureToMemoryInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyAccelerationStructureToMemoryKHR", "vkCmdCopyAccelerationStructureToMemoryKHR");
            const pfn = tbl(self.dispatch).cmdCopyAccelerationStructureToMemoryKHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdCopyMemoryToAccelerationStructureKHR`
        pub inline fn cmdCopyMemoryToAccelerationStructureKHR(self: @This(), info: *const raw.CopyMemoryToAccelerationStructureInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryToAccelerationStructureKHR", "vkCmdCopyMemoryToAccelerationStructureKHR");
            const pfn = tbl(self.dispatch).cmdCopyMemoryToAccelerationStructureKHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdWriteAccelerationStructuresPropertiesKHR`
        pub inline fn cmdWriteAccelerationStructuresPropertiesKHR(self: @This(), acceleration_structures: []const raw.AccelerationStructureKHR, query_type: raw.QueryType, query_pool: raw.QueryPool, first_query: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteAccelerationStructuresPropertiesKHR", "vkCmdWriteAccelerationStructuresPropertiesKHR");
            const pfn = tbl(self.dispatch).cmdWriteAccelerationStructuresPropertiesKHR.?;
            pfn(self.handle, @intCast(acceleration_structures.len), acceleration_structures.ptr, query_type, query_pool, first_query);
        }

        /// `vkCmdTraceRaysKHR`
        pub inline fn cmdTraceRaysKHR(self: @This(), raygen_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, miss_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, hit_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, callable_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, width: u32, height: u32, depth: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdTraceRaysKHR", "vkCmdTraceRaysKHR");
            const pfn = tbl(self.dispatch).cmdTraceRaysKHR.?;
            pfn(self.handle, raygen_shader_binding_table, miss_shader_binding_table, hit_shader_binding_table, callable_shader_binding_table, width, height, depth);
        }

        /// `vkCmdTraceRaysIndirectKHR`
        pub inline fn cmdTraceRaysIndirectKHR(self: @This(), raygen_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, miss_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, hit_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, callable_shader_binding_table: *const raw.StridedDeviceAddressRegionKHR, indirect_device_address: raw.DeviceAddress) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdTraceRaysIndirectKHR", "vkCmdTraceRaysIndirectKHR");
            const pfn = tbl(self.dispatch).cmdTraceRaysIndirectKHR.?;
            pfn(self.handle, raygen_shader_binding_table, miss_shader_binding_table, hit_shader_binding_table, callable_shader_binding_table, indirect_device_address);
        }

        /// `vkCmdSetRayTracingPipelineStackSizeKHR`
        pub inline fn cmdSetRayTracingPipelineStackSizeKHR(self: @This(), pipeline_stack_size: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRayTracingPipelineStackSizeKHR", "vkCmdSetRayTracingPipelineStackSizeKHR");
            const pfn = tbl(self.dispatch).cmdSetRayTracingPipelineStackSizeKHR.?;
            pfn(self.handle, pipeline_stack_size);
        }

        /// `vkCmdBindShadingRateImageNV`
        pub inline fn cmdBindShadingRateImageNV(self: @This(), image_view: raw.ImageView, image_layout: raw.ImageLayout) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindShadingRateImageNV", "vkCmdBindShadingRateImageNV");
            const pfn = tbl(self.dispatch).cmdBindShadingRateImageNV.?;
            pfn(self.handle, image_view, image_layout);
        }

        /// `vkCmdSetViewportShadingRatePaletteNV`
        pub inline fn cmdSetViewportShadingRatePaletteNV(self: @This(), first_viewport: u32, shading_rate_palettes: []const raw.ShadingRatePaletteNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetViewportShadingRatePaletteNV", "vkCmdSetViewportShadingRatePaletteNV");
            const pfn = tbl(self.dispatch).cmdSetViewportShadingRatePaletteNV.?;
            pfn(self.handle, first_viewport, @intCast(shading_rate_palettes.len), shading_rate_palettes.ptr);
        }

        /// `vkCmdSetCoarseSampleOrderNV`
        pub inline fn cmdSetCoarseSampleOrderNV(self: @This(), sample_order_type: raw.CoarseSampleOrderTypeNV, custom_sample_orders: []const raw.CoarseSampleOrderCustomNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCoarseSampleOrderNV", "vkCmdSetCoarseSampleOrderNV");
            const pfn = tbl(self.dispatch).cmdSetCoarseSampleOrderNV.?;
            pfn(self.handle, sample_order_type, @intCast(custom_sample_orders.len), custom_sample_orders.ptr);
        }

        /// `vkCmdBuildAccelerationStructureNV`
        pub inline fn cmdBuildAccelerationStructureNV(self: @This(), info: *const raw.AccelerationStructureInfoNV, instance_data: raw.Buffer, instance_offset: raw.DeviceSize, update: bool, dst: raw.AccelerationStructureNV, src: raw.AccelerationStructureNV, scratch: raw.Buffer, scratch_offset: raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBuildAccelerationStructureNV", "vkCmdBuildAccelerationStructureNV");
            const pfn = tbl(self.dispatch).cmdBuildAccelerationStructureNV.?;
            pfn(self.handle, info, instance_data, instance_offset, @intFromBool(update), dst, src, scratch, scratch_offset);
        }

        /// `vkCmdCopyAccelerationStructureNV`
        pub inline fn cmdCopyAccelerationStructureNV(self: @This(), dst: raw.AccelerationStructureNV, src: raw.AccelerationStructureNV, mode: raw.CopyAccelerationStructureModeKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyAccelerationStructureNV", "vkCmdCopyAccelerationStructureNV");
            const pfn = tbl(self.dispatch).cmdCopyAccelerationStructureNV.?;
            pfn(self.handle, dst, src, mode);
        }

        /// `vkCmdTraceRaysNV`
        pub inline fn cmdTraceRaysNV(self: @This(), raygen_shader_binding_table_buffer: raw.Buffer, raygen_shader_binding_offset: raw.DeviceSize, miss_shader_binding_table_buffer: raw.Buffer, miss_shader_binding_offset: raw.DeviceSize, miss_shader_binding_stride: raw.DeviceSize, hit_shader_binding_table_buffer: raw.Buffer, hit_shader_binding_offset: raw.DeviceSize, hit_shader_binding_stride: raw.DeviceSize, callable_shader_binding_table_buffer: raw.Buffer, callable_shader_binding_offset: raw.DeviceSize, callable_shader_binding_stride: raw.DeviceSize, width: u32, height: u32, depth: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdTraceRaysNV", "vkCmdTraceRaysNV");
            const pfn = tbl(self.dispatch).cmdTraceRaysNV.?;
            pfn(self.handle, raygen_shader_binding_table_buffer, raygen_shader_binding_offset, miss_shader_binding_table_buffer, miss_shader_binding_offset, miss_shader_binding_stride, hit_shader_binding_table_buffer, hit_shader_binding_offset, hit_shader_binding_stride, callable_shader_binding_table_buffer, callable_shader_binding_offset, callable_shader_binding_stride, width, height, depth);
        }

        /// `vkCmdWriteAccelerationStructuresPropertiesNV`
        pub inline fn cmdWriteAccelerationStructuresPropertiesNV(self: @This(), acceleration_structures: []const raw.AccelerationStructureNV, query_type: raw.QueryType, query_pool: raw.QueryPool, first_query: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteAccelerationStructuresPropertiesNV", "vkCmdWriteAccelerationStructuresPropertiesNV");
            const pfn = tbl(self.dispatch).cmdWriteAccelerationStructuresPropertiesNV.?;
            pfn(self.handle, @intCast(acceleration_structures.len), acceleration_structures.ptr, query_type, query_pool, first_query);
        }

        /// `vkCmdDrawIndirectCountKHR`
        pub inline fn cmdDrawIndirectCountKHR(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirectCountKHR", "vkCmdDrawIndirectCountKHR");
            const pfn = tbl(self.dispatch).cmdDrawIndirectCountKHR.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdDrawIndexedIndirectCountKHR`
        pub inline fn cmdDrawIndexedIndirectCountKHR(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndexedIndirectCountKHR", "vkCmdDrawIndexedIndirectCountKHR");
            const pfn = tbl(self.dispatch).cmdDrawIndexedIndirectCountKHR.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdWriteBufferMarkerAMD`
        pub inline fn cmdWriteBufferMarkerAMD(self: @This(), pipeline_stage: raw.PipelineStageFlagBits, dst_buffer: raw.Buffer, dst_offset: raw.DeviceSize, marker: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteBufferMarkerAMD", "vkCmdWriteBufferMarkerAMD");
            const pfn = tbl(self.dispatch).cmdWriteBufferMarkerAMD.?;
            pfn(self.handle, pipeline_stage, dst_buffer, dst_offset, marker);
        }

        /// `vkCmdWriteBufferMarker2AMD`
        pub inline fn cmdWriteBufferMarker2AMD(self: @This(), stage: raw.PipelineStageFlags2, dst_buffer: raw.Buffer, dst_offset: raw.DeviceSize, marker: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteBufferMarker2AMD", "vkCmdWriteBufferMarker2AMD");
            const pfn = tbl(self.dispatch).cmdWriteBufferMarker2AMD.?;
            pfn(self.handle, stage, dst_buffer, dst_offset, marker);
        }

        /// `vkCmdDrawMeshTasksNV`
        pub inline fn cmdDrawMeshTasksNV(self: @This(), task_count: u32, first_task: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksNV", "vkCmdDrawMeshTasksNV");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksNV.?;
            pfn(self.handle, task_count, first_task);
        }

        /// `vkCmdDrawMeshTasksIndirectNV`
        pub inline fn cmdDrawMeshTasksIndirectNV(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksIndirectNV", "vkCmdDrawMeshTasksIndirectNV");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksIndirectNV.?;
            pfn(self.handle, buffer, offset, draw_count, stride);
        }

        /// `vkCmdDrawMeshTasksIndirectCountNV`
        pub inline fn cmdDrawMeshTasksIndirectCountNV(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksIndirectCountNV", "vkCmdDrawMeshTasksIndirectCountNV");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksIndirectCountNV.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdSetExclusiveScissorEnableNV`
        pub inline fn cmdSetExclusiveScissorEnableNV(self: @This(), first_exclusive_scissor: u32, exclusive_scissor_enables: []const raw.Bool32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetExclusiveScissorEnableNV", "vkCmdSetExclusiveScissorEnableNV");
            const pfn = tbl(self.dispatch).cmdSetExclusiveScissorEnableNV.?;
            pfn(self.handle, first_exclusive_scissor, @intCast(exclusive_scissor_enables.len), exclusive_scissor_enables.ptr);
        }

        /// `vkCmdSetExclusiveScissorNV`
        pub inline fn cmdSetExclusiveScissorNV(self: @This(), first_exclusive_scissor: u32, exclusive_scissors: []const raw.Rect2D) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetExclusiveScissorNV", "vkCmdSetExclusiveScissorNV");
            const pfn = tbl(self.dispatch).cmdSetExclusiveScissorNV.?;
            pfn(self.handle, first_exclusive_scissor, @intCast(exclusive_scissors.len), exclusive_scissors.ptr);
        }

        /// `vkCmdSetCheckpointNV`
        pub inline fn cmdSetCheckpointNV(self: @This(), checkpoint_marker: ?*const anyopaque) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCheckpointNV", "vkCmdSetCheckpointNV");
            const pfn = tbl(self.dispatch).cmdSetCheckpointNV.?;
            pfn(self.handle, checkpoint_marker);
        }

        /// `vkCmdSetPerformanceMarkerINTEL`
        pub fn cmdSetPerformanceMarkerINTEL(self: @This(), marker_info: *const raw.PerformanceMarkerInfoINTEL) CmdSetPerformanceMarkerINTELError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPerformanceMarkerINTEL", "vkCmdSetPerformanceMarkerINTEL");
            const pfn = tbl(self.dispatch).cmdSetPerformanceMarkerINTEL orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, marker_info);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCmdSetPerformanceStreamMarkerINTEL`
        pub fn cmdSetPerformanceStreamMarkerINTEL(self: @This(), marker_info: *const raw.PerformanceStreamMarkerInfoINTEL) CmdSetPerformanceStreamMarkerINTELError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPerformanceStreamMarkerINTEL", "vkCmdSetPerformanceStreamMarkerINTEL");
            const pfn = tbl(self.dispatch).cmdSetPerformanceStreamMarkerINTEL orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, marker_info);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCmdSetPerformanceOverrideINTEL`
        pub fn cmdSetPerformanceOverrideINTEL(self: @This(), override_info: *const raw.PerformanceOverrideInfoINTEL) CmdSetPerformanceOverrideINTELError!void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPerformanceOverrideINTEL", "vkCmdSetPerformanceOverrideINTEL");
            const pfn = tbl(self.dispatch).cmdSetPerformanceOverrideINTEL orelse return error.CommandNotLoaded;
            const result = pfn(self.handle, override_info);
            switch (result) {
                .success => {},
                .error_too_many_objects => return error.TooManyObjects,
                .error_out_of_host_memory => return error.OutOfHostMemory,
                .error_unknown => return error.Unknown,
                .error_validation_failed => return error.ValidationFailed,
                else => return error.Unknown,
            }
            return;
        }

        /// `vkCmdSetFragmentShadingRateKHR`
        pub inline fn cmdSetFragmentShadingRateKHR(self: @This(), fragment_size: *const raw.Extent2D, combiner_ops: [2]raw.FragmentShadingRateCombinerOpKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetFragmentShadingRateKHR", "vkCmdSetFragmentShadingRateKHR");
            const pfn = tbl(self.dispatch).cmdSetFragmentShadingRateKHR.?;
            pfn(self.handle, fragment_size, combiner_ops);
        }

        /// `vkCmdSetRenderingAttachmentLocationsKHR`
        pub inline fn cmdSetRenderingAttachmentLocationsKHR(self: @This(), location_info: *const raw.RenderingAttachmentLocationInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRenderingAttachmentLocationsKHR", "vkCmdSetRenderingAttachmentLocationsKHR");
            const pfn = tbl(self.dispatch).cmdSetRenderingAttachmentLocationsKHR.?;
            pfn(self.handle, location_info);
        }

        /// `vkCmdSetRenderingInputAttachmentIndicesKHR`
        pub inline fn cmdSetRenderingInputAttachmentIndicesKHR(self: @This(), input_attachment_index_info: *const raw.RenderingInputAttachmentIndexInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRenderingInputAttachmentIndicesKHR", "vkCmdSetRenderingInputAttachmentIndicesKHR");
            const pfn = tbl(self.dispatch).cmdSetRenderingInputAttachmentIndicesKHR.?;
            pfn(self.handle, input_attachment_index_info);
        }

        /// `vkCmdSetLineStippleEXT`
        pub inline fn cmdSetLineStippleEXT(self: @This(), line_stipple_factor: u32, line_stipple_pattern: u16) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLineStippleEXT", "vkCmdSetLineStippleEXT");
            const pfn = tbl(self.dispatch).cmdSetLineStippleEXT.?;
            pfn(self.handle, line_stipple_factor, line_stipple_pattern);
        }

        /// `vkCmdSetCullModeEXT`
        pub inline fn cmdSetCullModeEXT(self: @This(), cull_mode: raw.CullModeFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCullModeEXT", "vkCmdSetCullModeEXT");
            const pfn = tbl(self.dispatch).cmdSetCullModeEXT.?;
            pfn(self.handle, cull_mode);
        }

        /// `vkCmdSetFrontFaceEXT`
        pub inline fn cmdSetFrontFaceEXT(self: @This(), front_face: raw.FrontFace) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetFrontFaceEXT", "vkCmdSetFrontFaceEXT");
            const pfn = tbl(self.dispatch).cmdSetFrontFaceEXT.?;
            pfn(self.handle, front_face);
        }

        /// `vkCmdSetPrimitiveTopologyEXT`
        pub inline fn cmdSetPrimitiveTopologyEXT(self: @This(), primitive_topology: raw.PrimitiveTopology) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPrimitiveTopologyEXT", "vkCmdSetPrimitiveTopologyEXT");
            const pfn = tbl(self.dispatch).cmdSetPrimitiveTopologyEXT.?;
            pfn(self.handle, primitive_topology);
        }

        /// `vkCmdSetViewportWithCountEXT`
        pub inline fn cmdSetViewportWithCountEXT(self: @This(), viewports: []const raw.Viewport) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetViewportWithCountEXT", "vkCmdSetViewportWithCountEXT");
            const pfn = tbl(self.dispatch).cmdSetViewportWithCountEXT.?;
            pfn(self.handle, @intCast(viewports.len), viewports.ptr);
        }

        /// `vkCmdSetScissorWithCountEXT`
        pub inline fn cmdSetScissorWithCountEXT(self: @This(), scissors: []const raw.Rect2D) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetScissorWithCountEXT", "vkCmdSetScissorWithCountEXT");
            const pfn = tbl(self.dispatch).cmdSetScissorWithCountEXT.?;
            pfn(self.handle, @intCast(scissors.len), scissors.ptr);
        }

        /// `vkCmdBindVertexBuffers2EXT`
        pub fn cmdBindVertexBuffers2EXT(self: @This(), first_binding: u32, buffers: []const raw.Buffer, offsets: []const raw.DeviceSize, sizes: ?[]const raw.DeviceSize, strides: ?[]const raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindVertexBuffers2EXT", "vkCmdBindVertexBuffers2EXT");
            const pfn = tbl(self.dispatch).cmdBindVertexBuffers2EXT.?;
            std.debug.assert(offsets.len == buffers.len);
            if (sizes) |v| std.debug.assert(v.len == buffers.len);
            if (strides) |v| std.debug.assert(v.len == buffers.len);
            const sizes_ptr = if (sizes) |v| v.ptr else null;
            const strides_ptr = if (strides) |v| v.ptr else null;
            pfn(self.handle, first_binding, @intCast(buffers.len), buffers.ptr, offsets.ptr, sizes_ptr, strides_ptr);
        }

        /// `vkCmdSetDepthTestEnableEXT`
        pub inline fn cmdSetDepthTestEnableEXT(self: @This(), depth_test_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthTestEnableEXT", "vkCmdSetDepthTestEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthTestEnableEXT.?;
            pfn(self.handle, @intFromBool(depth_test_enable));
        }

        /// `vkCmdSetDepthWriteEnableEXT`
        pub inline fn cmdSetDepthWriteEnableEXT(self: @This(), depth_write_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthWriteEnableEXT", "vkCmdSetDepthWriteEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthWriteEnableEXT.?;
            pfn(self.handle, @intFromBool(depth_write_enable));
        }

        /// `vkCmdSetDepthCompareOpEXT`
        pub inline fn cmdSetDepthCompareOpEXT(self: @This(), depth_compare_op: raw.CompareOp) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthCompareOpEXT", "vkCmdSetDepthCompareOpEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthCompareOpEXT.?;
            pfn(self.handle, depth_compare_op);
        }

        /// `vkCmdSetDepthBoundsTestEnableEXT`
        pub inline fn cmdSetDepthBoundsTestEnableEXT(self: @This(), depth_bounds_test_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthBoundsTestEnableEXT", "vkCmdSetDepthBoundsTestEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthBoundsTestEnableEXT.?;
            pfn(self.handle, @intFromBool(depth_bounds_test_enable));
        }

        /// `vkCmdSetStencilTestEnableEXT`
        pub inline fn cmdSetStencilTestEnableEXT(self: @This(), stencil_test_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetStencilTestEnableEXT", "vkCmdSetStencilTestEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetStencilTestEnableEXT.?;
            pfn(self.handle, @intFromBool(stencil_test_enable));
        }

        /// `vkCmdSetStencilOpEXT`
        pub inline fn cmdSetStencilOpEXT(self: @This(), face_mask: raw.StencilFaceFlags, fail_op: raw.StencilOp, pass_op: raw.StencilOp, depth_fail_op: raw.StencilOp, compare_op: raw.CompareOp) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetStencilOpEXT", "vkCmdSetStencilOpEXT");
            const pfn = tbl(self.dispatch).cmdSetStencilOpEXT.?;
            pfn(self.handle, face_mask, fail_op, pass_op, depth_fail_op, compare_op);
        }

        /// `vkCmdPreprocessGeneratedCommandsNV`
        pub inline fn cmdPreprocessGeneratedCommandsNV(self: @This(), generated_commands_info: *const raw.GeneratedCommandsInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPreprocessGeneratedCommandsNV", "vkCmdPreprocessGeneratedCommandsNV");
            const pfn = tbl(self.dispatch).cmdPreprocessGeneratedCommandsNV.?;
            pfn(self.handle, generated_commands_info);
        }

        /// `vkCmdExecuteGeneratedCommandsNV`
        pub inline fn cmdExecuteGeneratedCommandsNV(self: @This(), is_preprocessed: bool, generated_commands_info: *const raw.GeneratedCommandsInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdExecuteGeneratedCommandsNV", "vkCmdExecuteGeneratedCommandsNV");
            const pfn = tbl(self.dispatch).cmdExecuteGeneratedCommandsNV.?;
            pfn(self.handle, @intFromBool(is_preprocessed), generated_commands_info);
        }

        /// `vkCmdBindPipelineShaderGroupNV`
        pub inline fn cmdBindPipelineShaderGroupNV(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, pipeline: raw.Pipeline, group_index: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindPipelineShaderGroupNV", "vkCmdBindPipelineShaderGroupNV");
            const pfn = tbl(self.dispatch).cmdBindPipelineShaderGroupNV.?;
            pfn(self.handle, pipeline_bind_point, pipeline, group_index);
        }

        /// `vkCmdSetDepthBias2EXT`
        pub inline fn cmdSetDepthBias2EXT(self: @This(), depth_bias_info: *const raw.DepthBiasInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthBias2EXT", "vkCmdSetDepthBias2EXT");
            const pfn = tbl(self.dispatch).cmdSetDepthBias2EXT.?;
            pfn(self.handle, depth_bias_info);
        }

        /// `vkCmdEncodeVideoKHR`
        pub inline fn cmdEncodeVideoKHR(self: @This(), encode_info: *const raw.VideoEncodeInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEncodeVideoKHR", "vkCmdEncodeVideoKHR");
            const pfn = tbl(self.dispatch).cmdEncodeVideoKHR.?;
            pfn(self.handle, encode_info);
        }

        /// `vkCmdCudaLaunchKernelNV`
        pub inline fn cmdCudaLaunchKernelNV(self: @This(), launch_info: *const raw.CudaLaunchInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCudaLaunchKernelNV", "vkCmdCudaLaunchKernelNV");
            const pfn = tbl(self.dispatch).cmdCudaLaunchKernelNV.?;
            pfn(self.handle, launch_info);
        }

        /// `vkCmdDispatchTileQCOM`
        pub inline fn cmdDispatchTileQCOM(self: @This(), dispatch_tile_info: *const raw.DispatchTileInfoQCOM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchTileQCOM", "vkCmdDispatchTileQCOM");
            const pfn = tbl(self.dispatch).cmdDispatchTileQCOM.?;
            pfn(self.handle, dispatch_tile_info);
        }

        /// `vkCmdBeginPerTileExecutionQCOM`
        pub inline fn cmdBeginPerTileExecutionQCOM(self: @This(), per_tile_begin_info: *const raw.PerTileBeginInfoQCOM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginPerTileExecutionQCOM", "vkCmdBeginPerTileExecutionQCOM");
            const pfn = tbl(self.dispatch).cmdBeginPerTileExecutionQCOM.?;
            pfn(self.handle, per_tile_begin_info);
        }

        /// `vkCmdEndPerTileExecutionQCOM`
        pub inline fn cmdEndPerTileExecutionQCOM(self: @This(), per_tile_end_info: *const raw.PerTileEndInfoQCOM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndPerTileExecutionQCOM", "vkCmdEndPerTileExecutionQCOM");
            const pfn = tbl(self.dispatch).cmdEndPerTileExecutionQCOM.?;
            pfn(self.handle, per_tile_end_info);
        }

        /// `vkCmdSetEvent2KHR`
        pub inline fn cmdSetEvent2KHR(self: @This(), event: raw.Event, dependency_info: *const raw.DependencyInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetEvent2KHR", "vkCmdSetEvent2KHR");
            const pfn = tbl(self.dispatch).cmdSetEvent2KHR.?;
            pfn(self.handle, event, dependency_info);
        }

        /// `vkCmdResetEvent2KHR`
        pub inline fn cmdResetEvent2KHR(self: @This(), event: raw.Event, stage_mask: raw.PipelineStageFlags2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdResetEvent2KHR", "vkCmdResetEvent2KHR");
            const pfn = tbl(self.dispatch).cmdResetEvent2KHR.?;
            pfn(self.handle, event, stage_mask);
        }

        /// `vkCmdWaitEvents2KHR`
        pub fn cmdWaitEvents2KHR(self: @This(), events: []const raw.Event, dependency_infos: []const raw.DependencyInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWaitEvents2KHR", "vkCmdWaitEvents2KHR");
            const pfn = tbl(self.dispatch).cmdWaitEvents2KHR.?;
            std.debug.assert(dependency_infos.len == events.len);
            pfn(self.handle, @intCast(events.len), events.ptr, dependency_infos.ptr);
        }

        /// `vkCmdPipelineBarrier2KHR`
        pub inline fn cmdPipelineBarrier2KHR(self: @This(), dependency_info: *const raw.DependencyInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPipelineBarrier2KHR", "vkCmdPipelineBarrier2KHR");
            const pfn = tbl(self.dispatch).cmdPipelineBarrier2KHR.?;
            pfn(self.handle, dependency_info);
        }

        /// `vkCmdWriteTimestamp2KHR`
        pub inline fn cmdWriteTimestamp2KHR(self: @This(), stage: raw.PipelineStageFlags2, query_pool: raw.QueryPool, query: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteTimestamp2KHR", "vkCmdWriteTimestamp2KHR");
            const pfn = tbl(self.dispatch).cmdWriteTimestamp2KHR.?;
            pfn(self.handle, stage, query_pool, query);
        }

        /// `vkCmdBindDescriptorBuffersEXT`
        pub inline fn cmdBindDescriptorBuffersEXT(self: @This(), binding_infos: []const raw.DescriptorBufferBindingInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindDescriptorBuffersEXT", "vkCmdBindDescriptorBuffersEXT");
            const pfn = tbl(self.dispatch).cmdBindDescriptorBuffersEXT.?;
            pfn(self.handle, @intCast(binding_infos.len), binding_infos.ptr);
        }

        /// `vkCmdSetDescriptorBufferOffsetsEXT`
        pub fn cmdSetDescriptorBufferOffsetsEXT(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, layout: raw.PipelineLayout, first_set: u32, buffer_indices: []const u32, offsets: []const raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDescriptorBufferOffsetsEXT", "vkCmdSetDescriptorBufferOffsetsEXT");
            const pfn = tbl(self.dispatch).cmdSetDescriptorBufferOffsetsEXT.?;
            std.debug.assert(offsets.len == buffer_indices.len);
            pfn(self.handle, pipeline_bind_point, layout, first_set, @intCast(buffer_indices.len), buffer_indices.ptr, offsets.ptr);
        }

        /// `vkCmdBindDescriptorBufferEmbeddedSamplersEXT`
        pub inline fn cmdBindDescriptorBufferEmbeddedSamplersEXT(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, layout: raw.PipelineLayout, set: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindDescriptorBufferEmbeddedSamplersEXT", "vkCmdBindDescriptorBufferEmbeddedSamplersEXT");
            const pfn = tbl(self.dispatch).cmdBindDescriptorBufferEmbeddedSamplersEXT.?;
            pfn(self.handle, pipeline_bind_point, layout, set);
        }

        /// `vkCmdBindIndexBuffer3KHR`
        pub inline fn cmdBindIndexBuffer3KHR(self: @This(), info: *const raw.BindIndexBuffer3InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindIndexBuffer3KHR", "vkCmdBindIndexBuffer3KHR");
            const pfn = tbl(self.dispatch).cmdBindIndexBuffer3KHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdBindVertexBuffers3KHR`
        pub inline fn cmdBindVertexBuffers3KHR(self: @This(), first_binding: u32, binding_infos: []const raw.BindVertexBuffer3InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindVertexBuffers3KHR", "vkCmdBindVertexBuffers3KHR");
            const pfn = tbl(self.dispatch).cmdBindVertexBuffers3KHR.?;
            pfn(self.handle, first_binding, @intCast(binding_infos.len), binding_infos.ptr);
        }

        /// `vkCmdDrawIndirect2KHR`
        pub inline fn cmdDrawIndirect2KHR(self: @This(), info: *const raw.DrawIndirect2InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirect2KHR", "vkCmdDrawIndirect2KHR");
            const pfn = tbl(self.dispatch).cmdDrawIndirect2KHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdDrawIndexedIndirect2KHR`
        pub inline fn cmdDrawIndexedIndirect2KHR(self: @This(), info: *const raw.DrawIndirect2InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndexedIndirect2KHR", "vkCmdDrawIndexedIndirect2KHR");
            const pfn = tbl(self.dispatch).cmdDrawIndexedIndirect2KHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdDispatchIndirect2KHR`
        pub inline fn cmdDispatchIndirect2KHR(self: @This(), info: *const raw.DispatchIndirect2InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchIndirect2KHR", "vkCmdDispatchIndirect2KHR");
            const pfn = tbl(self.dispatch).cmdDispatchIndirect2KHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdCopyMemoryKHR`
        pub inline fn cmdCopyMemoryKHR(self: @This(), copy_memory_info: ?*const raw.CopyDeviceMemoryInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryKHR", "vkCmdCopyMemoryKHR");
            const pfn = tbl(self.dispatch).cmdCopyMemoryKHR.?;
            pfn(self.handle, copy_memory_info);
        }

        /// `vkCmdCopyMemoryToImageKHR`
        pub inline fn cmdCopyMemoryToImageKHR(self: @This(), copy_memory_info: ?*const raw.CopyDeviceMemoryImageInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryToImageKHR", "vkCmdCopyMemoryToImageKHR");
            const pfn = tbl(self.dispatch).cmdCopyMemoryToImageKHR.?;
            pfn(self.handle, copy_memory_info);
        }

        /// `vkCmdCopyImageToMemoryKHR`
        pub inline fn cmdCopyImageToMemoryKHR(self: @This(), copy_memory_info: ?*const raw.CopyDeviceMemoryImageInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyImageToMemoryKHR", "vkCmdCopyImageToMemoryKHR");
            const pfn = tbl(self.dispatch).cmdCopyImageToMemoryKHR.?;
            pfn(self.handle, copy_memory_info);
        }

        /// `vkCmdUpdateMemoryKHR`
        pub inline fn cmdUpdateMemoryKHR(self: @This(), dst_range: *const raw.DeviceAddressRangeKHR, dst_flags: raw.AddressCommandFlagsKHR, data: []const u8) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdUpdateMemoryKHR", "vkCmdUpdateMemoryKHR");
            const pfn = tbl(self.dispatch).cmdUpdateMemoryKHR.?;
            pfn(self.handle, dst_range, dst_flags, @intCast(data.len), @ptrCast(data.ptr));
        }

        /// `vkCmdFillMemoryKHR`
        pub inline fn cmdFillMemoryKHR(self: @This(), dst_range: *const raw.DeviceAddressRangeKHR, dst_flags: raw.AddressCommandFlagsKHR, data: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdFillMemoryKHR", "vkCmdFillMemoryKHR");
            const pfn = tbl(self.dispatch).cmdFillMemoryKHR.?;
            pfn(self.handle, dst_range, dst_flags, data);
        }

        /// `vkCmdCopyQueryPoolResultsToMemoryKHR`
        pub inline fn cmdCopyQueryPoolResultsToMemoryKHR(self: @This(), query_pool: raw.QueryPool, first_query: u32, query_count: u32, dst_range: *const raw.StridedDeviceAddressRangeKHR, dst_flags: raw.AddressCommandFlagsKHR, query_result_flags: raw.QueryResultFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyQueryPoolResultsToMemoryKHR", "vkCmdCopyQueryPoolResultsToMemoryKHR");
            const pfn = tbl(self.dispatch).cmdCopyQueryPoolResultsToMemoryKHR.?;
            pfn(self.handle, query_pool, first_query, query_count, dst_range, dst_flags, query_result_flags);
        }

        /// `vkCmdDrawIndirectCount2KHR`
        pub inline fn cmdDrawIndirectCount2KHR(self: @This(), info: *const raw.DrawIndirectCount2InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirectCount2KHR", "vkCmdDrawIndirectCount2KHR");
            const pfn = tbl(self.dispatch).cmdDrawIndirectCount2KHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdDrawIndexedIndirectCount2KHR`
        pub inline fn cmdDrawIndexedIndirectCount2KHR(self: @This(), info: *const raw.DrawIndirectCount2InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndexedIndirectCount2KHR", "vkCmdDrawIndexedIndirectCount2KHR");
            const pfn = tbl(self.dispatch).cmdDrawIndexedIndirectCount2KHR.?;
            pfn(self.handle, info);
        }

        /// `vkCmdBeginConditionalRendering2EXT`
        pub inline fn cmdBeginConditionalRendering2EXT(self: @This(), conditional_rendering_begin: *const raw.ConditionalRenderingBeginInfo2EXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginConditionalRendering2EXT", "vkCmdBeginConditionalRendering2EXT");
            const pfn = tbl(self.dispatch).cmdBeginConditionalRendering2EXT.?;
            pfn(self.handle, conditional_rendering_begin);
        }

        /// `vkCmdBindTransformFeedbackBuffers2EXT`
        pub fn cmdBindTransformFeedbackBuffers2EXT(self: @This(), first_binding: u32, binding_infos: ?[]const raw.BindTransformFeedbackBuffer2InfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindTransformFeedbackBuffers2EXT", "vkCmdBindTransformFeedbackBuffers2EXT");
            const pfn = tbl(self.dispatch).cmdBindTransformFeedbackBuffers2EXT.?;
            const binding_infos_ptr = if (binding_infos) |v| v.ptr else null;
            pfn(self.handle, first_binding, @intCast(if (binding_infos) |v| v.len else 0), binding_infos_ptr);
        }

        /// `vkCmdBeginTransformFeedback2EXT`
        pub fn cmdBeginTransformFeedback2EXT(self: @This(), first_counter_range: u32, counter_infos: ?[]const raw.BindTransformFeedbackBuffer2InfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginTransformFeedback2EXT", "vkCmdBeginTransformFeedback2EXT");
            const pfn = tbl(self.dispatch).cmdBeginTransformFeedback2EXT.?;
            const counter_infos_ptr = if (counter_infos) |v| v.ptr else null;
            pfn(self.handle, first_counter_range, @intCast(if (counter_infos) |v| v.len else 0), counter_infos_ptr);
        }

        /// `vkCmdEndTransformFeedback2EXT`
        pub fn cmdEndTransformFeedback2EXT(self: @This(), first_counter_range: u32, counter_infos: ?[]const raw.BindTransformFeedbackBuffer2InfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndTransformFeedback2EXT", "vkCmdEndTransformFeedback2EXT");
            const pfn = tbl(self.dispatch).cmdEndTransformFeedback2EXT.?;
            const counter_infos_ptr = if (counter_infos) |v| v.ptr else null;
            pfn(self.handle, first_counter_range, @intCast(if (counter_infos) |v| v.len else 0), counter_infos_ptr);
        }

        /// `vkCmdDrawIndirectByteCount2EXT`
        pub inline fn cmdDrawIndirectByteCount2EXT(self: @This(), instance_count: u32, first_instance: u32, counter_info: *const raw.BindTransformFeedbackBuffer2InfoEXT, counter_offset: u32, vertex_stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawIndirectByteCount2EXT", "vkCmdDrawIndirectByteCount2EXT");
            const pfn = tbl(self.dispatch).cmdDrawIndirectByteCount2EXT.?;
            pfn(self.handle, instance_count, first_instance, counter_info, counter_offset, vertex_stride);
        }

        /// `vkCmdDrawMeshTasksIndirect2EXT`
        pub inline fn cmdDrawMeshTasksIndirect2EXT(self: @This(), info: *const raw.DrawIndirect2InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksIndirect2EXT", "vkCmdDrawMeshTasksIndirect2EXT");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksIndirect2EXT.?;
            pfn(self.handle, info);
        }

        /// `vkCmdDrawMeshTasksIndirectCount2EXT`
        pub inline fn cmdDrawMeshTasksIndirectCount2EXT(self: @This(), info: *const raw.DrawIndirectCount2InfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksIndirectCount2EXT", "vkCmdDrawMeshTasksIndirectCount2EXT");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksIndirectCount2EXT.?;
            pfn(self.handle, info);
        }

        /// `vkCmdWriteMarkerToMemoryAMD`
        pub inline fn cmdWriteMarkerToMemoryAMD(self: @This(), info: *const raw.MemoryMarkerInfoAMD) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteMarkerToMemoryAMD", "vkCmdWriteMarkerToMemoryAMD");
            const pfn = tbl(self.dispatch).cmdWriteMarkerToMemoryAMD.?;
            pfn(self.handle, info);
        }

        /// `vkCmdSetFragmentShadingRateEnumNV`
        pub inline fn cmdSetFragmentShadingRateEnumNV(self: @This(), shading_rate: raw.FragmentShadingRateNV, combiner_ops: [2]raw.FragmentShadingRateCombinerOpKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetFragmentShadingRateEnumNV", "vkCmdSetFragmentShadingRateEnumNV");
            const pfn = tbl(self.dispatch).cmdSetFragmentShadingRateEnumNV.?;
            pfn(self.handle, shading_rate, combiner_ops);
        }

        /// `vkCmdDrawMeshTasksEXT`
        pub inline fn cmdDrawMeshTasksEXT(self: @This(), group_count_x: u32, group_count_y: u32, group_count_z: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksEXT", "vkCmdDrawMeshTasksEXT");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksEXT.?;
            pfn(self.handle, group_count_x, group_count_y, group_count_z);
        }

        /// `vkCmdDrawMeshTasksIndirectEXT`
        pub inline fn cmdDrawMeshTasksIndirectEXT(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksIndirectEXT", "vkCmdDrawMeshTasksIndirectEXT");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksIndirectEXT.?;
            pfn(self.handle, buffer, offset, draw_count, stride);
        }

        /// `vkCmdDrawMeshTasksIndirectCountEXT`
        pub inline fn cmdDrawMeshTasksIndirectCountEXT(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, count_buffer: raw.Buffer, count_buffer_offset: raw.DeviceSize, max_draw_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMeshTasksIndirectCountEXT", "vkCmdDrawMeshTasksIndirectCountEXT");
            const pfn = tbl(self.dispatch).cmdDrawMeshTasksIndirectCountEXT.?;
            pfn(self.handle, buffer, offset, count_buffer, count_buffer_offset, max_draw_count, stride);
        }

        /// `vkCmdCopyBuffer2KHR`
        pub inline fn cmdCopyBuffer2KHR(self: @This(), copy_buffer_info: *const raw.CopyBufferInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyBuffer2KHR", "vkCmdCopyBuffer2KHR");
            const pfn = tbl(self.dispatch).cmdCopyBuffer2KHR.?;
            pfn(self.handle, copy_buffer_info);
        }

        /// `vkCmdCopyImage2KHR`
        pub inline fn cmdCopyImage2KHR(self: @This(), copy_image_info: *const raw.CopyImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyImage2KHR", "vkCmdCopyImage2KHR");
            const pfn = tbl(self.dispatch).cmdCopyImage2KHR.?;
            pfn(self.handle, copy_image_info);
        }

        /// `vkCmdCopyBufferToImage2KHR`
        pub inline fn cmdCopyBufferToImage2KHR(self: @This(), copy_buffer_to_image_info: *const raw.CopyBufferToImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyBufferToImage2KHR", "vkCmdCopyBufferToImage2KHR");
            const pfn = tbl(self.dispatch).cmdCopyBufferToImage2KHR.?;
            pfn(self.handle, copy_buffer_to_image_info);
        }

        /// `vkCmdCopyImageToBuffer2KHR`
        pub inline fn cmdCopyImageToBuffer2KHR(self: @This(), copy_image_to_buffer_info: *const raw.CopyImageToBufferInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyImageToBuffer2KHR", "vkCmdCopyImageToBuffer2KHR");
            const pfn = tbl(self.dispatch).cmdCopyImageToBuffer2KHR.?;
            pfn(self.handle, copy_image_to_buffer_info);
        }

        /// `vkCmdBlitImage2KHR`
        pub inline fn cmdBlitImage2KHR(self: @This(), blit_image_info: *const raw.BlitImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBlitImage2KHR", "vkCmdBlitImage2KHR");
            const pfn = tbl(self.dispatch).cmdBlitImage2KHR.?;
            pfn(self.handle, blit_image_info);
        }

        /// `vkCmdResolveImage2KHR`
        pub inline fn cmdResolveImage2KHR(self: @This(), resolve_image_info: *const raw.ResolveImageInfo2) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdResolveImage2KHR", "vkCmdResolveImage2KHR");
            const pfn = tbl(self.dispatch).cmdResolveImage2KHR.?;
            pfn(self.handle, resolve_image_info);
        }

        /// `vkCmdSetVertexInputEXT`
        pub inline fn cmdSetVertexInputEXT(self: @This(), vertex_binding_descriptions: []const raw.VertexInputBindingDescription2EXT, vertex_attribute_descriptions: []const raw.VertexInputAttributeDescription2EXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetVertexInputEXT", "vkCmdSetVertexInputEXT");
            const pfn = tbl(self.dispatch).cmdSetVertexInputEXT.?;
            pfn(self.handle, @intCast(vertex_binding_descriptions.len), vertex_binding_descriptions.ptr, @intCast(vertex_attribute_descriptions.len), vertex_attribute_descriptions.ptr);
        }

        /// `vkCmdSubpassShadingHUAWEI`
        pub inline fn cmdSubpassShadingHUAWEI(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSubpassShadingHUAWEI", "vkCmdSubpassShadingHUAWEI");
            const pfn = tbl(self.dispatch).cmdSubpassShadingHUAWEI.?;
            pfn(self.handle);
        }

        /// `vkCmdBindInvocationMaskHUAWEI`
        pub inline fn cmdBindInvocationMaskHUAWEI(self: @This(), image_view: raw.ImageView, image_layout: raw.ImageLayout) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindInvocationMaskHUAWEI", "vkCmdBindInvocationMaskHUAWEI");
            const pfn = tbl(self.dispatch).cmdBindInvocationMaskHUAWEI.?;
            pfn(self.handle, image_view, image_layout);
        }

        /// `vkCmdSetPatchControlPointsEXT`
        pub inline fn cmdSetPatchControlPointsEXT(self: @This(), patch_control_points: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPatchControlPointsEXT", "vkCmdSetPatchControlPointsEXT");
            const pfn = tbl(self.dispatch).cmdSetPatchControlPointsEXT.?;
            pfn(self.handle, patch_control_points);
        }

        /// `vkCmdSetRasterizerDiscardEnableEXT`
        pub inline fn cmdSetRasterizerDiscardEnableEXT(self: @This(), rasterizer_discard_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRasterizerDiscardEnableEXT", "vkCmdSetRasterizerDiscardEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetRasterizerDiscardEnableEXT.?;
            pfn(self.handle, @intFromBool(rasterizer_discard_enable));
        }

        /// `vkCmdSetDepthBiasEnableEXT`
        pub inline fn cmdSetDepthBiasEnableEXT(self: @This(), depth_bias_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthBiasEnableEXT", "vkCmdSetDepthBiasEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthBiasEnableEXT.?;
            pfn(self.handle, @intFromBool(depth_bias_enable));
        }

        /// `vkCmdSetLogicOpEXT`
        pub inline fn cmdSetLogicOpEXT(self: @This(), logic_op: raw.LogicOp) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLogicOpEXT", "vkCmdSetLogicOpEXT");
            const pfn = tbl(self.dispatch).cmdSetLogicOpEXT.?;
            pfn(self.handle, logic_op);
        }

        /// `vkCmdSetPrimitiveRestartEnableEXT`
        pub inline fn cmdSetPrimitiveRestartEnableEXT(self: @This(), primitive_restart_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPrimitiveRestartEnableEXT", "vkCmdSetPrimitiveRestartEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetPrimitiveRestartEnableEXT.?;
            pfn(self.handle, @intFromBool(primitive_restart_enable));
        }

        /// `vkCmdSetColorWriteEnableEXT`
        pub inline fn cmdSetColorWriteEnableEXT(self: @This(), color_write_enables: []const raw.Bool32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetColorWriteEnableEXT", "vkCmdSetColorWriteEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetColorWriteEnableEXT.?;
            pfn(self.handle, @intCast(color_write_enables.len), color_write_enables.ptr);
        }

        /// `vkCmdTraceRaysIndirect2KHR`
        pub inline fn cmdTraceRaysIndirect2KHR(self: @This(), indirect_device_address: raw.DeviceAddress) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdTraceRaysIndirect2KHR", "vkCmdTraceRaysIndirect2KHR");
            const pfn = tbl(self.dispatch).cmdTraceRaysIndirect2KHR.?;
            pfn(self.handle, indirect_device_address);
        }

        /// `vkCmdDrawMultiEXT`
        pub inline fn cmdDrawMultiEXT(self: @This(), vertex_info: []const raw.MultiDrawInfoEXT, instance_count: u32, first_instance: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMultiEXT", "vkCmdDrawMultiEXT");
            const pfn = tbl(self.dispatch).cmdDrawMultiEXT.?;
            pfn(self.handle, @intCast(vertex_info.len), vertex_info.ptr, instance_count, first_instance, stride);
        }

        /// `vkCmdDrawMultiIndexedEXT`
        pub inline fn cmdDrawMultiIndexedEXT(self: @This(), index_info: []const raw.MultiDrawIndexedInfoEXT, instance_count: u32, first_instance: u32, stride: u32, vertex_offset: ?*const i32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawMultiIndexedEXT", "vkCmdDrawMultiIndexedEXT");
            const pfn = tbl(self.dispatch).cmdDrawMultiIndexedEXT.?;
            pfn(self.handle, @intCast(index_info.len), index_info.ptr, instance_count, first_instance, stride, vertex_offset);
        }

        /// `vkCmdBuildMicromapsEXT`
        pub inline fn cmdBuildMicromapsEXT(self: @This(), infos: []const raw.MicromapBuildInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBuildMicromapsEXT", "vkCmdBuildMicromapsEXT");
            const pfn = tbl(self.dispatch).cmdBuildMicromapsEXT.?;
            pfn(self.handle, @intCast(infos.len), infos.ptr);
        }

        /// `vkCmdCopyMicromapEXT`
        pub inline fn cmdCopyMicromapEXT(self: @This(), info: *const raw.CopyMicromapInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMicromapEXT", "vkCmdCopyMicromapEXT");
            const pfn = tbl(self.dispatch).cmdCopyMicromapEXT.?;
            pfn(self.handle, info);
        }

        /// `vkCmdCopyMicromapToMemoryEXT`
        pub inline fn cmdCopyMicromapToMemoryEXT(self: @This(), info: *const raw.CopyMicromapToMemoryInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMicromapToMemoryEXT", "vkCmdCopyMicromapToMemoryEXT");
            const pfn = tbl(self.dispatch).cmdCopyMicromapToMemoryEXT.?;
            pfn(self.handle, info);
        }

        /// `vkCmdCopyMemoryToMicromapEXT`
        pub inline fn cmdCopyMemoryToMicromapEXT(self: @This(), info: *const raw.CopyMemoryToMicromapInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryToMicromapEXT", "vkCmdCopyMemoryToMicromapEXT");
            const pfn = tbl(self.dispatch).cmdCopyMemoryToMicromapEXT.?;
            pfn(self.handle, info);
        }

        /// `vkCmdWriteMicromapsPropertiesEXT`
        pub inline fn cmdWriteMicromapsPropertiesEXT(self: @This(), micromaps: []const raw.MicromapEXT, query_type: raw.QueryType, query_pool: raw.QueryPool, first_query: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdWriteMicromapsPropertiesEXT", "vkCmdWriteMicromapsPropertiesEXT");
            const pfn = tbl(self.dispatch).cmdWriteMicromapsPropertiesEXT.?;
            pfn(self.handle, @intCast(micromaps.len), micromaps.ptr, query_type, query_pool, first_query);
        }

        /// `vkCmdDrawClusterHUAWEI`
        pub inline fn cmdDrawClusterHUAWEI(self: @This(), group_count_x: u32, group_count_y: u32, group_count_z: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawClusterHUAWEI", "vkCmdDrawClusterHUAWEI");
            const pfn = tbl(self.dispatch).cmdDrawClusterHUAWEI.?;
            pfn(self.handle, group_count_x, group_count_y, group_count_z);
        }

        /// `vkCmdDrawClusterIndirectHUAWEI`
        pub inline fn cmdDrawClusterIndirectHUAWEI(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDrawClusterIndirectHUAWEI", "vkCmdDrawClusterIndirectHUAWEI");
            const pfn = tbl(self.dispatch).cmdDrawClusterIndirectHUAWEI.?;
            pfn(self.handle, buffer, offset);
        }

        /// `vkCmdSetDispatchParametersARM`
        pub inline fn cmdSetDispatchParametersARM(self: @This(), dispatch_parameters: *const raw.DispatchParametersARM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDispatchParametersARM", "vkCmdSetDispatchParametersARM");
            const pfn = tbl(self.dispatch).cmdSetDispatchParametersARM.?;
            pfn(self.handle, dispatch_parameters);
        }

        /// `vkCmdCopyMemoryIndirectNV`
        pub inline fn cmdCopyMemoryIndirectNV(self: @This(), copy_buffer_address: raw.DeviceAddress, copy_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryIndirectNV", "vkCmdCopyMemoryIndirectNV");
            const pfn = tbl(self.dispatch).cmdCopyMemoryIndirectNV.?;
            pfn(self.handle, copy_buffer_address, copy_count, stride);
        }

        /// `vkCmdCopyMemoryToImageIndirectNV`
        pub inline fn cmdCopyMemoryToImageIndirectNV(self: @This(), copy_buffer_address: raw.DeviceAddress, stride: u32, dst_image: raw.Image, dst_image_layout: raw.ImageLayout, image_subresources: []const raw.ImageSubresourceLayers) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryToImageIndirectNV", "vkCmdCopyMemoryToImageIndirectNV");
            const pfn = tbl(self.dispatch).cmdCopyMemoryToImageIndirectNV.?;
            pfn(self.handle, copy_buffer_address, @intCast(image_subresources.len), stride, dst_image, dst_image_layout, image_subresources.ptr);
        }

        /// `vkCmdDecompressMemoryNV`
        pub inline fn cmdDecompressMemoryNV(self: @This(), decompress_memory_regions: []const raw.DecompressMemoryRegionNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDecompressMemoryNV", "vkCmdDecompressMemoryNV");
            const pfn = tbl(self.dispatch).cmdDecompressMemoryNV.?;
            pfn(self.handle, @intCast(decompress_memory_regions.len), decompress_memory_regions.ptr);
        }

        /// `vkCmdDecompressMemoryIndirectCountNV`
        pub inline fn cmdDecompressMemoryIndirectCountNV(self: @This(), indirect_commands_address: raw.DeviceAddress, indirect_commands_count_address: raw.DeviceAddress, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDecompressMemoryIndirectCountNV", "vkCmdDecompressMemoryIndirectCountNV");
            const pfn = tbl(self.dispatch).cmdDecompressMemoryIndirectCountNV.?;
            pfn(self.handle, indirect_commands_address, indirect_commands_count_address, stride);
        }

        /// `vkCmdUpdatePipelineIndirectBufferNV`
        pub inline fn cmdUpdatePipelineIndirectBufferNV(self: @This(), pipeline_bind_point: raw.PipelineBindPoint, pipeline: raw.Pipeline) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdUpdatePipelineIndirectBufferNV", "vkCmdUpdatePipelineIndirectBufferNV");
            const pfn = tbl(self.dispatch).cmdUpdatePipelineIndirectBufferNV.?;
            pfn(self.handle, pipeline_bind_point, pipeline);
        }

        /// `vkCmdSetDepthClampEnableEXT`
        pub inline fn cmdSetDepthClampEnableEXT(self: @This(), depth_clamp_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthClampEnableEXT", "vkCmdSetDepthClampEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthClampEnableEXT.?;
            pfn(self.handle, @intFromBool(depth_clamp_enable));
        }

        /// `vkCmdSetPolygonModeEXT`
        pub inline fn cmdSetPolygonModeEXT(self: @This(), polygon_mode: raw.PolygonMode) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPolygonModeEXT", "vkCmdSetPolygonModeEXT");
            const pfn = tbl(self.dispatch).cmdSetPolygonModeEXT.?;
            pfn(self.handle, polygon_mode);
        }

        /// `vkCmdSetRasterizationSamplesEXT`
        pub inline fn cmdSetRasterizationSamplesEXT(self: @This(), rasterization_samples: raw.SampleCountFlagBits) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRasterizationSamplesEXT", "vkCmdSetRasterizationSamplesEXT");
            const pfn = tbl(self.dispatch).cmdSetRasterizationSamplesEXT.?;
            pfn(self.handle, rasterization_samples);
        }

        /// `vkCmdSetSampleMaskEXT`
        pub inline fn cmdSetSampleMaskEXT(self: @This(), samples: raw.SampleCountFlagBits, sample_mask: ?[*]const raw.SampleMask) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetSampleMaskEXT", "vkCmdSetSampleMaskEXT");
            const pfn = tbl(self.dispatch).cmdSetSampleMaskEXT.?;
            pfn(self.handle, samples, sample_mask);
        }

        /// `vkCmdSetAlphaToCoverageEnableEXT`
        pub inline fn cmdSetAlphaToCoverageEnableEXT(self: @This(), alpha_to_coverage_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetAlphaToCoverageEnableEXT", "vkCmdSetAlphaToCoverageEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetAlphaToCoverageEnableEXT.?;
            pfn(self.handle, @intFromBool(alpha_to_coverage_enable));
        }

        /// `vkCmdSetAlphaToOneEnableEXT`
        pub inline fn cmdSetAlphaToOneEnableEXT(self: @This(), alpha_to_one_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetAlphaToOneEnableEXT", "vkCmdSetAlphaToOneEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetAlphaToOneEnableEXT.?;
            pfn(self.handle, @intFromBool(alpha_to_one_enable));
        }

        /// `vkCmdSetLogicOpEnableEXT`
        pub inline fn cmdSetLogicOpEnableEXT(self: @This(), logic_op_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLogicOpEnableEXT", "vkCmdSetLogicOpEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetLogicOpEnableEXT.?;
            pfn(self.handle, @intFromBool(logic_op_enable));
        }

        /// `vkCmdSetColorBlendEnableEXT`
        pub inline fn cmdSetColorBlendEnableEXT(self: @This(), first_attachment: u32, color_blend_enables: []const raw.Bool32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetColorBlendEnableEXT", "vkCmdSetColorBlendEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetColorBlendEnableEXT.?;
            pfn(self.handle, first_attachment, @intCast(color_blend_enables.len), color_blend_enables.ptr);
        }

        /// `vkCmdSetColorBlendEquationEXT`
        pub inline fn cmdSetColorBlendEquationEXT(self: @This(), first_attachment: u32, color_blend_equations: []const raw.ColorBlendEquationEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetColorBlendEquationEXT", "vkCmdSetColorBlendEquationEXT");
            const pfn = tbl(self.dispatch).cmdSetColorBlendEquationEXT.?;
            pfn(self.handle, first_attachment, @intCast(color_blend_equations.len), color_blend_equations.ptr);
        }

        /// `vkCmdSetColorWriteMaskEXT`
        pub inline fn cmdSetColorWriteMaskEXT(self: @This(), first_attachment: u32, color_write_masks: []const raw.ColorComponentFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetColorWriteMaskEXT", "vkCmdSetColorWriteMaskEXT");
            const pfn = tbl(self.dispatch).cmdSetColorWriteMaskEXT.?;
            pfn(self.handle, first_attachment, @intCast(color_write_masks.len), color_write_masks.ptr);
        }

        /// `vkCmdSetTessellationDomainOriginEXT`
        pub inline fn cmdSetTessellationDomainOriginEXT(self: @This(), domain_origin: raw.TessellationDomainOrigin) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetTessellationDomainOriginEXT", "vkCmdSetTessellationDomainOriginEXT");
            const pfn = tbl(self.dispatch).cmdSetTessellationDomainOriginEXT.?;
            pfn(self.handle, domain_origin);
        }

        /// `vkCmdSetRasterizationStreamEXT`
        pub inline fn cmdSetRasterizationStreamEXT(self: @This(), rasterization_stream: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRasterizationStreamEXT", "vkCmdSetRasterizationStreamEXT");
            const pfn = tbl(self.dispatch).cmdSetRasterizationStreamEXT.?;
            pfn(self.handle, rasterization_stream);
        }

        /// `vkCmdSetConservativeRasterizationModeEXT`
        pub inline fn cmdSetConservativeRasterizationModeEXT(self: @This(), conservative_rasterization_mode: raw.ConservativeRasterizationModeEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetConservativeRasterizationModeEXT", "vkCmdSetConservativeRasterizationModeEXT");
            const pfn = tbl(self.dispatch).cmdSetConservativeRasterizationModeEXT.?;
            pfn(self.handle, conservative_rasterization_mode);
        }

        /// `vkCmdSetExtraPrimitiveOverestimationSizeEXT`
        pub inline fn cmdSetExtraPrimitiveOverestimationSizeEXT(self: @This(), extra_primitive_overestimation_size: f32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetExtraPrimitiveOverestimationSizeEXT", "vkCmdSetExtraPrimitiveOverestimationSizeEXT");
            const pfn = tbl(self.dispatch).cmdSetExtraPrimitiveOverestimationSizeEXT.?;
            pfn(self.handle, extra_primitive_overestimation_size);
        }

        /// `vkCmdSetDepthClipEnableEXT`
        pub inline fn cmdSetDepthClipEnableEXT(self: @This(), depth_clip_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthClipEnableEXT", "vkCmdSetDepthClipEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthClipEnableEXT.?;
            pfn(self.handle, @intFromBool(depth_clip_enable));
        }

        /// `vkCmdSetSampleLocationsEnableEXT`
        pub inline fn cmdSetSampleLocationsEnableEXT(self: @This(), sample_locations_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetSampleLocationsEnableEXT", "vkCmdSetSampleLocationsEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetSampleLocationsEnableEXT.?;
            pfn(self.handle, @intFromBool(sample_locations_enable));
        }

        /// `vkCmdSetColorBlendAdvancedEXT`
        pub inline fn cmdSetColorBlendAdvancedEXT(self: @This(), first_attachment: u32, color_blend_advanced: []const raw.ColorBlendAdvancedEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetColorBlendAdvancedEXT", "vkCmdSetColorBlendAdvancedEXT");
            const pfn = tbl(self.dispatch).cmdSetColorBlendAdvancedEXT.?;
            pfn(self.handle, first_attachment, @intCast(color_blend_advanced.len), color_blend_advanced.ptr);
        }

        /// `vkCmdSetProvokingVertexModeEXT`
        pub inline fn cmdSetProvokingVertexModeEXT(self: @This(), provoking_vertex_mode: raw.ProvokingVertexModeEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetProvokingVertexModeEXT", "vkCmdSetProvokingVertexModeEXT");
            const pfn = tbl(self.dispatch).cmdSetProvokingVertexModeEXT.?;
            pfn(self.handle, provoking_vertex_mode);
        }

        /// `vkCmdSetLineRasterizationModeEXT`
        pub inline fn cmdSetLineRasterizationModeEXT(self: @This(), line_rasterization_mode: raw.LineRasterizationModeEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLineRasterizationModeEXT", "vkCmdSetLineRasterizationModeEXT");
            const pfn = tbl(self.dispatch).cmdSetLineRasterizationModeEXT.?;
            pfn(self.handle, line_rasterization_mode);
        }

        /// `vkCmdSetLineStippleEnableEXT`
        pub inline fn cmdSetLineStippleEnableEXT(self: @This(), stippled_line_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLineStippleEnableEXT", "vkCmdSetLineStippleEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetLineStippleEnableEXT.?;
            pfn(self.handle, @intFromBool(stippled_line_enable));
        }

        /// `vkCmdSetDepthClipNegativeOneToOneEXT`
        pub inline fn cmdSetDepthClipNegativeOneToOneEXT(self: @This(), negative_one_to_one: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthClipNegativeOneToOneEXT", "vkCmdSetDepthClipNegativeOneToOneEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthClipNegativeOneToOneEXT.?;
            pfn(self.handle, @intFromBool(negative_one_to_one));
        }

        /// `vkCmdSetViewportWScalingEnableNV`
        pub inline fn cmdSetViewportWScalingEnableNV(self: @This(), viewport_w_scaling_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetViewportWScalingEnableNV", "vkCmdSetViewportWScalingEnableNV");
            const pfn = tbl(self.dispatch).cmdSetViewportWScalingEnableNV.?;
            pfn(self.handle, @intFromBool(viewport_w_scaling_enable));
        }

        /// `vkCmdSetViewportSwizzleNV`
        pub inline fn cmdSetViewportSwizzleNV(self: @This(), first_viewport: u32, viewport_swizzles: []const raw.ViewportSwizzleNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetViewportSwizzleNV", "vkCmdSetViewportSwizzleNV");
            const pfn = tbl(self.dispatch).cmdSetViewportSwizzleNV.?;
            pfn(self.handle, first_viewport, @intCast(viewport_swizzles.len), viewport_swizzles.ptr);
        }

        /// `vkCmdSetCoverageToColorEnableNV`
        pub inline fn cmdSetCoverageToColorEnableNV(self: @This(), coverage_to_color_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCoverageToColorEnableNV", "vkCmdSetCoverageToColorEnableNV");
            const pfn = tbl(self.dispatch).cmdSetCoverageToColorEnableNV.?;
            pfn(self.handle, @intFromBool(coverage_to_color_enable));
        }

        /// `vkCmdSetCoverageToColorLocationNV`
        pub inline fn cmdSetCoverageToColorLocationNV(self: @This(), coverage_to_color_location: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCoverageToColorLocationNV", "vkCmdSetCoverageToColorLocationNV");
            const pfn = tbl(self.dispatch).cmdSetCoverageToColorLocationNV.?;
            pfn(self.handle, coverage_to_color_location);
        }

        /// `vkCmdSetCoverageModulationModeNV`
        pub inline fn cmdSetCoverageModulationModeNV(self: @This(), coverage_modulation_mode: raw.CoverageModulationModeNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCoverageModulationModeNV", "vkCmdSetCoverageModulationModeNV");
            const pfn = tbl(self.dispatch).cmdSetCoverageModulationModeNV.?;
            pfn(self.handle, coverage_modulation_mode);
        }

        /// `vkCmdSetCoverageModulationTableEnableNV`
        pub inline fn cmdSetCoverageModulationTableEnableNV(self: @This(), coverage_modulation_table_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCoverageModulationTableEnableNV", "vkCmdSetCoverageModulationTableEnableNV");
            const pfn = tbl(self.dispatch).cmdSetCoverageModulationTableEnableNV.?;
            pfn(self.handle, @intFromBool(coverage_modulation_table_enable));
        }

        /// `vkCmdSetCoverageModulationTableNV`
        pub inline fn cmdSetCoverageModulationTableNV(self: @This(), coverage_modulation_table: []const f32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCoverageModulationTableNV", "vkCmdSetCoverageModulationTableNV");
            const pfn = tbl(self.dispatch).cmdSetCoverageModulationTableNV.?;
            pfn(self.handle, @intCast(coverage_modulation_table.len), coverage_modulation_table.ptr);
        }

        /// `vkCmdSetShadingRateImageEnableNV`
        pub inline fn cmdSetShadingRateImageEnableNV(self: @This(), shading_rate_image_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetShadingRateImageEnableNV", "vkCmdSetShadingRateImageEnableNV");
            const pfn = tbl(self.dispatch).cmdSetShadingRateImageEnableNV.?;
            pfn(self.handle, @intFromBool(shading_rate_image_enable));
        }

        /// `vkCmdSetRepresentativeFragmentTestEnableNV`
        pub inline fn cmdSetRepresentativeFragmentTestEnableNV(self: @This(), representative_fragment_test_enable: bool) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetRepresentativeFragmentTestEnableNV", "vkCmdSetRepresentativeFragmentTestEnableNV");
            const pfn = tbl(self.dispatch).cmdSetRepresentativeFragmentTestEnableNV.?;
            pfn(self.handle, @intFromBool(representative_fragment_test_enable));
        }

        /// `vkCmdSetCoverageReductionModeNV`
        pub inline fn cmdSetCoverageReductionModeNV(self: @This(), coverage_reduction_mode: raw.CoverageReductionModeNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetCoverageReductionModeNV", "vkCmdSetCoverageReductionModeNV");
            const pfn = tbl(self.dispatch).cmdSetCoverageReductionModeNV.?;
            pfn(self.handle, coverage_reduction_mode);
        }

        /// `vkCmdCopyTensorARM`
        pub inline fn cmdCopyTensorARM(self: @This(), copy_tensor_info: *const raw.CopyTensorInfoARM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyTensorARM", "vkCmdCopyTensorARM");
            const pfn = tbl(self.dispatch).cmdCopyTensorARM.?;
            pfn(self.handle, copy_tensor_info);
        }

        /// `vkCmdOpticalFlowExecuteNV`
        pub inline fn cmdOpticalFlowExecuteNV(self: @This(), session: raw.OpticalFlowSessionNV, execute_info: *const raw.OpticalFlowExecuteInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdOpticalFlowExecuteNV", "vkCmdOpticalFlowExecuteNV");
            const pfn = tbl(self.dispatch).cmdOpticalFlowExecuteNV.?;
            pfn(self.handle, session, execute_info);
        }

        /// `vkCmdBindIndexBuffer2KHR`
        pub inline fn cmdBindIndexBuffer2KHR(self: @This(), buffer: raw.Buffer, offset: raw.DeviceSize, size: raw.DeviceSize, index_type: raw.IndexType) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindIndexBuffer2KHR", "vkCmdBindIndexBuffer2KHR");
            const pfn = tbl(self.dispatch).cmdBindIndexBuffer2KHR.?;
            pfn(self.handle, buffer, offset, size, index_type);
        }

        /// `vkCmdBindShadersEXT`
        pub fn cmdBindShadersEXT(self: @This(), stages: []const raw.ShaderStageFlagBits, shaders: ?[]const raw.ShaderEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindShadersEXT", "vkCmdBindShadersEXT");
            const pfn = tbl(self.dispatch).cmdBindShadersEXT.?;
            if (shaders) |v| std.debug.assert(v.len == stages.len);
            const shaders_ptr = if (shaders) |v| v.ptr else null;
            pfn(self.handle, @intCast(stages.len), stages.ptr, shaders_ptr);
        }

        /// `vkCmdSetDepthClampRangeEXT`
        pub inline fn cmdSetDepthClampRangeEXT(self: @This(), depth_clamp_mode: raw.DepthClampModeEXT, depth_clamp_range: ?*const raw.DepthClampRangeEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDepthClampRangeEXT", "vkCmdSetDepthClampRangeEXT");
            const pfn = tbl(self.dispatch).cmdSetDepthClampRangeEXT.?;
            pfn(self.handle, depth_clamp_mode, depth_clamp_range);
        }

        /// `vkCmdConvertCooperativeVectorMatrixNV`
        pub inline fn cmdConvertCooperativeVectorMatrixNV(self: @This(), infos: []const raw.ConvertCooperativeVectorMatrixInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdConvertCooperativeVectorMatrixNV", "vkCmdConvertCooperativeVectorMatrixNV");
            const pfn = tbl(self.dispatch).cmdConvertCooperativeVectorMatrixNV.?;
            pfn(self.handle, @intCast(infos.len), infos.ptr);
        }

        /// `vkCmdDispatchDataGraphARM`
        pub inline fn cmdDispatchDataGraphARM(self: @This(), session: raw.DataGraphPipelineSessionARM, info: ?*const raw.DataGraphPipelineDispatchInfoARM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDispatchDataGraphARM", "vkCmdDispatchDataGraphARM");
            const pfn = tbl(self.dispatch).cmdDispatchDataGraphARM.?;
            pfn(self.handle, session, info);
        }

        /// `vkCmdSetAttachmentFeedbackLoopEnableEXT`
        pub inline fn cmdSetAttachmentFeedbackLoopEnableEXT(self: @This(), aspect_mask: raw.ImageAspectFlags) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetAttachmentFeedbackLoopEnableEXT", "vkCmdSetAttachmentFeedbackLoopEnableEXT");
            const pfn = tbl(self.dispatch).cmdSetAttachmentFeedbackLoopEnableEXT.?;
            pfn(self.handle, aspect_mask);
        }

        /// `vkCmdSetLineStippleKHR`
        pub inline fn cmdSetLineStippleKHR(self: @This(), line_stipple_factor: u32, line_stipple_pattern: u16) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetLineStippleKHR", "vkCmdSetLineStippleKHR");
            const pfn = tbl(self.dispatch).cmdSetLineStippleKHR.?;
            pfn(self.handle, line_stipple_factor, line_stipple_pattern);
        }

        /// `vkCmdBindDescriptorSets2KHR`
        pub inline fn cmdBindDescriptorSets2KHR(self: @This(), bind_descriptor_sets_info: *const raw.BindDescriptorSetsInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindDescriptorSets2KHR", "vkCmdBindDescriptorSets2KHR");
            const pfn = tbl(self.dispatch).cmdBindDescriptorSets2KHR.?;
            pfn(self.handle, bind_descriptor_sets_info);
        }

        /// `vkCmdPushConstants2KHR`
        pub inline fn cmdPushConstants2KHR(self: @This(), push_constants_info: *const raw.PushConstantsInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushConstants2KHR", "vkCmdPushConstants2KHR");
            const pfn = tbl(self.dispatch).cmdPushConstants2KHR.?;
            pfn(self.handle, push_constants_info);
        }

        /// `vkCmdPushDescriptorSet2KHR`
        pub inline fn cmdPushDescriptorSet2KHR(self: @This(), push_descriptor_set_info: *const raw.PushDescriptorSetInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSet2KHR", "vkCmdPushDescriptorSet2KHR");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSet2KHR.?;
            pfn(self.handle, push_descriptor_set_info);
        }

        /// `vkCmdPushDescriptorSetWithTemplate2KHR`
        pub inline fn cmdPushDescriptorSetWithTemplate2KHR(self: @This(), push_descriptor_set_with_template_info: *const raw.PushDescriptorSetWithTemplateInfo) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPushDescriptorSetWithTemplate2KHR", "vkCmdPushDescriptorSetWithTemplate2KHR");
            const pfn = tbl(self.dispatch).cmdPushDescriptorSetWithTemplate2KHR.?;
            pfn(self.handle, push_descriptor_set_with_template_info);
        }

        /// `vkCmdSetDescriptorBufferOffsets2EXT`
        pub inline fn cmdSetDescriptorBufferOffsets2EXT(self: @This(), set_descriptor_buffer_offsets_info: *const raw.SetDescriptorBufferOffsetsInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetDescriptorBufferOffsets2EXT", "vkCmdSetDescriptorBufferOffsets2EXT");
            const pfn = tbl(self.dispatch).cmdSetDescriptorBufferOffsets2EXT.?;
            pfn(self.handle, set_descriptor_buffer_offsets_info);
        }

        /// `vkCmdBindDescriptorBufferEmbeddedSamplers2EXT`
        pub inline fn cmdBindDescriptorBufferEmbeddedSamplers2EXT(self: @This(), bind_descriptor_buffer_embedded_samplers_info: *const raw.BindDescriptorBufferEmbeddedSamplersInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindDescriptorBufferEmbeddedSamplers2EXT", "vkCmdBindDescriptorBufferEmbeddedSamplers2EXT");
            const pfn = tbl(self.dispatch).cmdBindDescriptorBufferEmbeddedSamplers2EXT.?;
            pfn(self.handle, bind_descriptor_buffer_embedded_samplers_info);
        }

        /// `vkCmdBindTileMemoryQCOM`
        pub inline fn cmdBindTileMemoryQCOM(self: @This(), tile_memory_bind_info: ?*const raw.TileMemoryBindInfoQCOM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBindTileMemoryQCOM", "vkCmdBindTileMemoryQCOM");
            const pfn = tbl(self.dispatch).cmdBindTileMemoryQCOM.?;
            pfn(self.handle, tile_memory_bind_info);
        }

        /// `vkCmdCopyMemoryIndirectKHR`
        pub inline fn cmdCopyMemoryIndirectKHR(self: @This(), copy_memory_indirect_info: *const raw.CopyMemoryIndirectInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryIndirectKHR", "vkCmdCopyMemoryIndirectKHR");
            const pfn = tbl(self.dispatch).cmdCopyMemoryIndirectKHR.?;
            pfn(self.handle, copy_memory_indirect_info);
        }

        /// `vkCmdCopyMemoryToImageIndirectKHR`
        pub inline fn cmdCopyMemoryToImageIndirectKHR(self: @This(), copy_memory_to_image_indirect_info: *const raw.CopyMemoryToImageIndirectInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdCopyMemoryToImageIndirectKHR", "vkCmdCopyMemoryToImageIndirectKHR");
            const pfn = tbl(self.dispatch).cmdCopyMemoryToImageIndirectKHR.?;
            pfn(self.handle, copy_memory_to_image_indirect_info);
        }

        /// `vkCmdDecompressMemoryEXT`
        pub inline fn cmdDecompressMemoryEXT(self: @This(), decompress_memory_info_ext: *const raw.DecompressMemoryInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDecompressMemoryEXT", "vkCmdDecompressMemoryEXT");
            const pfn = tbl(self.dispatch).cmdDecompressMemoryEXT.?;
            pfn(self.handle, decompress_memory_info_ext);
        }

        /// `vkCmdDecompressMemoryIndirectCountEXT`
        pub inline fn cmdDecompressMemoryIndirectCountEXT(self: @This(), decompression_method: raw.MemoryDecompressionMethodFlagsEXT, indirect_commands_address: raw.DeviceAddress, indirect_commands_count_address: raw.DeviceAddress, max_decompression_count: u32, stride: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdDecompressMemoryIndirectCountEXT", "vkCmdDecompressMemoryIndirectCountEXT");
            const pfn = tbl(self.dispatch).cmdDecompressMemoryIndirectCountEXT.?;
            pfn(self.handle, decompression_method, indirect_commands_address, indirect_commands_count_address, max_decompression_count, stride);
        }

        /// `vkCmdBuildClusterAccelerationStructureIndirectNV`
        pub inline fn cmdBuildClusterAccelerationStructureIndirectNV(self: @This(), command_infos: *const raw.ClusterAccelerationStructureCommandsInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBuildClusterAccelerationStructureIndirectNV", "vkCmdBuildClusterAccelerationStructureIndirectNV");
            const pfn = tbl(self.dispatch).cmdBuildClusterAccelerationStructureIndirectNV.?;
            pfn(self.handle, command_infos);
        }

        /// `vkCmdBuildPartitionedAccelerationStructuresNV`
        pub inline fn cmdBuildPartitionedAccelerationStructuresNV(self: @This(), build_info: *const raw.BuildPartitionedAccelerationStructureInfoNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBuildPartitionedAccelerationStructuresNV", "vkCmdBuildPartitionedAccelerationStructuresNV");
            const pfn = tbl(self.dispatch).cmdBuildPartitionedAccelerationStructuresNV.?;
            pfn(self.handle, build_info);
        }

        /// `vkCmdPreprocessGeneratedCommandsEXT`
        pub inline fn cmdPreprocessGeneratedCommandsEXT(self: @This(), generated_commands_info: *const raw.GeneratedCommandsInfoEXT, state_command_buffer: raw.CommandBuffer) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdPreprocessGeneratedCommandsEXT", "vkCmdPreprocessGeneratedCommandsEXT");
            const pfn = tbl(self.dispatch).cmdPreprocessGeneratedCommandsEXT.?;
            pfn(self.handle, generated_commands_info, state_command_buffer);
        }

        /// `vkCmdExecuteGeneratedCommandsEXT`
        pub inline fn cmdExecuteGeneratedCommandsEXT(self: @This(), is_preprocessed: bool, generated_commands_info: *const raw.GeneratedCommandsInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdExecuteGeneratedCommandsEXT", "vkCmdExecuteGeneratedCommandsEXT");
            const pfn = tbl(self.dispatch).cmdExecuteGeneratedCommandsEXT.?;
            pfn(self.handle, @intFromBool(is_preprocessed), generated_commands_info);
        }

        /// `vkCmdBeginShaderInstrumentationARM`
        pub inline fn cmdBeginShaderInstrumentationARM(self: @This(), instrumentation: raw.ShaderInstrumentationARM) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginShaderInstrumentationARM", "vkCmdBeginShaderInstrumentationARM");
            const pfn = tbl(self.dispatch).cmdBeginShaderInstrumentationARM.?;
            pfn(self.handle, instrumentation);
        }

        /// `vkCmdEndShaderInstrumentationARM`
        pub inline fn cmdEndShaderInstrumentationARM(self: @This()) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndShaderInstrumentationARM", "vkCmdEndShaderInstrumentationARM");
            const pfn = tbl(self.dispatch).cmdEndShaderInstrumentationARM.?;
            pfn(self.handle);
        }

        /// `vkCmdEndRendering2EXT`
        pub inline fn cmdEndRendering2EXT(self: @This(), rendering_end_info: ?*const raw.RenderingEndInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndRendering2EXT", "vkCmdEndRendering2EXT");
            const pfn = tbl(self.dispatch).cmdEndRendering2EXT.?;
            pfn(self.handle, rendering_end_info);
        }

        /// `vkCmdBeginCustomResolveEXT`
        pub inline fn cmdBeginCustomResolveEXT(self: @This(), begin_custom_resolve_info: ?*const raw.BeginCustomResolveInfoEXT) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdBeginCustomResolveEXT", "vkCmdBeginCustomResolveEXT");
            const pfn = tbl(self.dispatch).cmdBeginCustomResolveEXT.?;
            pfn(self.handle, begin_custom_resolve_info);
        }

        /// `vkCmdEndRendering2KHR`
        pub inline fn cmdEndRendering2KHR(self: @This(), rendering_end_info: ?*const raw.RenderingEndInfoKHR) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdEndRendering2KHR", "vkCmdEndRendering2KHR");
            const pfn = tbl(self.dispatch).cmdEndRendering2KHR.?;
            pfn(self.handle, rendering_end_info);
        }

        /// `vkCmdSetComputeOccupancyPriorityNV`
        pub inline fn cmdSetComputeOccupancyPriorityNV(self: @This(), parameters: *const raw.ComputeOccupancyPriorityParametersNV) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetComputeOccupancyPriorityNV", "vkCmdSetComputeOccupancyPriorityNV");
            const pfn = tbl(self.dispatch).cmdSetComputeOccupancyPriorityNV.?;
            pfn(self.handle, parameters);
        }

        /// `vkCmdSetPrimitiveRestartIndexEXT`
        pub inline fn cmdSetPrimitiveRestartIndexEXT(self: @This(), primitive_restart_index: u32) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "cmdSetPrimitiveRestartIndexEXT", "vkCmdSetPrimitiveRestartIndexEXT");
            const pfn = tbl(self.dispatch).cmdSetPrimitiveRestartIndexEXT.?;
            pfn(self.handle, primitive_restart_index);
        }
    };
}

pub fn ExternalComputeQueueNV(comptime cfg: Config) type {
    return struct {
        handle: raw.ExternalComputeQueueNV,
        dispatch: *const features.DeviceDispatch(cfg),

        pub const Dispatch = features.DeviceDispatch(cfg);
        pub const config = cfg;

        pub fn init(handle: raw.ExternalComputeQueueNV, dispatch: *const Dispatch) @This() {
            return .{ .handle = handle, .dispatch = dispatch };
        }

        pub inline fn deviceProxy(self: @This(), handle: raw.Device) Device(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn queueProxy(self: @This(), handle: raw.Queue) Queue(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        pub inline fn commandBufferProxy(self: @This(), handle: raw.CommandBuffer) CommandBuffer(cfg) {
            return .{ .handle = handle, .dispatch = self.dispatch };
        }

        /// `vkGetExternalComputeQueueDataNV`
        pub inline fn getExternalComputeQueueDataNV(self: @This(), params: *raw.ExternalComputeQueueDataParamsNV, data: *anyopaque) void {
            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), "getExternalComputeQueueDataNV", "vkGetExternalComputeQueueDataNV");
            const pfn = tbl(self.dispatch).getExternalComputeQueueDataNV.?;
            pfn(self.handle, params, data);
        }
    };
}
