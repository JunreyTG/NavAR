# Campus AR

Local Flutter platform-view plugin. Android uses ARCore plus an OpenGL ES camera
background and supplied glTF triangle meshes. iOS uses ARKit world tracking,
SceneKit geometry and `gravityAndHeading` alignment. No third-party cloud API key
is required.

The first accurately located camera position and a detected horizontal ground
plane establish a local GPS-to-world origin. East/north offsets use Earth radius
6,371,000 m and longitude scaled by cos(latitude). Arrows hover 3.5 cm above
this plane. The supplied destination pin begins 1.75 m above the target's GPS
coordinate, turns once every 16 seconds, and pulses gold on arrival. The models
have maroon and gold primitive materials and decoded vertex normals. These
heights are relative to a local plane, not surveyed building elevations.

Android estimates true rear-camera heading from a magnetic rotation vector
and geomagnetic declination. The camera's world yaw registers geographic north
with the AR frame. Circular interpolation filters heading and alignment;
`Pose.makeInterpolated` performs quaternion SLERP for arrow and pin rotation.
iOS uses north-aligned ARKit camera pose and `simd_slerp`. Flutter receives the
projected pin position at 10 Hz and renders a screen-aligned name/distance
billboard. Objects behind the camera display an off-screen direction hint.

One supplied arrow model is drawn at each remaining intermediate walkway node,
facing its outgoing segment. The final coordinate is reserved for the supplied
location pin. The application advances nodes within 3 m with valid GPS accuracy
within 10 m. Arrival within 5 m changes the pin to a pulsing gold highlight.
Route updates replace the active node list; recalibration clears old ground
geometry. Poor or stale GPS, lost tracking, or undetected ground hides geometry.
The AR screen triggers rerouting beyond 8 m from the remaining route line, with
one in-flight request and a 10-second cooldown.

This is GPS/compass registration over local visual AR tracking. It is not a
surveyed, VPS-localized or rooftop anchor. GPS error, compass interference,
terrain changes and inaccuracies in the campus walkway graph affect placement.
No building mesh or real-world depth occlusion is available. Validate outdoors
on campus before relying on placement around walls, stairs or other obstacles.

Run a full Flutter restart on an ARCore-capable Android phone (API 24+) with
Google Play Services for AR, or an ARKit-capable iPhone. Allow camera and
precise location, hold the phone upright, and slowly scan the ground. Use
Recalibrate if the visual/GPS origin drifts. The browser retains camera preview
and map navigation and explicitly reports that native AR is unavailable.

Android build: `flutter build apk --debug`.
For a physical phone, configure the complete backend API URL, for example
`flutter run --dart-define=API_BASE_URL=http://YOUR_PC_LAN_IP:8000/api/v1`
in a debug build. Release builds require an HTTPS backend URL.
iOS build on macOS: `flutter pub get`, `cd ios`, `pod install`, then
`flutter build ios --no-codesign` from the app folder. Camera permission macros
are enabled in the supplied Podfile. Physical-device plane detection, compass
alignment, lifecycle recovery and route corner behavior require field testing.

Verification on this Windows workspace: Flutter analysis clean, 10 Flutter
tests passed, web build succeeded, and the ARM64 Android release build passed
including release lint. Android verification used native engine libraries
from the installed SDK cache with its matching engine revision and official
embedding dependency manifest. iOS compilation requires macOS and was not run.
