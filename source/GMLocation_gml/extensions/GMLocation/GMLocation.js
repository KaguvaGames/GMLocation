// GMLocation for HTML5: the browser's Geolocation API (positions, permission) and device orientation events (heading).
//
// extgen has no web target, so this file speaks extgen's wire format itself: the generated GML wrappers
// (scripts/GMLocation_API) call the same external functions (__EXT_NATIVE__location_*) as on the native platforms.
// In an HTML5 build buffer_get_address() returns the buffer's ArrayBuffer, so argument buffers are read here, return
// buffers written here, and callbacks are queued here and handed to ExtensionCore's dispatcher by
// __EXT_NATIVE__GMLocation_invocation_handler, exactly like code_gen/core/GMExtWire.h does natively.
// The behaviour mirrors the C++ core (source/src/native/location_core.cpp) and the Android Java: keep them in step.
(function () {
    "use strict";

    var VERSION = "1.0.0";
    var OK = 0, INVALID_ARGUMENT = -1, INVALID_HANDLE = -2, PERMISSION_DENIED = -3, UNSUPPORTED = -5, TIMEOUT = -6,
        BUSY = -7, UNAVAILABLE = -8, CANCELLED = -10;
    var PERM_NOT_DETERMINED = 0, PERM_DENIED = 1, PERM_WHEN_IN_USE = 3;
    var ACC_BEST = 0, ACC_HIGH = 1, ACC_PASSIVE = 4;
    var EARTH_RADIUS = 6371008.8;

    // ExtensionCore wire tags and the codec ids of the generated decoders (__GMLocation_get_decoders)
    var TAG_ARRAY = 254, TAG_TYPED_STRUCT = 249;
    var CODEC_DATA = 1, CODEC_PERMISSION = 2, CODEC_HEADING = 3, CODEC_GEOFENCE = 4;
    var CMD_EXECUTE = 1, CMD_RELEASE = 2;

    // ------------------------------------------------------------------------------------------------------------
    // Wire: reading argument buffers, writing values
    // ------------------------------------------------------------------------------------------------------------

    var utf8enc = new TextEncoder(), utf8dec = new TextDecoder();

    function Reader(ab) {
        this.dv = new DataView(ab);
        this.u8 = new Uint8Array(ab);
        this.pos = 0;
    }
    Reader.prototype.bool = function () { return this.dv.getUint8(this.pos++) !== 0; };
    Reader.prototype.i32 = function () { var v = this.dv.getInt32(this.pos, true); this.pos += 4; return v; };
    Reader.prototype.f64 = function () { var v = this.dv.getFloat64(this.pos, true); this.pos += 8; return v; };
    Reader.prototype.str = function () {
        var n = this.dv.getUint32(this.pos, true);
        this.pos += 4;
        var s = utf8dec.decode(this.u8.subarray(this.pos, this.pos + n));
        this.pos += n + 1; // + NUL
        return s;
    };
    // A callback handle: 8 bytes kept as they are and sent back as they are
    Reader.prototype.fn = function () {
        var h = this.u8.slice(this.pos, this.pos + 8);
        this.pos += 8;
        return new GMFunction(h);
    };
    Reader.prototype.opt = function (read) { return this.bool() ? read.call(this) : undefined; };

    function Writer() { this.bytes = []; }
    Writer.prototype.u8 = function (v) { this.bytes.push(v & 255); };
    Writer.prototype.raw = function (arr) { for (var i = 0; i < arr.length; i++) this.bytes.push(arr[i]); };
    Writer.prototype.bool = function (v) { this.u8(v ? 1 : 0); };
    Writer.prototype.u16 = function (v) { this.u8(v); this.u8(v >> 8); };
    Writer.prototype.u32 = function (v) { this.u8(v); this.u8(v >> 8); this.u8(v >> 16); this.u8(v >>> 24); };
    Writer.prototype.i32 = function (v) { this.u32(v | 0); };
    var f64buf = new DataView(new ArrayBuffer(8));
    Writer.prototype.f64 = function (v) {
        f64buf.setFloat64(0, +v, true);
        for (var i = 0; i < 8; i++) this.u8(f64buf.getUint8(i));
    };
    Writer.prototype.str = function (s) {
        var b = utf8enc.encode(s == null ? "" : String(s));
        this.u32(b.length);
        this.raw(b);
        this.u8(0);
    };

    // Struct fields, in the generated codecs' order (spec.gmidl)
    function putData(w, d) {
        w.bool(d.success); w.i32(d.error); w.str(d.message);
        w.f64(d.latitude); w.f64(d.longitude); w.f64(d.accuracy);
        w.f64(d.altitude); w.bool(d.has_altitude); w.f64(d.altitude_accuracy);
        w.f64(d.ground_speed); w.bool(d.has_ground_speed); w.f64(d.ground_speed_accuracy);
        w.f64(d.course); w.bool(d.has_course); w.f64(d.course_accuracy);
        w.f64(d.timestamp); w.bool(d.is_mock); w.str(d.provider);
    }
    function putPermission(w, r) { w.bool(r.granted); w.i32(r.status); w.bool(r.precise); w.i32(r.error); w.str(r.message); }
    function putHeading(w, h) {
        w.bool(h.success); w.i32(h.error); w.str(h.message);
        w.f64(h.magnetic_heading); w.f64(h.true_heading); w.f64(h.accuracy); w.f64(h.timestamp);
    }
    function putGeofence(w, e) {
        w.i32(e.geofence); w.str(e.name); w.i32(e.transition);
        w.f64(e.latitude); w.f64(e.longitude); w.f64(e.distance); w.f64(e.timestamp);
    }
    var PUT = {};
    PUT[CODEC_DATA] = putData; PUT[CODEC_PERMISSION] = putPermission; PUT[CODEC_HEADING] = putHeading; PUT[CODEC_GEOFENCE] = putGeofence;

    function readData(r) {
        return {
            success: r.bool(), error: r.i32(), message: r.str(),
            latitude: r.f64(), longitude: r.f64(), accuracy: r.f64(),
            altitude: r.f64(), has_altitude: r.bool(), altitude_accuracy: r.f64(),
            ground_speed: r.f64(), has_ground_speed: r.bool(), ground_speed_accuracy: r.f64(),
            course: r.f64(), has_course: r.bool(), course_accuracy: r.f64(),
            timestamp: r.f64(), is_mock: r.bool(), provider: r.str()
        };
    }
    function readOptions(r) {
        return {
            accuracy: r.opt(Reader.prototype.i32), interval_ms: r.opt(Reader.prototype.i32),
            min_interval_ms: r.opt(Reader.prototype.i32), distance_filter: r.opt(Reader.prototype.f64),
            timeout_ms: r.opt(Reader.prototype.i32), max_age_ms: r.opt(Reader.prototype.i32),
            background: r.opt(Reader.prototype.bool)
        };
    }

    // ArrayBuffer -> bytes this file wrote into it (see installUsedSizeFix at the end)
    var written = (typeof WeakMap !== "undefined") ? new WeakMap() : null;
    var usedSizeFix = false, ptrFix = false;
    function markWritten(ab, n) {
        if (!written || !(ab instanceof ArrayBuffer)) return;
        var old = written.get(ab);
        written.set(ab, (old === undefined || old < n) ? n : old);
    }

    function writeTo(ab, size, write) {
        var w = new Writer();
        write(w);
        var u8 = new Uint8Array(ab);
        if (w.bytes.length > Math.min(size, u8.length)) return -w.bytes.length;
        u8.set(w.bytes, 0);
        markWritten(ab, w.bytes.length);
        return w.bytes.length;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Callbacks: the dispatch queue that ExtensionCore drains every frame
    // ------------------------------------------------------------------------------------------------------------

    var queue = []; // packets (byte arrays)

    function GMFunction(handle) { this.handle = handle; this.released = false; }
    GMFunction.prototype.call = function (codec, value) {
        if (this.released) return;
        var w = new Writer();
        w.raw(this.handle);
        w.u8(CMD_EXECUTE);
        w.u8(TAG_ARRAY);
        w.u16(1);
        w.u8(TAG_TYPED_STRUCT);
        w.u32(codec);
        PUT[codec](w, value);
        queue.push(w.bytes);
    };
    GMFunction.prototype.release = function () {
        if (this.released) return;
        this.released = true;
        var w = new Writer();
        w.raw(this.handle);
        w.u8(CMD_RELEASE);
        queue.push(w.bytes);
    };
    function release(f) { if (f) f.release(); }

    // ------------------------------------------------------------------------------------------------------------
    // State
    // ------------------------------------------------------------------------------------------------------------

    var S = {
        lastError: "",
        simulation: false,
        updating: false, updatesCb: null, updatesOpts: {}, lastDelivered: null,
        singles: [],
        fences: {}, nextFence: 1, fenceCount: 0,
        latest: null,
        permissionPending: false, permissionCb: null, permissionToken: 0,
        browserPermission: PERM_NOT_DETERMINED, // from navigator.permissions, or learned from a geolocation call
        headingOn: false, headingCb: null, headingFilter: 0, lastHeading: -1000,
        watchId: null, watchHigh: null,
        orientationHandler: null, orientationEvent: null
    };

    function geo() { return (typeof navigator !== "undefined" && navigator.geolocation) ? navigator.geolocation : null; }
    function supported() { return !!geo() && (typeof isSecureContext === "undefined" || isSecureContext); }
    function nowUnix() { return Date.now() / 1000; }
    function setError(m) { S.lastError = m; }

    function failure(error, message) {
        return {
            success: false, error: error, message: message, latitude: 0, longitude: 0, accuracy: -1,
            altitude: 0, has_altitude: false, altitude_accuracy: -1, ground_speed: 0, has_ground_speed: false,
            ground_speed_accuracy: -1, course: 0, has_course: false, course_accuracy: -1, timestamp: nowUnix(),
            is_mock: false, provider: ""
        };
    }
    function permissionResult(status, precise, error, message) {
        var granted = status === PERM_WHEN_IN_USE || status === 4;
        return { granted: granted, status: status, precise: granted && precise, error: error, message: message };
    }
    function headingFailure(error, message) {
        return { success: false, error: error, message: message, magnetic_heading: 0, true_heading: -1, accuracy: -1, timestamp: nowUnix() };
    }
    function finite(v) { return typeof v === "number" && isFinite(v); }
    function wrap360(v) { v = v % 360; return v < 0 ? v + 360 : v; }
    function wrap180(v) { v = (v + 180) % 360; if (v < 0) v += 360; return v - 180; }
    function validCoords(lat, lon) { return finite(lat) && finite(lon) && lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180; }

    function toData(pos) {
        var c = pos.coords;
        var d = failure(OK, "");
        d.success = true;
        d.latitude = c.latitude;
        d.longitude = c.longitude;
        d.accuracy = finite(c.accuracy) ? c.accuracy : -1;
        if (finite(c.altitude)) { d.has_altitude = true; d.altitude = c.altitude; d.altitude_accuracy = finite(c.altitudeAccuracy) ? c.altitudeAccuracy : -1; }
        if (finite(c.speed) && c.speed >= 0) { d.has_ground_speed = true; d.ground_speed = c.speed; }
        if (finite(c.heading) && c.heading >= 0 && finite(c.speed) && c.speed > 0) { d.has_course = true; d.course = c.heading; }
        d.timestamp = (pos.timestamp || Date.now()) / 1000;
        d.provider = "browser";
        return d;
    }

    // --- permission as the browser reports it ---
    (function watchPermission() {
        try {
            if (typeof navigator !== "undefined" && navigator.permissions && navigator.permissions.query) {
                navigator.permissions.query({ name: "geolocation" }).then(function (p) {
                    var set = function () {
                        S.browserPermission = p.state === "granted" ? PERM_WHEN_IN_USE : p.state === "denied" ? PERM_DENIED : PERM_NOT_DETERMINED;
                        if (S.browserPermission === PERM_DENIED) onError(PERMISSION_DENIED, "the player has not allowed location access", false);
                    };
                    set();
                    p.onchange = set;
                }, function () {});
            }
        } catch (e) {}
    })();

    function permission() { return S.simulation ? PERM_WHEN_IN_USE : (supported() ? S.browserPermission : 2 /* Restricted */); }

    function canLocate(fn) {
        if (S.simulation) return OK;
        var why, err;
        if (!supported()) { why = "this browser has no location service (pages need https)"; err = UNSUPPORTED; }
        else if (S.browserPermission === PERM_WHEN_IN_USE) return OK;
        else {
            why = S.browserPermission === PERM_NOT_DETERMINED ? "no location permission yet: call location_request_permission first"
                : "the player has not allowed location access";
            err = PERMISSION_DENIED;
        }
        setError(fn + ": " + why);
        S.lastWhy = why;
        return err;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Positions
    // ------------------------------------------------------------------------------------------------------------

    // fresh: the browser answered a getCurrentPosition with maximumAge 0, so the fix is new whatever its timestamp
    // says (Chrome keeps the time a position was first seen while it does not move)
    function onFix(fix, fresh) {
        if (!(fix.timestamp > 0)) fix.timestamp = nowUnix();
        fix.success = true;
        fix.error = OK;
        if (!S.latest || fix.timestamp >= S.latest.timestamp) S.latest = fix;
        if (S.updating && S.updatesCb) {
            var df = S.updatesOpts.distance_filter || 0;
            var last = S.lastDelivered;
            if (fix.is_mock || df <= 0 || !last || distance(last.latitude, last.longitude, fix.latitude, fix.longitude) >= df) {
                S.lastDelivered = fix;
                S.updatesCb.call(CODEC_DATA, fix);
            }
        }
        var age = nowUnix() - fix.timestamp;
        var done = [];
        S.singles = S.singles.filter(function (s) {
            if (fresh || age <= 15 || fix.is_mock) { clearTimeout(s.timer); done.push(s.cb); return false; }
            return true;
        });
        done.forEach(function (cb) { cb.call(CODEC_DATA, fix); cb.release(); });
        Object.keys(S.fences).forEach(function (id) {
            var g = S.fences[id];
            var d = distance(fix.latitude, fix.longitude, g.lat, g.lon);
            var now = d <= g.radius ? 1 : 2;
            if (now === g.state) return;
            var first = g.state === 0;
            g.state = now;
            if (first && now === 2) return;
            g.cb.call(CODEC_GEOFENCE, { geofence: +id, name: g.name, transition: now, latitude: fix.latitude, longitude: fix.longitude, distance: d, timestamp: fix.timestamp });
        });
        if (done.length) applyDemand();
    }

    function onError(error, message, transient) {
        if (S.simulation) return;
        S.lastError = message;
        var f = failure(error, message);
        if (S.updating && S.updatesCb) S.updatesCb.call(CODEC_DATA, f);
        if (!transient && S.singles.length) {
            var done = S.singles;
            S.singles = [];
            done.forEach(function (s) { clearTimeout(s.timer); s.cb.call(CODEC_DATA, f); s.cb.release(); });
            applyDemand();
        }
    }

    function onGeoError(e) {
        if (e && e.code === 1) { S.browserPermission = PERM_DENIED; onError(PERMISSION_DENIED, "the player has not allowed location access", false); }
        else if (e && e.code === 3) onError(UNAVAILABLE, "no position right now (still trying)", true);
        else onError(UNAVAILABLE, "no position right now (still trying)" + (e && e.message ? ": " + e.message : ""), true);
    }

    // The browser is asked for a watch while updates run or single requests wait
    function applyDemand() {
        var g = geo();
        var active = !S.simulation && S.updating; // single requests ask the browser themselves (location_get_current)
        var high = false;
        if (S.updating) { var a = S.updatesOpts.accuracy; high = a === undefined || a <= ACC_HIGH || a > ACC_PASSIVE; }
        if (!g) return;
        if (S.watchId !== null && (!active || S.watchHigh !== high)) { g.clearWatch(S.watchId); S.watchId = null; S.watchFix = null; }
        if (active && S.watchId === null) {
            S.watchHigh = high;
            S.watchId = g.watchPosition(function (p) { S.browserPermission = PERM_WHEN_IN_USE; S.watchFix = toData(p); onFix(S.watchFix, true); }, onGeoError,
                { enableHighAccuracy: high, maximumAge: 0 });
        }
    }

    // ------------------------------------------------------------------------------------------------------------
    // Maths (the same formulas as the C++ core and the Android Java)
    // ------------------------------------------------------------------------------------------------------------

    var D2R = Math.PI / 180;
    function distance(lat1, lon1, lat2, lon2) {
        var p1 = lat1 * D2R, p2 = lat2 * D2R, dp = (lat2 - lat1) * D2R, dl = (lon2 - lon1) * D2R;
        var a = Math.sin(dp / 2) * Math.sin(dp / 2) + Math.cos(p1) * Math.cos(p2) * Math.sin(dl / 2) * Math.sin(dl / 2);
        return 2 * EARTH_RADIUS * Math.atan2(Math.sqrt(a), Math.sqrt(Math.max(0, 1 - a)));
    }
    function bearing(lat1, lon1, lat2, lon2) {
        var p1 = lat1 * D2R, p2 = lat2 * D2R, dl = (lon2 - lon1) * D2R;
        var y = Math.sin(dl) * Math.cos(p2), x = Math.cos(p1) * Math.sin(p2) - Math.sin(p1) * Math.cos(p2) * Math.cos(dl);
        if (x === 0 && y === 0) return 0;
        return wrap360(Math.atan2(y, x) / D2R);
    }
    function destination(lat, lon, b, dm) {
        var d = dm / EARTH_RADIUS, br = b * D2R, p1 = lat * D2R, l1 = lon * D2R;
        var sp2 = Math.sin(p1) * Math.cos(d) + Math.cos(p1) * Math.sin(d) * Math.cos(br);
        var p2 = Math.asin(Math.max(-1, Math.min(1, sp2)));
        var l2 = l1 + Math.atan2(Math.sin(br) * Math.sin(d) * Math.cos(p1), Math.cos(d) - Math.sin(p1) * sp2);
        return { latitude: Math.max(-90, Math.min(90, p2 / D2R)), longitude: wrap180(l2 / D2R) };
    }

    // ------------------------------------------------------------------------------------------------------------
    // Heading: device orientation events (phones and tablets)
    // ------------------------------------------------------------------------------------------------------------

    function headingSupported() {
        if (S.simulation) return true;
        if (typeof window === "undefined") return false;
        var api = ("ondeviceorientationabsolute" in window) || (typeof DeviceOrientationEvent !== "undefined");
        var touch = typeof navigator !== "undefined" && navigator.maxTouchPoints > 0; // desktops have the API but no compass
        return api && touch;
    }

    function onHeading(h) {
        if (!S.headingOn || !S.headingCb) return;
        if (h.success && S.lastHeading > -999 && Math.abs(wrap180(h.magnetic_heading - S.lastHeading)) < S.headingFilter) return;
        if (h.success) S.lastHeading = h.magnetic_heading;
        S.headingCb.call(CODEC_HEADING, h);
    }

    function startOrientation() {
        stopOrientation();
        var handler = function (e) {
            var mag;
            var acc = -1;
            if (typeof e.webkitCompassHeading === "number") { // iOS Safari: degrees from magnetic north
                mag = e.webkitCompassHeading;
                if (typeof e.webkitCompassAccuracy === "number" && e.webkitCompassAccuracy >= 0) acc = e.webkitCompassAccuracy;
            } else if (e.absolute && typeof e.alpha === "number") {
                mag = 360 - e.alpha;
            } else return;
            // the heading of the screen's top edge
            var angle = (screen.orientation && typeof screen.orientation.angle === "number") ? screen.orientation.angle : (window.orientation || 0);
            onHeading({ success: true, error: OK, message: "", magnetic_heading: wrap360(mag + angle), true_heading: -1, accuracy: acc, timestamp: nowUnix() });
        };
        var name = ("ondeviceorientationabsolute" in window) ? "deviceorientationabsolute" : "deviceorientation";
        var attach = function () { window.addEventListener(name, handler); };
        S.orientationHandler = handler;
        S.orientationEvent = name;
        if (typeof DeviceOrientationEvent !== "undefined" && typeof DeviceOrientationEvent.requestPermission === "function") {
            // iOS 13+: allowed only from a tap, so ask on the player's next tap
            var ask = function () {
                document.removeEventListener("touchend", ask, true);
                document.removeEventListener("click", ask, true);
                DeviceOrientationEvent.requestPermission().then(function (r) {
                    if (r === "granted") attach();
                    else onHeading(headingFailure(PERMISSION_DENIED, "the player has not allowed motion and orientation access"));
                }, function () { onHeading(headingFailure(PERMISSION_DENIED, "motion and orientation access failed")); });
            };
            document.addEventListener("touchend", ask, true);
            document.addEventListener("click", ask, true);
            S.orientationAsk = ask;
        } else attach();
    }

    function stopOrientation() {
        if (S.orientationHandler) window.removeEventListener(S.orientationEvent, S.orientationHandler);
        if (S.orientationAsk) {
            document.removeEventListener("touchend", S.orientationAsk, true);
            document.removeEventListener("click", S.orientationAsk, true);
        }
        S.orientationHandler = null;
        S.orientationAsk = null;
    }

    // ------------------------------------------------------------------------------------------------------------
    // The external functions (names from GMLocation.yy)
    // ------------------------------------------------------------------------------------------------------------

    var api = {};

    api.GMLocation_invocation_handler = function (ab, size) {
        if (queue.length === 0) return 0;
        var w = new Writer();
        var n = Math.min(queue.length, 65535);
        w.u8(TAG_ARRAY);
        w.u16(n);
        for (var i = 0; i < n; i++) w.raw(queue[i]);
        var u8 = new Uint8Array(ab);
        if (w.bytes.length > Math.min(size, u8.length)) return -w.bytes.length; // GML grows the buffer and asks again
        u8.set(w.bytes, 0);
        markWritten(ab, w.bytes.length);
        queue.splice(0, n);
        return w.bytes.length;
    };

    api.location_get_version = function () {
        return "GMLocation " + VERSION + " (" + (S.simulation ? "simulation" : "browser Geolocation API") + ((usedSizeFix && ptrFix) ? "" : ", HTML5 fixes missing: callbacks may fail") + ")";
    };
    api.location_last_error = function () { return S.lastError; };

    api.location_shutdown = function () {
        var singles = S.singles;
        S.singles = [];
        singles.forEach(function (s) { clearTimeout(s.timer); s.cb.call(CODEC_DATA, failure(CANCELLED, "location_shutdown was called")); s.cb.release(); });
        S.updating = false; release(S.updatesCb); S.updatesCb = null;
        S.headingOn = false; release(S.headingCb); S.headingCb = null; stopOrientation();
        Object.keys(S.fences).forEach(function (id) { release(S.fences[id].cb); });
        S.fences = {};
        if (S.permissionPending && S.permissionCb) {
            S.permissionCb.call(CODEC_PERMISSION, permissionResult(PERM_NOT_DETERMINED, false, CANCELLED, "location_shutdown was called"));
            S.permissionCb.release();
        }
        S.permissionPending = false; S.permissionCb = null; S.permissionToken++;
        S.simulation = false;
        applyDemand();
        return 0;
    };

    api.location_is_supported = function () { return (S.simulation || supported()) ? 1 : 0; };
    api.location_services_enabled = function () { return (S.simulation || supported()) ? 1 : 0; };
    api.location_get_permission = function () { return permission(); };
    api.location_is_precise = function () { return permission() === PERM_WHEN_IN_USE ? 1 : 0; };

    function finishPermission(r, token) {
        if (!S.permissionPending || token !== S.permissionToken) return;
        S.permissionPending = false;
        var cb = S.permissionCb;
        S.permissionCb = null;
        if (r.error !== OK) S.lastError = r.message;
        cb.call(CODEC_PERMISSION, r);
        cb.release();
    }

    api.location_request_permission = function (ab) {
        var r = new Reader(ab);
        r.bool(); // always: browsers have no background permission
        var cb = r.fn();
        if (S.permissionPending) {
            S.lastError = "location_request_permission: a request is already waiting for the player";
            cb.call(CODEC_PERMISSION, permissionResult(PERM_NOT_DETERMINED, false, BUSY, S.lastError));
            cb.release();
            return BUSY;
        }
        S.permissionPending = true;
        S.permissionCb = cb;
        var token = ++S.permissionToken;
        if (S.simulation) { finishPermission(permissionResult(PERM_WHEN_IN_USE, true, OK, ""), token); return OK; }
        if (!supported()) {
            finishPermission(permissionResult(2, false, UNSUPPORTED, "this browser has no location service (pages need https)"), token);
            return UNSUPPORTED;
        }
        // Browsers ask the player the first time the position is read
        geo().getCurrentPosition(function (p) {
            S.browserPermission = PERM_WHEN_IN_USE;
            finishPermission(permissionResult(PERM_WHEN_IN_USE, true, OK, ""), token);
            onFix(toData(p));
        }, function (e) {
            if (e && e.code === 1) {
                S.browserPermission = PERM_DENIED;
                finishPermission(permissionResult(PERM_DENIED, false, PERMISSION_DENIED, "the player has not allowed location access"), token);
            } else { // allowed, but no position yet
                S.browserPermission = PERM_WHEN_IN_USE;
                finishPermission(permissionResult(PERM_WHEN_IN_USE, true, OK, ""), token);
            }
        }, { enableHighAccuracy: false, maximumAge: Infinity, timeout: 60000 });
        return OK;
    };

    api.location_open_settings = function () {
        if (S.simulation) return OK;
        setError("location_open_settings: browsers have no settings page to open");
        return UNSUPPORTED;
    };

    api.location_get_last_known = function (ab) {
        var cb = new Reader(ab).fn();
        var err = canLocate("location_get_last_known");
        if (err !== OK) { cb.call(CODEC_DATA, failure(err, S.lastWhy)); cb.release(); return err; }
        if (S.simulation) { cb.call(CODEC_DATA, S.latest || failure(UNAVAILABLE, "no position received yet")); cb.release(); return OK; }
        geo().getCurrentPosition(function (p) { cb.call(CODEC_DATA, toData(p)); cb.release(); },
            function () { cb.call(CODEC_DATA, failure(UNAVAILABLE, "the browser has no known position yet")); cb.release(); },
            { maximumAge: Infinity, timeout: 0 });
        return OK;
    };

    api.location_get_current = function (ab) {
        var r = new Reader(ab);
        var o = r.opt(function () { return readOptions(this); }) || {};
        var cb = r.fn();
        var err = canLocate("location_get_current");
        if (err !== OK) { cb.call(CODEC_DATA, failure(err, S.lastWhy)); cb.release(); return err; }
        var timeout = (o.timeout_ms !== undefined && o.timeout_ms > 0) ? o.timeout_ms : 30000;
        var maxAge = o.max_age_ms !== undefined ? Math.max(0, o.max_age_ms) : 0;
        var acc = o.accuracy !== undefined && o.accuracy >= ACC_BEST && o.accuracy <= ACC_PASSIVE ? o.accuracy : ACC_HIGH;
        if (maxAge > 0 && S.latest && (nowUnix() - S.latest.timestamp) * 1000 <= maxAge) {
            cb.call(CODEC_DATA, S.latest);
            cb.release();
            return OK;
        }
        // While the browser's watch runs it reports every change, so its newest position is the current one. (Asked
        // again meanwhile, Chromium waits for the watch's next change, which never comes while the player stands still.)
        if (!S.simulation && S.watchId !== null && S.watchFix) {
            cb.call(CODEC_DATA, S.watchFix);
            cb.release();
            return OK;
        }
        var s = { cb: cb, accuracy: acc, timer: null };
        s.timer = setTimeout(function () {
            var i = S.singles.indexOf(s);
            if (i < 0) return;
            S.singles.splice(i, 1);
            S.lastError = "location_get_current: no position in time";
            cb.call(CODEC_DATA, failure(TIMEOUT, "no position in time"));
            cb.release();
            applyDemand();
        }, timeout);
        S.singles.push(s);
        // a watch reports only when the position changes: ask for a fresh position, or a still player never gets one
        if (!S.simulation) {
            geo().getCurrentPosition(function (p) { S.browserPermission = PERM_WHEN_IN_USE; onFix(toData(p), true); }, onGeoError,
                { enableHighAccuracy: acc <= ACC_HIGH, maximumAge: 0, timeout: timeout });
        }
        return OK;
    };

    api.location_start_updates = function (ab) {
        var r = new Reader(ab);
        var o = r.opt(function () { return readOptions(this); }) || {};
        var cb = r.fn();
        var err = canLocate("location_start_updates");
        if (err !== OK) { cb.call(CODEC_DATA, failure(err, S.lastWhy)); cb.release(); return err; }
        release(S.updatesCb);
        S.updatesCb = cb;
        S.updatesOpts = o;
        S.updating = true;
        S.lastDelivered = null;
        if (S.watchId !== null) { geo().clearWatch(S.watchId); S.watchId = null; S.watchFix = null; } // new options
        applyDemand();
        return OK;
    };

    api.location_stop_updates = function () {
        S.updating = false;
        release(S.updatesCb);
        S.updatesCb = null;
        applyDemand();
        return OK;
    };

    api.location_is_updating = function () { return S.updating ? 1 : 0; };

    api.location_get_latest = function (ab, size) {
        var d = S.latest || failure(UNAVAILABLE, "no position received yet");
        return writeTo(ab, size, function (w) { putData(w, d); }) >= 0 ? 0 : -1;
    };

    api.location_simulate = function (ab) {
        var d = readData(new Reader(ab));
        if (!validCoords(d.latitude, d.longitude)) {
            setError("location_simulate: latitude must be -90..90 and longitude -180..180");
            return INVALID_ARGUMENT;
        }
        d.success = true;
        d.error = OK;
        d.is_mock = true;
        if (!(d.timestamp > 0)) d.timestamp = nowUnix();
        if (!d.provider) d.provider = "simulated";
        onFix(d);
        return OK;
    };

    api.location_set_simulation = function (enabled) {
        enabled = !!enabled;
        if (S.simulation === enabled) return OK;
        S.simulation = enabled;
        applyDemand();
        if (S.headingOn) { if (enabled) stopOrientation(); else if (headingSupported()) startOrientation(); }
        return OK;
    };
    api.location_is_simulation = function () { return S.simulation ? 1 : 0; };

    api.location_simulate_heading = function (magnetic, trueHeading) {
        if (!finite(magnetic)) { setError("location_simulate_heading: heading must be a number"); return INVALID_ARGUMENT; }
        S.lastHeading = -1000;
        onHeading({ success: true, error: OK, message: "", magnetic_heading: wrap360(magnetic),
            true_heading: (finite(trueHeading) && trueHeading >= 0) ? wrap360(trueHeading) : -1, accuracy: 0, timestamp: nowUnix() });
        return OK;
    };

    api.location_heading_is_supported = function () { return headingSupported() ? 1 : 0; };

    api.location_start_heading = function (ab) {
        var r = new Reader(ab);
        var filter = r.f64();
        var cb = r.fn();
        if (!finite(filter) || filter < 0) {
            setError("location_start_heading: filter_degrees must be 0 or more");
            cb.call(CODEC_HEADING, headingFailure(INVALID_ARGUMENT, "filter_degrees must be 0 or more"));
            cb.release();
            return INVALID_ARGUMENT;
        }
        if (!headingSupported()) {
            setError("location_start_heading: this device has no compass");
            cb.call(CODEC_HEADING, headingFailure(UNSUPPORTED, "this device has no compass"));
            cb.release();
            return UNSUPPORTED;
        }
        release(S.headingCb);
        S.headingCb = cb;
        S.headingOn = true;
        S.headingFilter = filter;
        S.lastHeading = -1000;
        if (!S.simulation) startOrientation();
        return OK;
    };

    api.location_stop_heading = function () {
        if (!S.headingOn) return OK;
        S.headingOn = false;
        release(S.headingCb);
        S.headingCb = null;
        stopOrientation();
        return OK;
    };

    api.location_geofence_add = function (ab) {
        var r = new Reader(ab);
        var lat = r.f64(), lon = r.f64(), radius = r.f64(), name = r.str(), cb = r.fn();
        if (!validCoords(lat, lon) || !finite(radius) || radius <= 0) {
            setError("location_geofence_add: latitude must be -90..90, longitude -180..180 and radius > 0");
            cb.release();
            return INVALID_ARGUMENT;
        }
        if (S.nextFence >= 0x7FFFFFFF) S.nextFence = 1;
        var id = S.nextFence++;
        S.fences[id] = { lat: lat, lon: lon, radius: radius, name: name, cb: cb, state: 0 };
        return id;
    };

    api.location_geofence_remove = function (id) {
        var g = S.fences[id | 0];
        if (!g) { setError("location_geofence_remove: no geofence " + id); return INVALID_HANDLE; }
        delete S.fences[id | 0];
        g.cb.release();
        return OK;
    };

    api.location_geofence_clear = function () {
        Object.keys(S.fences).forEach(function (id) { S.fences[id].cb.release(); });
        S.fences = {};
        return OK;
    };

    api.location_geofence_count = function () { return Object.keys(S.fences).length; };

    api.location_geofence_get_state = function (id) {
        var g = S.fences[id | 0];
        if (!g) { setError("location_geofence_get_state: no geofence " + id); return INVALID_HANDLE; }
        return g.state;
    };

    api.location_distance = function (a, b, c, d) { return distance(+a, +b, +c, +d); };
    api.location_bearing = function (a, b, c, d) { return bearing(+a, +b, +c, +d); };
    api.location_destination = function (ab, len, rab, rsize) {
        var r = new Reader(ab);
        var p = destination(r.f64(), r.f64(), r.f64(), r.f64());
        writeTo(rab, rsize, function (w) { w.f64(p.latitude); w.f64(p.longitude); });
        return 0;
    };

    // The names GameMaker calls (externalName in GMLocation.yy)
    var root = (typeof window !== "undefined") ? window : this;
    Object.keys(api).forEach(function (k) { root["__EXT_NATIVE__" + k] = api[k]; });

    // ------------------------------------------------------------------------------------------------------------
    // Two things the HTML5 runner needs that the native runners don't (both found 2026-12-09, runtime 2024.14.4.268).
    // Both need names the export renames, so they are read once from the game's own script (same origin, just loaded).
    // ------------------------------------------------------------------------------------------------------------

    var gameSource = (function () {
        try {
            var scripts = document.getElementsByTagName("script");
            for (var i = 0; i < scripts.length; i++) {
                var src = scripts[i].src;
                if (!src || src.indexOf("tph_") >= 0 || src.indexOf("html5game/") < 0) continue;
                var xhr = new XMLHttpRequest();
                xhr.open("GET", src, false); // synchronous: both fixes must be in place before the game's first frame
                xhr.send(null);
                // the export wraps long lines after ; , { } ( ) at places that change per build: join them (only searched, never run)
                if (xhr.status === 200 || xhr.status === 0) return xhr.responseText.replace(/([;,{}()])\r?\n/g, "$1");
            }
        } catch (e) {}
        return "";
    })();

    // 1. The generated GML hands its dispatcher the external function itself
    // (new __GMNativeFunctionDispatcher(__GMLocation_invocation_handler, ...)). The HTML5 compiler does not know an
    // extension function as a value: it reads it as a variable of `self`, renamed through the export's name table
    // (__GMLocation_invocation_handler : "_Z9"), which is undefined, and no callback would ever arrive. So that
    // variable is given to every object, as the function GameMaker then calls with (self, other, address, size).
    // Non-enumerable: structs don't list it.
    (function installHandlerValue() {
        var name = "__GMLocation_invocation_handler";
        var keys = [name];
        var m = /__GMLocation_invocation_handler\s*:\s*"(\w+)"/.exec(gameSource);
        if (m) keys.push(m[1]);
        var fn = function (self, other, ab, size) { return api.GMLocation_invocation_handler(ab, size); };
        keys.forEach(function (key) {
            try {
                if (!Object.prototype.hasOwnProperty(key))
                    Object.defineProperty(Object.prototype, key, { value: fn, writable: true, configurable: true, enumerable: false });
            } catch (e) {}
        });
    })();

    // 3. ExtensionCore tells callbacks apart by int64(ptr(callback)), kept as keys of a ds_map. Two HTML5 runner
    // faults break that:
    //  a. ptr() gives every function 0 (an 8-byte ArrayBuffer holding real(function), which int64() reads as 0),
    //     where native runners give each function its own address. The runner's ptr() is wrapped: a method gets a
    //     number of its own (the same each time), a script function (a number from 100000 up) keeps its number.
    //     Every other argument goes to the original ptr() unchanged.
    //  b. ds_map hashes an object key (an int64 is a Long object) through a table whose type names the export's
    //     minifier renamed, so every int64 key hashes to 0 and all callbacks share one entry. The runner's map-key
    //     function is wrapped: an int64 key becomes its value. Other keys go to the original unchanged.
    (function installHandleFix() {
        if (typeof WeakMap === "undefined") return;
        var p = /function (\w+)\((\w+)\)\{if\(\2 instanceof ArrayBuffer\)return \2;if\(\2 instanceof Array\)\w+\("ptr argument is an array"\)/.exec(gameSource);
        var k = /function (\w+)\((\w+)\)\{var \w+=\2;switch\(typeof\(\2\)\)\{case "object":if\(\2\.id!==undefined\)/.exec(gameSource);
        if (!p || !k || typeof root[p[1]] !== "function" || typeof root[k[1]] !== "function" || typeof Long === "undefined") return;
        if (!root[p[1]].__gmlocation) {
            var ptrOriginal = root[p[1]];
            var ids = new WeakMap(), next = 1000000000;
            var ptrWrapped = function (v) {
                if (typeof v === "function") {
                    var id = ids.get(v);
                    if (id === undefined) { id = next++; ids.set(v, id); }
                    return id;
                }
                if (typeof v === "number" && v >= 100000 && v < 1000000000 && Math.floor(v) === v) return v;
                return ptrOriginal.apply(this, arguments);
            };
            ptrWrapped.__gmlocation = true;
            root[p[1]] = ptrWrapped;
        }
        if (!root[k[1]].__gmlocation) {
            var keyOriginal = root[k[1]];
            var keyWrapped = function (v) {
                if (v instanceof Long) return "int64:" + v.toString();
                return keyOriginal.apply(this, arguments);
            };
            keyWrapped.__gmlocation = true;
            root[k[1]] = keyWrapped;
        }
        ptrFix = true;
    })();

    // 2. buffer_read(buffer_string) stops at the buffer's used size, and bytes written here (into the buffer's
    // ArrayBuffer) don't raise it: every string would read as "" without moving past its bytes, and everything after
    // it would be misread. So the runner's buffer-read method is wrapped: before it reads a buffer this file wrote
    // into, it raises that buffer's used size to cover what was written.
    (function installUsedSizeFix() {
        // while(this.<pos><this.<used>){var _x=0;_y=-1;_z=this.<view>.getUint8(this.<pos>++
        var re = /while\(this\.(\w+)<this\.(\w+)\)\{var \w+=0;\w+=-1;\w+=this\.(\w+)\.getUint8\(this\.\1\+\+/;
        var m = re.exec(gameSource);
        if (!m) return;
        var used = m[2], view = m[3];
        // the method holding that loop: the last "<Class>.prototype.<method>=function" before it
        var start = gameSource.lastIndexOf(".prototype.", m.index);
        while (start > 0 && /\w/.test(gameSource.charAt(start - 1))) start--;
        var cm = /^(\w+)\.prototype\.(\w+)=function/.exec(gameSource.slice(start, start + 120));
        if (!cm || typeof root[cm[1]] !== "function") return;
        var proto = root[cm[1]].prototype, method = cm[2];
        var original = proto[method];
        if (typeof original !== "function" || original.__gmlocation) return;
        var wrapped = function () {
            var v = this[view];
            if (written && v && v.buffer) {
                var n = written.get(v.buffer);
                if (n !== undefined) {
                    written.delete(v.buffer);
                    if (typeof this[used] === "number" && this[used] < n) this[used] = n;
                }
            }
            return original.apply(this, arguments);
        };
        wrapped.__gmlocation = true;
        proto[method] = wrapped;
        usedSizeFix = true;
    })();
})();
