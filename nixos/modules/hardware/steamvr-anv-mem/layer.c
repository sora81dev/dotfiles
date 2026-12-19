/* SteamVR's vrlink encoder only accepts a Vulkan memory type whose flags
 * include HOST_VISIBLE | HOST_COHERENT | HOST_CACHED. ANV on this Arc iGPU
 * (i915) splits those into a write-combined type and a cached type, so the
 * search fails with "Failed to get host visible + host coherent memory type"
 * and SteamVR reports error 499.
 *
 * The cached type is the one vrlink can actually use for bitstream readback.
 * On this LLC iGPU that GPU-write/CPU-read path is coherent in practice; ANV
 * just does not set the bit.
 *
 * Do not advertise that to anything else. DXVK treats HOST_CACHED |
 * HOST_COHERENT as flush-free and will upload textures through it. CPU writes
 * on the cached type are not visible to texture fetches without an explicit
 * flush, so games (Factory Town and other DXVK titles) sample garbage.
 */
#define VK_NO_PROTOTYPES
#include <vulkan/vulkan.h>
#include <vulkan/vk_layer.h>

#include <string.h>
#include <unistd.h>

static int
steamvr_process(void)
{
    static int cached = -1;
    char path[512];
    ssize_t n;

    if (cached >= 0)
        return cached;
    n = readlink("/proc/self/exe", path, sizeof(path) - 1);
    if (n < 0) {
        cached = 0;
        return 0;
    }
    path[n] = '\0';
    cached = strstr(path, "SteamVR") != NULL;
    return cached;
}

#define EXPORT __attribute__((visibility("default")))

static VkInstance g_instance;
static PFN_vkGetInstanceProcAddr g_next_gipa;
static PFN_vkGetDeviceProcAddr g_next_gdpa;
static PFN_vkGetPhysicalDeviceMemoryProperties g_get_mem;
static PFN_vkGetPhysicalDeviceMemoryProperties2 g_get_mem2;
static PFN_vkGetPhysicalDeviceProperties g_get_props;

static void
patch(VkPhysicalDevice physicalDevice, VkPhysicalDeviceMemoryProperties *props)
{
    VkPhysicalDeviceProperties device;
    const VkMemoryPropertyFlags cached =
        VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT | VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
        VK_MEMORY_PROPERTY_HOST_CACHED_BIT;

    if (!g_get_props || !steamvr_process())
        return;
    g_get_props(physicalDevice, &device);
    if (device.vendorID != 0x8086)
        return;

    for (uint32_t i = 0; i < props->memoryTypeCount; i++) {
        VkMemoryPropertyFlags flags = props->memoryTypes[i].propertyFlags;
        if ((flags & cached) == cached && !(flags & VK_MEMORY_PROPERTY_HOST_COHERENT_BIT))
            props->memoryTypes[i].propertyFlags |= VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
    }
}

static VKAPI_ATTR void VKAPI_CALL
GetMem(VkPhysicalDevice physicalDevice, VkPhysicalDeviceMemoryProperties *pMemoryProperties)
{
    g_get_mem(physicalDevice, pMemoryProperties);
    patch(physicalDevice, pMemoryProperties);
}

static VKAPI_ATTR void VKAPI_CALL
GetMem2(VkPhysicalDevice physicalDevice, VkPhysicalDeviceMemoryProperties2 *pMemoryProperties)
{
    g_get_mem2(physicalDevice, pMemoryProperties);
    patch(physicalDevice, &pMemoryProperties->memoryProperties);
}

static VKAPI_ATTR VkResult VKAPI_CALL
CreateDevice(VkPhysicalDevice physicalDevice, const VkDeviceCreateInfo *pCreateInfo,
             const VkAllocationCallbacks *pAllocator, VkDevice *pDevice)
{
    VkLayerDeviceCreateInfo *chain = (VkLayerDeviceCreateInfo *)pCreateInfo->pNext;
    while (chain && !(chain->sType == VK_STRUCTURE_TYPE_LOADER_DEVICE_CREATE_INFO &&
                      chain->function == VK_LAYER_LINK_INFO))
        chain = (VkLayerDeviceCreateInfo *)chain->pNext;
    if (!chain)
        return VK_ERROR_INITIALIZATION_FAILED;

    PFN_vkGetInstanceProcAddr next_gipa = chain->u.pLayerInfo->pfnNextGetInstanceProcAddr;
    g_next_gdpa = chain->u.pLayerInfo->pfnNextGetDeviceProcAddr;
    PFN_vkCreateDevice next_create =
        (PFN_vkCreateDevice)next_gipa(g_instance, "vkCreateDevice");
    chain->u.pLayerInfo = chain->u.pLayerInfo->pNext;
    return next_create(physicalDevice, pCreateInfo, pAllocator, pDevice);
}

static VKAPI_ATTR VkResult VKAPI_CALL
CreateInstance(const VkInstanceCreateInfo *pCreateInfo, const VkAllocationCallbacks *pAllocator,
               VkInstance *pInstance)
{
    VkLayerInstanceCreateInfo *chain = (VkLayerInstanceCreateInfo *)pCreateInfo->pNext;
    while (chain && !(chain->sType == VK_STRUCTURE_TYPE_LOADER_INSTANCE_CREATE_INFO &&
                      chain->function == VK_LAYER_LINK_INFO))
        chain = (VkLayerInstanceCreateInfo *)chain->pNext;
    if (!chain)
        return VK_ERROR_INITIALIZATION_FAILED;

    PFN_vkGetInstanceProcAddr next_gipa = chain->u.pLayerInfo->pfnNextGetInstanceProcAddr;
    PFN_vkCreateInstance next_create = (PFN_vkCreateInstance)next_gipa(NULL, "vkCreateInstance");
    chain->u.pLayerInfo = chain->u.pLayerInfo->pNext;

    VkResult result = next_create(pCreateInfo, pAllocator, pInstance);
    if (result != VK_SUCCESS)
        return result;

    g_instance = *pInstance;
    g_next_gipa = next_gipa;
    g_get_mem = (PFN_vkGetPhysicalDeviceMemoryProperties)next_gipa(
        *pInstance, "vkGetPhysicalDeviceMemoryProperties");
    g_get_mem2 = (PFN_vkGetPhysicalDeviceMemoryProperties2)next_gipa(
        *pInstance, "vkGetPhysicalDeviceMemoryProperties2");
    g_get_props =
        (PFN_vkGetPhysicalDeviceProperties)next_gipa(*pInstance, "vkGetPhysicalDeviceProperties");
    return result;
}

static VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL
vkGetInstanceProcAddr(VkInstance instance, const char *pName)
{
    if (strcmp(pName, "vkGetInstanceProcAddr") == 0)
        return (PFN_vkVoidFunction)vkGetInstanceProcAddr;
    if (strcmp(pName, "vkCreateInstance") == 0)
        return (PFN_vkVoidFunction)CreateInstance;
    if (strcmp(pName, "vkCreateDevice") == 0)
        return (PFN_vkVoidFunction)CreateDevice;
    if (strcmp(pName, "vkGetPhysicalDeviceMemoryProperties") == 0)
        return (PFN_vkVoidFunction)GetMem;
    if (strcmp(pName, "vkGetPhysicalDeviceMemoryProperties2") == 0 ||
        strcmp(pName, "vkGetPhysicalDeviceMemoryProperties2KHR") == 0)
        return (PFN_vkVoidFunction)GetMem2;
    if (!instance || !g_next_gipa)
        return NULL;
    return g_next_gipa(instance, pName);
}

static VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL
vkGetDeviceProcAddr(VkDevice device, const char *pName)
{
    if (!g_next_gdpa)
        return NULL;
    return g_next_gdpa(device, pName);
}

EXPORT VKAPI_ATTR VkResult VKAPI_CALL
vkNegotiateLoaderLayerInterfaceVersion(VkNegotiateLayerInterface *pVersionStruct)
{
    if (pVersionStruct->loaderLayerInterfaceVersion < 2)
        return VK_ERROR_INITIALIZATION_FAILED;
    if (pVersionStruct->loaderLayerInterfaceVersion > 2)
        pVersionStruct->loaderLayerInterfaceVersion = 2;
    pVersionStruct->pfnGetInstanceProcAddr = vkGetInstanceProcAddr;
    pVersionStruct->pfnGetDeviceProcAddr = vkGetDeviceProcAddr;
    pVersionStruct->pfnGetPhysicalDeviceProcAddr = NULL;
    return VK_SUCCESS;
}
