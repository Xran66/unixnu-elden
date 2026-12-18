// SPDX-License-Identifier: BSD-2-Clause-Patent
// Elden (TB322FC, iPadOS 27.2.1 24B156): late software AES provider registration.
//
// Called by bsd_init/kern_exec (elden-24b156-systemos-cache-check.patch) after the owner SystemOS
// union mount is complete and before launchd starts. Registers the software IOAESAccelerator
// (NativeAES from drivers/software-aes, linked into libNativeAES.late.a) so that Image4 / fairplayd
// find an AES provider even though this SoC has no AppleS8000AES node.
//
// The verified OS and SystemOS volume UUIDs are compiled into the probe so the late AES bring-up
// is tied to the exact owner-verified image set of this build (UNIXNU_ROOT_OS_UUID /
// UNIXNU_ROOT_SYSTEMOS_UUID from the OS profile; checked through SourceRootBinding.cpp).
#include <IOKit/IOLib.h>
#include <IOKit/IOService.h>
#include <libkern/c++/OSMetaClass.h>
#include <libkern/OSKextLib.h>
#include <mach/kmod.h>
#include <sys/types.h>

#ifndef ELDEN_OS_UUID
#define ELDEN_OS_UUID "00000000-0000-0000-0000-000000000000"
#endif
#ifndef ELDEN_SYSTEMOS_UUID
#define ELDEN_SYSTEMOS_UUID "00000000-0000-0000-0000-000000000000"
#endif

extern kmod_info_t g_kernel_kmod_info;
extern "C" void native_aes_static_init(void) __asm__("__GLOBAL__sub_I_NativeAES.cpp");
extern "C" int native_verified_block_volume_device(const char *uuid, dev_t *device, char *path, size_t size);

extern "C" const char elden_aes_probe_os_uuid[] = ELDEN_OS_UUID;
extern "C" const char elden_aes_probe_systemos_uuid[] = ELDEN_SYSTEMOS_UUID;
// 0 not run, 1 started, negative: the step that failed.
extern "C" volatile int elden_aes_late_state = 0;

namespace {

bool elden_aes_volume_present(const char *uuid)
{
    dev_t device = (dev_t)-1;
    char path[64] = {};
    if (!uuid || !uuid[0]) return false;
    return native_verified_block_volume_device(uuid, &device, path, sizeof(path)) == 1;
}

}  // namespace

extern "C" void elden_aes_late_start(void)
{
    if (__atomic_load_n(&elden_aes_late_state, __ATOMIC_ACQUIRE) != 0) return;

    const bool os_ok = elden_aes_volume_present(ELDEN_OS_UUID);
    const bool systemos_ok = elden_aes_volume_present(ELDEN_SYSTEMOS_UUID);
    IOLog("EldenAES: verified volumes os=%d systemos=%d\n", os_ok ? 1 : 0, systemos_ok ? 1 : 0);

    void *handle = OSMetaClass::preModLoad(g_kernel_kmod_info.name);
    if (!handle) {
        elden_aes_late_state = -1;
        IOLog("EldenAES: preModLoad failed\n");
        return;
    }
    native_aes_static_init();
    if (OSMetaClass::postModLoad(handle)) {
        elden_aes_late_state = -2;
        IOLog("EldenAES: postModLoad failed\n");
        return;
    }
    OSObject *object = OSMetaClass::allocClassWithName("NativeAES");
    IOService *aes = OSDynamicCast(IOService, object);
    IOService *parent = IOService::getResourceService();
    if (!aes || !parent || !aes->init()) {
        OSSafeReleaseNULL(object);
        elden_aes_late_state = -3;
        IOLog("EldenAES: init failed\n");
        return;
    }
    if (!aes->attach(parent)) {
        aes->release();
        elden_aes_late_state = -4;
        IOLog("EldenAES: attach failed\n");
        return;
    }
    // NativeAES::start runs the NIST known-answer tests and registers the service only when they pass.
    if (!aes->start(parent)) {
        aes->detach(parent);
        aes->release();
        elden_aes_late_state = -5;
        IOLog("EldenAES: NativeAES start failed\n");
        return;
    }
    aes->release();
    __atomic_store_n(&elden_aes_late_state, 1, __ATOMIC_RELEASE);
    IOLog("EldenAES: NativeAES registered\n");
}
