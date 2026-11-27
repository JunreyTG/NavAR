# MSU-TCTO NavAR Flutter

Flutter mobile app for MSU-TCTO campus wayfinding and navigation.

The Figma-inspired interface starts with guest access and a getting-started
screen. The campus gallery has photo cards, short descriptions, building and
office views, search, and zone/category filters. Destination details connect
to the map and live GPS walking routes. Navigation offers map or camera view,
with a dark direction HUD and a destination arrival sheet. Supported phones
render native ground arrows and a destination pin through ARCore/ARKit. See
[Campus AR](plugins/campus_ar/README.md) for calibration and accuracy limits.

After updating, restart the backend to migrate and seed gallery metadata,
then run `flutter pub get` and restart Flutter. Office-specific photos can be
updated through the backend `image_url`, `image_caption`, and `image_source`
fields. Four destinations currently use labelled campus overview images.
Photo credits are recorded in [SOURCES.md](assets/gallery/SOURCES.md).

## Structure

```text
lib/
  app/          App shell and routing entry points
  core/         Shared configuration and theme
  models/       Data transfer and domain models
  screens/      Feature screens
  services/     API and platform services
  widgets/      Shared UI components
```

Android, iOS and web runners are included. GPS permission is requested for
navigation; the campus center is used only for the initial camera position.
Android defaults to `http://10.0.2.2:8000/api/v1`, web to
`http://localhost:8000/api/v1`. Set `API_BASE_URL` with `--dart-define` for other
devices and hosts. Use HTTPS for Android release builds.

The placeholder campus overlay is disabled. Replace `assets/msu_map.png` with
a calibrated north-up raster before enabling `ENABLE_CAMPUS_OVERLAY=true`.
See [implementation notes](../IMPLEMENTATION_NOTES.md) for the required bounds.

Run `flutter analyze`, `flutter test`, and `flutter run` from this folder.
