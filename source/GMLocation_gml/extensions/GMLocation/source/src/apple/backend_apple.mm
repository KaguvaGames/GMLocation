// CoreLocation backend, shared by iOS and macOS. The CLLocationManager lives on the main thread (its delegate
// callbacks need a run loop); GameMaker runs GML on the main thread on both, so most calls are direct.
#include "native/location_core.h"

#import <CoreLocation/CoreLocation.h>
#import <Foundation/Foundation.h>
#include <TargetConditionals.h>
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <AppKit/AppKit.h>
#endif

namespace loc
{
class AppleBackend;
}

@interface GMLocationDelegate : NSObject <CLLocationManagerDelegate>
@property(nonatomic, assign) loc::AppleBackend* owner;
@end

namespace loc
{
namespace
{
void on_main(dispatch_block_t block)
{
    if ([NSThread isMainThread]) block();
    else dispatch_async(dispatch_get_main_queue(), block);
}

void on_main_sync(dispatch_block_t block)
{
    if ([NSThread isMainThread]) block();
    else dispatch_sync(dispatch_get_main_queue(), block);
}

bool plist_has(NSString* key)
{
    id v = [[NSBundle mainBundle] objectForInfoDictionaryKey:key];
    return [v isKindOfClass:[NSString class]] && [(NSString*)v length] > 0;
}

#if TARGET_OS_IOS
bool background_mode_declared()
{
    id modes = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"UIBackgroundModes"];
    return [modes isKindOfClass:[NSArray class]] && [(NSArray*)modes containsObject:@"location"];
}
#endif

CLLocationAccuracy accuracy_for(std::int32_t a)
{
    switch (a)
    {
    case kAccBest: return kCLLocationAccuracyBest;
    case kAccHigh: return kCLLocationAccuracyNearestTenMeters;
    case kAccBalanced: return kCLLocationAccuracyHundredMeters;
    case kAccLow: return kCLLocationAccuracyKilometer;
    default: return kCLLocationAccuracyThreeKilometers;
    }
}

LocationData to_data(CLLocation* l)
{
    LocationData d = failure(kOk, "");
    d.success = true;
    d.latitude = l.coordinate.latitude;
    d.longitude = l.coordinate.longitude;
    d.accuracy = l.horizontalAccuracy >= 0 ? l.horizontalAccuracy : -1;
    if (l.verticalAccuracy > 0)
    {
        d.has_altitude = true;
        d.altitude = l.altitude;
        d.altitude_accuracy = l.verticalAccuracy;
    }
    if (l.speed >= 0)
    {
        d.has_ground_speed = true;
        d.ground_speed = l.speed;
    }
    if (@available(iOS 10.0, macOS 10.15, *)) d.ground_speed_accuracy = l.speedAccuracy >= 0 ? l.speedAccuracy : -1;
    if (l.course >= 0)
    {
        d.has_course = true;
        d.course = l.course;
    }
    if (@available(iOS 13.4, macOS 10.15.4, *)) d.course_accuracy = l.courseAccuracy >= 0 ? l.courseAccuracy : -1;
    d.timestamp = l.timestamp.timeIntervalSince1970;
    if (@available(iOS 15.0, macOS 12.0, *)) d.is_mock = l.sourceInformation.isSimulatedBySoftware;
    d.provider = "corelocation";
    return d;
}
} // namespace

class AppleBackend final : public Backend
{
public:
    const char* name() const override { return "CoreLocation"; }

    bool is_supported() override { return true; }

    bool services_enabled() override { return [CLLocationManager locationServicesEnabled]; }

    std::int32_t permission() override
    {
        __block CLAuthorizationStatus s = kCLAuthorizationStatusNotDetermined;
        on_main_sync(^{
          ensure();
          if (@available(iOS 14.0, macOS 11.0, *)) s = mgr_.authorizationStatus;
          else
          {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
              s = [CLLocationManager authorizationStatus];
#pragma clang diagnostic pop
          }
        });
        return map_status(s);
    }

    bool precise() override
    {
        __block bool full = true;
        on_main_sync(^{
          ensure();
          if (@available(iOS 14.0, macOS 11.0, *)) full = mgr_.accuracyAuthorization == CLAccuracyAuthorizationFullAccuracy;
        });
        return full;
    }

    void request_permission(bool always, PermissionCallback done) override
    {
        on_main(^{
          ensure();
          const std::int32_t status = permission();
#if TARGET_OS_IPHONE
          NSString* key = @"NSLocationWhenInUseUsageDescription";
          const bool has_key = plist_has(key) && (!always || plist_has(@"NSLocationAlwaysAndWhenInUseUsageDescription"));
          if (always && !plist_has(@"NSLocationAlwaysAndWhenInUseUsageDescription")) key = @"NSLocationAlwaysAndWhenInUseUsageDescription";
#else
          NSString* key = @"NSLocationUsageDescription";
          const bool has_key = plist_has(key) || plist_has(@"NSLocationWhenInUseUsageDescription");
#endif
          if (!has_key && status == kPermNotDetermined)
          {
              done(permission_result(status, precise(), kPermissionDenied,
                                     std::string("the app's Info.plist has no ") + key.UTF8String +
                                         ": CoreLocation will never ask the player (see the GMLocation docs)"));
              return;
          }
          bool ask = status == kPermNotDetermined;
#if TARGET_OS_IPHONE
          if (always && status == kPermWhenInUse) ask = true; // iOS shows the "Change to Always Allow" dialog once
#endif
          if (!ask)
          {
              done(result_now());
              return;
          }
          pending_ = done;
          ++pending_token_;
          resigned_ = false;
#if TARGET_OS_IPHONE
          // Asked while the game is still starting (not yet active), iOS may drop the request without showing
          // anything: ask once the game is active
          if ([UIApplication sharedApplication].applicationState != UIApplicationStateActive)
          {
              NSLog(@"GMLocation: permission asked before the app is active: asking when it becomes active");
              deferred_ask_ = always ? 2 : 1;
              return;
          }
#endif
          ask_now(always);
          // NotDetermined: the system always shows its question and CoreLocation calls back with the answer, however long
          // the player takes. (The question does not always make the game resign active: on an iPhone 13, iOS 27, it
          // did not, so a short timer here answered "NotDetermined" while the question was still on screen.)
          if (status == kPermNotDetermined) return;
          // Asking for Always after WhenInUse: iOS may show nothing (it asks once), and CoreLocation then sends
          // nothing: answer with the current status once it is clear the game stayed in front.
          const std::uint64_t token = pending_token_;
          dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (pending_ && token == pending_token_ && !resigned_) resolve();
          });
        });
    }

    std::int32_t open_settings() override
    {
        on_main(^{
#if TARGET_OS_IPHONE
          NSURL* url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
          [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
#else
          NSURL* url = [NSURL URLWithString:@"x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices"];
          [[NSWorkspace sharedWorkspace] openURL:url];
#endif
        });
        return kOk;
    }

    void last_known(FixCallback done) override
    {
        on_main(^{
          ensure();
          CLLocation* l = mgr_.location;
          if (l) done(to_data(l));
          else done(failure(kUnavailable, "the device has no known position yet"));
        });
    }

    void set_demand(const Demand& d) override
    {
        const Demand dd = d;
        on_main(^{
          ensure();
          if (!dd.active)
          {
              [mgr_ stopUpdatingLocation];
#if TARGET_OS_IOS
              if (background_mode_declared()) mgr_.allowsBackgroundLocationUpdates = NO;
#endif
              return;
          }
          mgr_.desiredAccuracy = accuracy_for(dd.accuracy);
          mgr_.distanceFilter = dd.distance_filter > 0 ? dd.distance_filter : kCLDistanceFilterNone;
#if TARGET_OS_IOS
          // Setting YES without UIBackgroundModes "location" in Info.plist throws: only when the option added it
          if (background_mode_declared())
          {
              mgr_.allowsBackgroundLocationUpdates = dd.background ? YES : NO;
              mgr_.pausesLocationUpdatesAutomatically = dd.background ? NO : YES;
              if (@available(iOS 11.0, *)) mgr_.showsBackgroundLocationIndicator = dd.background ? YES : NO;
          }
          else if (dd.background) NSLog(@"[GMLocation] LocationOptions.background ignored: turn on the extension option \"iOS background updates\"");
#endif
          [mgr_ startUpdatingLocation];
        });
    }

#if TARGET_OS_IPHONE
    bool heading_supported() override { return [CLLocationManager headingAvailable]; }

    std::int32_t start_heading(double filter_degrees) override
    {
        if (![CLLocationManager headingAvailable]) return kUnsupported;
        const double f = filter_degrees;
        on_main(^{
          ensure();
          mgr_.headingFilter = f > 0 ? f : kCLHeadingFilterNone;
          [mgr_ startUpdatingHeading];
        });
        return kOk;
    }

    void stop_heading() override
    {
        on_main(^{
          if (mgr_) [mgr_ stopUpdatingHeading];
        });
    }
#else
    // CoreLocation has no compass API on macOS (Macs have no magnetometer)
    bool heading_supported() override { return false; }
    std::int32_t start_heading(double) override { return kUnsupported; }
    void stop_heading() override {}
#endif

    void shutdown() override
    {
        on_main(^{
          if (!mgr_) return;
          [mgr_ stopUpdatingLocation];
#if TARGET_OS_IPHONE
          [mgr_ stopUpdatingHeading];
#endif
          pending_ = nullptr;
          ++pending_token_;
        });
    }

    void ask_now(bool always)
    {
        NSLog(@"GMLocation: asking CoreLocation for %@ permission", always ? @"Always" : @"WhenInUse");
        if (always) [mgr_ requestAlwaysAuthorization];
        else [mgr_ requestWhenInUseAuthorization];
    }

    // --- from the delegate (main thread) ---
    void auth_changed()
    {
        NSLog(@"GMLocation: authorization changed: status %d, request waiting: %d", (int)permission(), pending_ ? 1 : 0);
        if (pending_ && permission() != kPermNotDetermined) resolve();
        const std::int32_t p = permission();
        if (p == kPermDenied || p == kPermRestricted)
            Core::instance().on_error(kPermissionDenied, "the player has not allowed location access");
    }

    void resigned() { resigned_ = true; }

    void became_active()
    {
        if (deferred_ask_ && pending_)
        {
            const bool always = deferred_ask_ == 2;
            deferred_ask_ = 0;
            ask_now(always);
            return;
        }
        deferred_ask_ = 0;
        // back from a permission dialog that changed nothing (CoreLocation then sends no callback)
        if (pending_ && resigned_)
        {
            const std::uint64_t token = pending_token_;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
              if (pending_ && token == pending_token_) resolve();
            });
        }
    }

    void failed(NSError* error)
    {
        if (![error.domain isEqualToString:kCLErrorDomain])
        {
            Core::instance().on_error(kUnavailable, error.localizedDescription.UTF8String, true);
            return;
        }
        switch (error.code)
        {
        case kCLErrorLocationUnknown: Core::instance().on_error(kUnavailable, "no position right now (still trying)", true); break;
        case kCLErrorDenied: Core::instance().on_error(kPermissionDenied, "the player has not allowed location access"); break;
        case kCLErrorNetwork: Core::instance().on_error(kUnavailable, "network error while locating (still trying)", true); break;
        case kCLErrorHeadingFailure:
        {
            LocationHeading h{};
            h.error = kUnavailable;
            h.message = "the compass cannot measure here (magnetic interference)";
            h.true_heading = h.accuracy = -1;
            h.timestamp = now_unix();
            Core::instance().on_heading(h);
            break;
        }
        default: Core::instance().on_error(kUnavailable, error.localizedDescription.UTF8String, true); break;
        }
    }

private:
    void ensure()
    {
        if (mgr_) return;
        delegate_ = [GMLocationDelegate new];
        delegate_.owner = this;
        mgr_ = [CLLocationManager new];
        mgr_.delegate = delegate_;
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
#if TARGET_OS_IPHONE
        NSNotificationName resign = UIApplicationWillResignActiveNotification;
        NSNotificationName active = UIApplicationDidBecomeActiveNotification;
#else
        NSNotificationName resign = NSApplicationDidResignActiveNotification;
        NSNotificationName active = NSApplicationDidBecomeActiveNotification;
#endif
        AppleBackend* self_ = this;
        [nc addObserverForName:resign object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification*) { self_->resigned(); }];
        [nc addObserverForName:active object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification*) { self_->became_active(); }];
    }

    static std::int32_t map_status(CLAuthorizationStatus s)
    {
        switch (s)
        {
        case kCLAuthorizationStatusNotDetermined: return kPermNotDetermined;
        case kCLAuthorizationStatusRestricted: return kPermRestricted;
        case kCLAuthorizationStatusDenied: return kPermDenied;
        case kCLAuthorizationStatusAuthorizedAlways: return kPermAlways;
        default: return kPermWhenInUse; // kCLAuthorizationStatusAuthorizedWhenInUse
        }
    }

    LocationPermissionResult result_now()
    {
        const std::int32_t st = permission();
        const bool granted = st == kPermWhenInUse || st == kPermAlways;
        return permission_result(st, precise(), granted ? kOk : kPermissionDenied,
                                 granted ? "" : (st == kPermNotDetermined ? "the system did not show the permission dialog"
                                                 : st == kPermRestricted ? "location access is restricted on this device"
                                                                         : "the player has not allowed location access"));
    }

    void resolve()
    {
        PermissionCallback done = std::move(pending_);
        pending_ = nullptr;
        ++pending_token_;
        if (done) done(result_now());
    }

    CLLocationManager* mgr_ = nil;
    GMLocationDelegate* delegate_ = nil;
    PermissionCallback pending_;
    std::uint64_t pending_token_ = 0;
    bool resigned_ = false;
    int deferred_ask_ = 0; // 1 WhenInUse, 2 Always: asked before the game was active
};

std::unique_ptr<Backend> make_backend() { return std::make_unique<AppleBackend>(); }
} // namespace loc

@implementation GMLocationDelegate

- (void)locationManagerDidChangeAuthorization:(CLLocationManager*)manager API_AVAILABLE(ios(14.0), macos(11.0))
{
    if (self.owner) self.owner->auth_changed();
}

- (void)locationManager:(CLLocationManager*)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status
{
    // only called before iOS 14 / macOS 11 when the method above exists
    if (@available(iOS 14.0, macOS 11.0, *)) return;
    if (self.owner) self.owner->auth_changed();
}

- (void)locationManager:(CLLocationManager*)manager didUpdateLocations:(NSArray<CLLocation*>*)locations
{
    for (CLLocation* l in locations) loc::Core::instance().on_fix(loc::to_data(l));
}

- (void)locationManager:(CLLocationManager*)manager didFailWithError:(NSError*)error
{
    if (self.owner) self.owner->failed(error);
}

#if TARGET_OS_IPHONE
- (void)locationManager:(CLLocationManager*)manager didUpdateHeading:(CLHeading*)heading
{
    loc::LocationHeading h{};
    h.success = true;
    h.magnetic_heading = heading.magneticHeading;
    h.true_heading = heading.trueHeading >= 0 ? heading.trueHeading : -1.0;
    h.accuracy = heading.headingAccuracy >= 0 ? heading.headingAccuracy : -1.0;
    h.timestamp = heading.timestamp.timeIntervalSince1970;
    loc::Core::instance().on_heading(h);
}
#endif

@end
