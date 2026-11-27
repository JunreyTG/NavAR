"""Convert supplied GLB models to themed, meter-scale, self-contained glTF assets.
Usage: python tools/prepare_ar_models.py ARROW.glb PIN.glb
Only static triangle meshes are supported; unsupported features fail explicitly.
"""
import base64
import json
import math
from pathlib import Path
import struct
import sys

MAROON = [114 / 255, 0, 68 / 255, 1]
GOLD = [1, 179 / 255, 0, 1]


def convert(source, target, kind, author):
    raw = source.read_bytes()
    magic, version, length = struct.unpack_from('<III', raw)
    if magic != 0x46546C67 or version != 2 or length != len(raw):
        raise ValueError('Expected a valid glTF 2.0 binary')
    chunks = {}
    offset = 12
    while offset < len(raw):
        size, tag = struct.unpack_from('<II', raw, offset)
        chunks[tag] = raw[offset + 8:offset + 8 + size]
        offset += 8 + size
    doc = json.loads(chunks[0x4E4F534A])
    if doc.get('extensionsRequired') or any('matrix' in n or 'rotation' in n or 'scale' in n or 'translation' in n for n in doc['nodes']):
        raise ValueError('Bake transforms/extensions before converting')
    binary = chunks[0x004E4942]
    def read(index):
        a = doc['accessors'][index]
        if 'sparse' in a: raise ValueError('Sparse accessors unsupported')
        view = doc['bufferViews'][a['bufferView']]
        component, size = {5126: ('f', 4), 5125: ('I', 4), 5123: ('H', 2), 5121: ('B', 1)}[a['componentType']]
        width = {'SCALAR': 1, 'VEC3': 3}[a['type']]
        start = view.get('byteOffset', 0) + a.get('byteOffset', 0)
        stride = view.get('byteStride', width * size)
        return [struct.unpack_from('<' + component * width, binary, start + i * stride) for i in range(a['count'])]
    all_positions = [v for mesh in doc['meshes'] for primitive in mesh['primitives'] for v in read(primitive['attributes']['POSITION'])]
    low = [min(v[i] for v in all_positions) for i in range(3)]
    high = [max(v[i] for v in all_positions) for i in range(3)]
    scale = (1.4 / (high[0] - low[0])) if kind == 'arrow' else (1.2 / (high[1] - low[1]))
    def transform(v):
        x = (v[0] - (low[0] + high[0]) / 2) * scale
        y = (v[1] - low[1]) * scale
        z = (v[2] - (low[2] + high[2]) / 2) * scale
        return (x, y, z) if kind == 'arrow' else (z, y, -x)
    groups = [[], []]
    for mesh in doc['meshes']:
        for primitive in mesh['primitives']:
            if primitive.get('mode', 4) != 4: raise ValueError('Expected triangle geometry')
            positions = [transform(v) for v in read(primitive['attributes']['POSITION'])]
            indices = [v[0] for v in read(primitive['indices'])] if 'indices' in primitive else list(range(len(positions)))
            for i in range(0, len(indices), 3):
                triangle = [positions[j] for j in indices[i:i + 3]]
                a, b, c = triangle
                u, v = [b[j] - a[j] for j in range(3)], [c[j] - a[j] for j in range(3)]
                normal = [u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0]]
                norm = math.sqrt(sum(n*n for n in normal))
                if norm < 1e-10: continue
                normal = [n / norm for n in normal]
                material = (0 if abs(normal[1]) > .8 else 1) if kind == 'arrow' else min(primitive.get('material', 0), 1)
                groups[material].extend((point, normal) for point in triangle)
    output = bytearray()
    views, accessors, primitives = [], [], []
    def accessor(values):
        start = len(output)
        flat = [component for row in values for component in row]
        output.extend(struct.pack('<' + 'f'*len(flat), *flat))
        views.append({'buffer': 0, 'byteOffset': start, 'byteLength': len(output)-start, 'target': 34962})
        accessors.append({'bufferView': len(views)-1, 'componentType': 5126, 'count': len(values), 'type': 'VEC3', 'min': [min(v[i] for v in values) for i in range(3)], 'max': [max(v[i] for v in values) for i in range(3)]})
        return len(accessors)-1
    for index, group in enumerate(groups):
        if not group: continue
        positions = accessor([p for p, _ in group])
        normals = accessor([n for _, n in group])
        primitives.append({'attributes': {'POSITION': positions, 'NORMAL': normals}, 'material': index, 'mode': 4})
    result = {
        'asset': {'version': '2.0', 'generator': 'NavAR prepare_ar_models.py', 'extras': {'sourceFile': source.name, 'creator': author, 'units': 'meters', 'forward': '-Z'}},
        'scene': 0, 'scenes': [{'nodes': [0]}], 'nodes': [{'mesh': 0}],
        'meshes': [{'name': kind, 'primitives': primitives}],
        'materials': [{'name': name, 'pbrMetallicRoughness': {'baseColorFactor': color, 'metallicFactor': 0, 'roughnessFactor': .7}, 'doubleSided': True} for name, color in [('MSU Maroon', MAROON), ('MSU Gold', GOLD)]],
        'buffers': [{'byteLength': len(output), 'uri': 'data:application/octet-stream;base64,' + base64.b64encode(output).decode()}],
        'bufferViews': views, 'accessors': accessors,
    }
    target.write_text(json.dumps(result, separators=(',', ':')), encoding='utf-8')
    print(f'{target.name}: {sum(len(g) for g in groups)//3} triangles')

if __name__ == '__main__':
    folder = Path(__file__).resolve().parents[1] / 'assets/models'
    folder.mkdir(exist_ok=True)
    convert(Path(sys.argv[1]), folder/'arrow_3d.gltf', 'arrow', 'rishabh mishra')
    convert(Path(sys.argv[2]), folder/'location_pin_3d.gltf', 'pin', 'Chris Ross')
