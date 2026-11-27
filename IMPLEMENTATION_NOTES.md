The backend is now separated into app/config.py, database.py, models.py,
schemas.py, spatial.py, graph.py, seed.py, and routers/pois.py and routing.py.
Run main.py from msu_tcto_navar_backend as before. Startup adds missing walkway
tables and seeds the existing 11 nodes and 12 edges without replacing POIs.
Both route endpoints use those persisted edges. Route distances include the
connections from the user's position to the nearest node and from the final
node to the POI; these short connections are straight segments, not surveyed
walkways. Existing graph geometry still needs campus verification.

The Flutter API base includes /api/v1. Android defaults to
http://10.0.2.2:8000/api/v1; web defaults to http://localhost:8000/api/v1.
For a physical device or iOS simulator, pass the full backend API base:
flutter run --dart-define=API_BASE_URL=https://your-host/api/v1
Android debug builds permit local HTTP. Release builds should use HTTPS.
GPS uses foreground permission checks, an initial position, and a position
stream. Navigation requires a real position; the campus anchor is only the
initial map center. Test GPS permissions and accuracy on a device.

The 1x1 assets/msu_map.png is not a usable calibrated campus map. Its overlay
is disabled by default. Replace it with a north-up campus raster registered
to southwest (5.0360,119.7425), northeast (5.0405,119.7452), verify against
known ground control points, then enable with:
--dart-define=ENABLE_CAMPUS_OVERLAY=true
No synthetic image was substituted for a geographic source.

Backend checks: install requirements-dev.txt, then python -m unittest
test_routing -v. Flutter checks: flutter analyze and flutter test.

The Figma-inspired guest flow now opens Welcome → Getting started → Campus
gallery. The gallery supports building groups and individual offices, search,
zone/category filters, photo cards, descriptions, destination details and map
switching. Backend POIs include description, image_url, image_caption and
image_source, with an additive startup migration for existing SQLite files.
Admin create/update accepts these fields; seed metadata never overwrites edits.
Restart the backend after updating so old databases receive the new columns.

Seven local reference photos come from the official MSU-TCTO site; see
msu_tcto_navar_flutter/assets/gallery/SOURCES.md for credits. Four destinations
use an explicitly labelled campus overview pending office photos. HTTPS photo
URLs or local bundled asset paths can be set through the POI admin endpoint.

Navigation offers the route map and optional live camera guidance. The dark HUD
uses the selected POI, next waypoint bearing, GPS progress, remaining distance
and 80 m/min walking time. Arrival requires the last waypoint within 4 m and
GPS accuracy within 10 m; cancel returns to browsing. Camera guidance uses
native ARCore/ARKit ground tracking on supported phones.
Account login remains deferred. Live office hours, contacts and announcements
are not fabricated. Camera/GPS still require testing on physical devices.

Native AR guidance now replaces the fixed camera chevrons on Android/iOS.
The local campus_ar plugin renders extruded ground arrows along the immediate
route segment, a floating GPS destination pin, and a projected Flutter billboard
with live distance. Progress advances within 4 m with GPS accuracy within 10 m.
ARCore and ARKit track detected ground, using GPS/compass registration and
quaternion SLERP.
Browser camera view remains a preview and explicitly states that native AR
requires Android/iOS. See msu_tcto_navar_flutter/plugins/campus_ar/README.md for deployment, registration
accuracy, terrain assumptions and device validation.


Camera guidance update (2026-10-16)
The navigation Camera view now uses the regular camera plugin and
flutter_compass, without creating an ARCore/ARKit session or requesting
Google Play Services for AR installation. The screen-space arrow uses the
bearing to NavigationProgress.nextPoint, smoothed against the device heading.
Map view preserves the same progress and destination.
The arrow is hidden for GPS error, accuracy worse than 15 m, location older
than 15 seconds, missing compass, heading older than 5 seconds, or reported
heading error worse than 25 degrees. Android compass accuracy is a sensor
quality estimate, not a measured angular error. The screen explains the issue
and keeps Map view accessible. Devices without a compass use map navigation.
This is approximate outdoor camera guidance, not ground-anchored AR.
Physical-device validation: grant camera/location permissions; test turning
left/right and crossing north; walk a route corner; disturb the compass;
check poor GPS; deny camera; switch views; background and resume the app.

Build note: flutter_compass 0.8.1 is vendored under plugins/flutter_compass with its MIT license. Its obsolete AGP 4.1.1 buildscript dependency is removed so it uses the app-provided Android Gradle plugin.


Camera direction update (version 1.0.3, build 4)
Camera guidance now displays Forward, Right, Left, or Behind you relative to
the phone, replacing camera-mode bearing degrees and cardinal route wording.
Labels use a five-degree dead band around direction boundaries to avoid flicker.
The new gradient arrow has a soft pulse and smooth 160 ms rotation, updating
on every compass sample. Unwrapped turns prevent a full spin across north.
Reduced-motion settings disable pulse and rotation animation. The overlay
fits the available space below the status panel. Sensor-quality gates and
map fallback remain in place. Three new tests cover relative directions,
label hysteresis, live updates, and crossing north by the shortest arc.


Three navigation modes (version 1.0.4, build 5)
Navigation opens on Map. Start guidance checks runtime AR availability and
chooses native AR when installed/ready, otherwise camera/compass guidance.
The mode selector always offers Map and Camera. AR is enabled only when
support is confirmed; supported phones needing installation show Set up AR.
Only an explicit AR selection can request Google Play Services for AR setup.
Unknown, timeout, unsupported, and missing-plugin capability results never
trigger installation. Android checks availability again before requestInstall.
AR setup cancellation or terminal session errors switch to camera guidance.
A camera failure switches to Map. Fifteen consecutive foreground seconds
of unreliable GPS/compass in camera mode switch to Map with an explanation.
Map retains location, route progress, and destination across all transitions.
The previous camera/platform view is released before another mode opens.
Android uses ARCore; iOS uses the existing ARKit integration with a support
check. The Android APK is built here; iOS and real sensor/AR behavior still
require physical-device validation. Temporary AR tracking loss keeps the
scan/recovery instructions visible, with Camera and Map available manually.
Runtime capability APIs follow https://developers.google.com/ar/develop/java/enable-arcore .


Route-following map (version 1.0.5, build 6)
Map navigation now projects accurate, fresh GPS fixes onto nearby route segments.
Entry snap distance is 12 m; an already snapped marker stays snapped within
18 m to avoid flicker. Accuracy must be positive and at most 15 m, timestamp
at most 15 seconds old, and the location stream must be healthy. At ambiguous
crossings/parallel segments within 3 m, the current route leg is preferred.
Marker interpolation uses cumulative distance along the polyline (650 ms),
so it follows corners instead of drawing a diagonal through buildings.
No elapsed-time movement is invented: repeated identical GPS fixes stay put.
Uncertain/stale positions show the raw reported fix with an accuracy circle.
Accurate GPS more than 25 m away from the route shows Off route and an explicit
Recalculate route action. Recalculation retains the old route on API failure.
Map follows the marker by default; user gestures pause following and the
location button resumes/recenters at the current zoom. The map occupies the
space between navigation controls, keeping the marker and map controls clear.
Raw GPS continues to drive navigation progress and arrival; display snapping
cannot manufacture arrival or alter the location supplied to native AR.
Nine new tests verify projection, stationary fixes, corner interpolation,
off-route/poor/stale GPS, ambiguous paths, follow/recenter, and recalculation UI.
Outdoor validation is still needed against the actual campus walkway geometry.


Full-screen navigation layout (version 1.0.6, build 7)
The route map fills the navigation viewport. Map/Camera/AR selection is now
in a compact top-toolbar dropdown, with AR availability restrictions retained.
Route details are collapsed initially; tap the destination or chevron to show
metrics, floor, sensor status, auto guidance, or AR recalibration. Details
scroll within a bounded height on small/landscape screens. The route end
button, mode dropdown, remaining distance, and instruction stay accessible.
Full-screen map overlays reserve space for toolbar/details and the bottom
instruction so follow/recenter, route status, and attribution stay visible.
Camera mode uses the same collapsible controls and retains the animated arrow.
Dropdown switching and disclosure behavior are covered by two new widget tests.


Cyan reference chevron trail (version 1.0.7, build 8)
Replaced the circular camera arrow with eight broad, flat cyan chevron bands
that taper into the distance, matching the supplied reference style. Compass
yaw curves/turns the perspective overlay with shortest-arc interpolation;
Left/Forward/Right/Behind you labels remain upright. A gentle travelling pulse
highlights the bands. Camera perspective remains an approximate screen overlay.
Android ARCore and iOS ARKit use the same cyan palette and broader, thinner
world-space chevrons (1.3 m wide, 0.018 m extrusion), spaced 1.8 m along the
immediate route segment. Native AR arrows stay on the tracked ground and do
not extend beyond the next waypoint or 25 m horizon. Android uses per-chevron
opacity modulation; iOS uses a gentle opacity action. Camera/iOS respect
reduced-motion settings. The cyan visual baseline is test/previews/cyan-trail.png.
The horizon test uses unrounded distance so a valid 24.9 m sample is not
incorrectly rejected after rounding to 25 m. Physical AR validation and iOS
compilation require supported devices/toolchains outside this Windows build.


Arrival and floating office card (version 1.0.8, build 9)
Camera and AR views now show an interactive destination card with office name,
building/floor, approximate live straight-line GPS distance, and uncertainty.
Tap it to open the office photo, description, zone/location, and live distance
in a bottom-sheet modal. Walking-route distance remains in the route display.
Existing arrival detection is now checked on initial entry and foreground
resume as well as GPS updates. It requires the final route waypoint within
4 m, GPS accuracy within 10 m, and a fresh, valid GPS fix. Arrival names the
office, shows its photo and building/floor, and updates the navigation message.
Continue navigation acknowledges the prompt instead of reopening it on each
GPS fix. If office details are open, arrival is deferred until that sheet
closes. Rerouting resets the acknowledgement for the new route. Camera
chevrons hide when an accurate fix reports arrival; the card says Arrived.
Two new tests cover office location/distance updates, tapping, arrival state,
and uncertainty. Thirty-four tests pass and Flutter analysis is clean.
Generated debug artifacts were removed after disk exhaustion prevented the
first test run; source files and the published APK were preserved.
