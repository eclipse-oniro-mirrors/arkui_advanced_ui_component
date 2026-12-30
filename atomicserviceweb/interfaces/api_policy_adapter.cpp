/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#include "api_policy_adapter.h"
#ifndef __WIN32
#include "hilog/log.h"

static constexpr int ATOMIC_SERVICE_WEB_DOMAIN = 0x5fdd;
static constexpr char ATOMIC_SERVICE_WEB_TAG[] = "AtomicServiceWeb";
static constexpr OHOS::HiviewDFX::HiLogLabel ATOMIC_SERVICE_WEB_LABEL = {
    LOG_APP, ATOMIC_SERVICE_WEB_DOMAIN, ATOMIC_SERVICE_WEB_TAG
};

#define NATIVE_ERROR(...) (void)OHOS::HiviewDFX::HiLog::Error(ATOMIC_SERVICE_WEB_LABEL, ##__VA_ARGS__)
#endif

ApiPolicyAdapter::ApiPolicyAdapter()
{
#ifndef __WIN32
    // 每次CheckUrl均构造Adapter，dlopen结果静态缓存避免重复加载；进程生命周期持有，析构不再dlclose
    static void* cachedHandle = dlopen("/system/lib64/platformsdk/libapipolicy_client.z.so", RTLD_NOW);
    handle = cachedHandle;
    if (!handle) {
        const char* err = dlerror();
        NATIVE_ERROR("dlopen libapipolicy_client failed, error: %{public}s", err != nullptr ? err : "unknown");
        return;
    }
    func = reinterpret_cast<CheckUrlFunc>(dlsym(handle, "CheckUrl"));
    if (func == nullptr) {
        const char* err = dlerror();
        NATIVE_ERROR("dlsym CheckUrl failed, error: %{public}s", err != nullptr ? err : "unknown");
    }
#endif
}

ApiPolicyAdapter::~ApiPolicyAdapter()
{
#ifndef __WIN32
    // dlopen结果为进程级静态缓存，析构不dlclose，避免其他Adapter实例的缓存悬垂
    handle = nullptr;
#endif
}

int32_t ApiPolicyAdapter::CheckUrl(std::string bundleName, std::string domainType, std::string url)
{
    int32_t res = 0;
    if (func == nullptr) {
        return res;
    }
    res = func(bundleName, domainType, url);
    return res;
}
