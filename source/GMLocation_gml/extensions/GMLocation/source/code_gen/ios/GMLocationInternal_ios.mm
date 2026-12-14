// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMLocationInternal_ios.h"
#import "native/GMLocationInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMLocationInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMLocationInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__location_get_version
{
    return __EXT_NATIVE__location_get_version();
}
- (char*)__EXT_NATIVE__location_last_error
{
    return __EXT_NATIVE__location_last_error();
}
- (double)__EXT_NATIVE__location_shutdown
{
    return __EXT_NATIVE__location_shutdown();
}
- (double)__EXT_NATIVE__location_is_supported
{
    return __EXT_NATIVE__location_is_supported();
}
- (double)__EXT_NATIVE__location_services_enabled
{
    return __EXT_NATIVE__location_services_enabled();
}
- (double)__EXT_NATIVE__location_get_permission
{
    return __EXT_NATIVE__location_get_permission();
}
- (double)__EXT_NATIVE__location_is_precise
{
    return __EXT_NATIVE__location_is_precise();
}
- (double)__EXT_NATIVE__location_request_permission:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__location_request_permission(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__location_open_settings
{
    return __EXT_NATIVE__location_open_settings();
}
- (double)__EXT_NATIVE__location_get_last_known:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__location_get_last_known(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__location_get_current:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__location_get_current(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__location_start_updates:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__location_start_updates(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__location_stop_updates
{
    return __EXT_NATIVE__location_stop_updates();
}
- (double)__EXT_NATIVE__location_is_updating
{
    return __EXT_NATIVE__location_is_updating();
}
- (double)__EXT_NATIVE__location_get_latest:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__location_get_latest(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__location_simulate:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__location_simulate(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__location_set_simulation:(double)enabled
{
    return __EXT_NATIVE__location_set_simulation(enabled);
}
- (double)__EXT_NATIVE__location_is_simulation
{
    return __EXT_NATIVE__location_is_simulation();
}
- (double)__EXT_NATIVE__location_simulate_heading:(double)magnetic_heading arg1:(double)true_heading
{
    return __EXT_NATIVE__location_simulate_heading(magnetic_heading, true_heading);
}
- (double)__EXT_NATIVE__location_heading_is_supported
{
    return __EXT_NATIVE__location_heading_is_supported();
}
- (double)__EXT_NATIVE__location_start_heading:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__location_start_heading(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__location_stop_heading
{
    return __EXT_NATIVE__location_stop_heading();
}
- (double)__EXT_NATIVE__location_geofence_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__location_geofence_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__location_geofence_remove:(double)geofence
{
    return __EXT_NATIVE__location_geofence_remove(geofence);
}
- (double)__EXT_NATIVE__location_geofence_clear
{
    return __EXT_NATIVE__location_geofence_clear();
}
- (double)__EXT_NATIVE__location_geofence_count
{
    return __EXT_NATIVE__location_geofence_count();
}
- (double)__EXT_NATIVE__location_geofence_get_state:(double)geofence
{
    return __EXT_NATIVE__location_geofence_get_state(geofence);
}
- (double)__EXT_NATIVE__location_distance:(double)lat1 arg1:(double)lon1 arg2:(double)lat2 arg3:(double)lon2
{
    return __EXT_NATIVE__location_distance(lat1, lon1, lat2, lon2);
}
- (double)__EXT_NATIVE__location_bearing:(double)lat1 arg1:(double)lon1 arg2:(double)lat2 arg3:(double)lon2
{
    return __EXT_NATIVE__location_bearing(lat1, lon1, lat2, lon2);
}
- (double)__EXT_NATIVE__location_destination:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__location_destination(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMLocation_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMLocation_invocation_handler(__arg_buffer, __arg_buffer_length);
}
@end

