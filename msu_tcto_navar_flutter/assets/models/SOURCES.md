# AR model sources

User-supplied models:

- Arrow by rishabh mishra (`Arrow by rishabh mishra - 3F_Vx_MI-dl.glb`).
- Map Marker by Chris Ross (source ID `6ij4nru_NPh`).

`tools/prepare_ar_models.py` converts these original GLB files to self-contained `arrow_3d.gltf` and `location_pin_3d.gltf` files. Each output retains the original filename and creator in glTF asset metadata. Conversion expands indexed triangles, computes face normals, normalizes scale and pivot, and applies MSU Maroon (#720044) and Gold (#FFB300) materials. The arrow is 1.4 meters wide with its tip facing -Z. The pin is 1.2 meters tall, upright, with its tip at local Y=0. No external buffers or textures are required.

To regenerate from the original files:

```powershell
python tools/prepare_ar_models.py "path/to/Arrow.glb" "path/to/Map Marker.glb"
```

The earlier generated `arrow.glb` placeholder is no longer registered or loaded.


## Camera-view arrow (1.0.11)

The Camera view uses the user-supplied **Arrow by apelab**, source file `Arrow by apelab - 5Qfnyb5ugK0.glb`. The original file is retained as `camera_arrow_source.glb`; `tools/prepare_camera_arrow.py` produces the embedded-buffer `camera_arrow_3d.gltf` used by Flutter. The original 24 triangles and purple material are preserved. The source +X forward axis is normalized to -Z, its flat face lies in XZ, and its thickness is retained. Native AR continues to use the separate ground-arrow asset.

Camera view renders the actual mesh with perspective projection, depth sorting and directional shading using Flutter Canvas. It rotates relative to the next route waypoint and compass heading, without a native AR session or ground anchor. The visual regression preview covers forward, right and behind headings.
