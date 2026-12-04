#pragma once

#include <string>
#include <utility>

// Test double for the SDK's LogosModuleContext: the surface a backend uses,
// with the test handing over the modules and then the context, in the order
// the generated provider does.
struct LogosModules;

class LogosModuleContext {
public:
    virtual ~LogosModuleContext() = default;

    LogosModules& modules() const { return *static_cast<LogosModules*>(m_logosModulesPtr); }
    bool isContextReady() const { return m_contextReady; }
    const std::string& instancePersistencePath() const { return m_instancePersistencePath; }

    void _logosCoreSetLogosModulesPtr_(void* ptr) { m_logosModulesPtr = ptr; }

    void _logosCoreSetContext_(std::string modulePath,
                               std::string instanceId,
                               std::string instancePersistencePath)
    {
        m_modulePath = std::move(modulePath);
        m_instanceId = std::move(instanceId);
        m_instancePersistencePath = std::move(instancePersistencePath);
        m_contextReady = true;
        onContextReady();
    }

protected:
    virtual void onContextReady() {}

private:
    std::string m_modulePath;
    std::string m_instanceId;
    std::string m_instancePersistencePath;
    bool m_contextReady = false;
    void* m_logosModulesPtr = nullptr;
};
