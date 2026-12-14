// Linux (and any platform without a location service): Unsupported. location_simulate, simulation mode and the
// helpers still work. A GeoClue (D-Bus) backend could replace this later.
#if !defined(_WIN32) && !defined(__APPLE__)
#include "native/location_core.h"

namespace loc
{
namespace
{
class NullBackend final : public Backend
{
public:
    const char* name() const override { return "none"; }
    bool is_supported() override { return false; }
    bool services_enabled() override { return false; }
    std::int32_t permission() override { return kPermRestricted; }
    bool precise() override { return false; }
    void request_permission(bool, PermissionCallback done) override
    {
        done(permission_result(kPermRestricted, false, kUnsupported, "no location service on this platform"));
    }
    std::int32_t open_settings() override { return kUnsupported; }
    void last_known(FixCallback done) override { done(failure(kUnsupported, "no location service on this platform")); }
    void set_demand(const Demand&) override {}
    bool heading_supported() override { return false; }
    std::int32_t start_heading(double) override { return kUnsupported; }
    void stop_heading() override {}
    void shutdown() override {}
};
} // namespace

std::unique_ptr<Backend> make_backend() { return std::make_unique<NullBackend>(); }
} // namespace loc
#endif
