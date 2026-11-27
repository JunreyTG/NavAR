# Local flutter_compass changes

Vendored flutter_compass 0.8.1, retaining its MIT license. The app supplies the Android Gradle plugin instead of the legacy AGP 4.1.1 buildscript.

Android emits a separate rear-camera heading in event slot 1. It projects the physical -device-Z axis from the unremapped sensor rotation matrix onto east/north, so display rotation and device tilt cannot substitute the top edge for the camera direction. A camera axis nearly parallel to vertical emits NaN, which the app treats as unavailable. Rotation-vector fusion is preferred, with accelerometer/magnetometer fallback. Invalid fallback rotation matrices are discarded. Compass reliability is taken from rotation-vector or magnetic sensors, not unrelated accelerometer status.

The local msutcto/compass_location method channel accepts current coordinates to calculate Android magnetic declination with GeomagneticField. Camera heading is corrected to geographic north to match route bearings. Sampling requests 20 ms intervals and emission is capped at 50 Hz; actual device rates vary. iOS camera-mode magnetic heading is corrected using CoreLocation true-minus-magnetic heading when available.

Pure Java verification: compile CameraHeading.java with tools/tests/CameraHeadingTest.java and run com.hemanthraj.fluttercompass.CameraHeadingTest. Checks cover cardinal directions, landscape roll, tilt, magnetic declination, vertical-axis rejection and two full turns.
