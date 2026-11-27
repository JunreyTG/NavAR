NavAR release download page

Local computer: http://localhost:8080
Same Wi-Fi phone: http://192.168.0.47:8080
Direct APK: http://192.168.0.47:8080/NavAR-release.apk

The published universal debug APK is version 1.0.12 (build 13), uses the supplied icon/logo,
and points to http://192.168.0.47:8000/api/v1. The Android release permits local
HTTP only for this configured LAN address, the emulator host and localhost.
Keep the computer, download server and backend running while testing.

The download server exposes only the HTML page, logo and APK, not the repository
or backend .env. Its process ID is recorded in server.pid. To stop it:
Stop-Process -Id (Get-Content .\release-download\server.pid)

Windows firewall access requires Administrator privileges on this computer.
The enable-wifi.ps1 script permits only ports 8080 and 8000 from the local
subnet through Wi-Fi, scoped to the current download/API executables and IP.
When present, it disables conflicting Windows-generated TCP query blocks for
those exact executables. No existing block rules were disabled during this
setup because the existing Python entries were allow rules.
restore-firewall.ps1 restores any saved block rules and removes
the added allow rules. Both firewall scripts must run as Administrator.

If the Wi-Fi IP changes, rebuild with the new API URL, update the Android
network_security_config.xml LAN address, and update the firewall script.

Camera view now uses GPS and compass guidance without ARCore installation.
If the compass is missing or readings are poor, use Map view.

Camera directions are relative: Forward, Right, Left, Behind you. The arrow smoothly turns with compass updates and has a soft pulse.

Version 1.0.4 adds Map, Camera, and native AR modes. Start guidance selects installed AR or camera; Set up AR is explicit on supported phones. AR failure falls back to camera; camera failures or 15 seconds of poor sensor readings fall back to Map.

Version 1.0.5 adds pathway-snapped map markers, smooth route-constrained movement, follow/recenter, GPS uncertainty circles, and off-route recalculation. Arrival still uses actual GPS.

Version 1.0.6 uses a full-screen route map, a Map/Camera/AR dropdown, and collapsible route details. Tap the destination or chevron to show/hide details.

Version 1.0.7 replaces camera/AR arrows with broad cyan chevron trails based on the supplied reference. Camera guidance is a perspective overlay; native AR uses tracked ground.

Version 1.0.8 adds a live floating office destination card in Camera/AR, tap-to-open office details, and personalized GPS-gated arrival messaging without repeated prompts.

Version 1.0.9 fixes phone API connectivity and lists building groups with every individual office. Published builds use the explicit Wi-Fi API URL. The current catalog has 11 office records across 9 building labels.

Version 1.0.10 adds a Map / Camera / AR selector to the destination navigation screen, automatic Camera view for phones without native AR, and GPS/compass camera overlay guidance. Published with the Wi-Fi backend URL.

Version 1.0.11 uses the supplied Arrow by apelab as the Camera view mesh, preserving its purple material and rendering solid depth with compass-driven orientation without ARCore.

Version 1.0.12 uses the physical rear-camera compass axis, geographic north correction, and sensor-driven arrow repainting without waiting for GPS or restarting an animation. Rotation is validated for a stationary user, tilt, landscape roll and north crossing.
