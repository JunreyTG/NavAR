"""Normalize the user-supplied Arrow by apelab (+X forward, XY face) for camera guidance."""
import base64
import json
from pathlib import Path
import shutil
import struct
import sys

def convert(source, folder):
    raw = source.read_bytes()
    if struct.unpack_from('<II', raw) != (0x46546C67, 2): raise ValueError('Expected GLB 2.0')
    length = struct.unpack_from('<I', raw, 12)[0]
    doc = json.loads(raw[20:20+length])
    binary = raw[28+length:]
    if doc.get('extensionsRequired') or any(set(n) & {'matrix','translation','rotation','scale'} for n in doc['nodes']):
        raise ValueError('Bake transforms/extensions before conversion')
    def read(index):
        a=doc['accessors'][index];v=doc['bufferViews'][a['bufferView']]
        component,size={5126:('f',4),5123:('H',2),5125:('I',4),5121:('B',1)}[a['componentType']]
        width={'SCALAR':1,'VEC3':3}[a['type']]
        start=v.get('byteOffset',0)+a.get('byteOffset',0);stride=v.get('byteStride',width*size)
        return [struct.unpack_from('<'+component*width,binary,start+i*stride) for i in range(a['count'])]
    vertices=[v for mesh in doc['meshes'] for p in mesh['primitives'] for v in read(p['attributes']['POSITION'])]
    low=[min(v[i] for v in vertices) for i in range(3)];high=[max(v[i] for v in vertices) for i in range(3)]
    center=[(a+b)/2 for a,b in zip(low,high)];scale=1.6/(high[0]-low[0])
    data=bytearray();views=[];accessors=[];primitives=[]
    def accessor(values):
        start=len(data);flat=[v for point in values for v in point];data.extend(struct.pack('<'+'f'*len(flat),*flat))
        views.append({'buffer':0,'byteOffset':start,'byteLength':len(data)-start})
        accessors.append({'bufferView':len(views)-1,'componentType':5126,'type':'VEC3','count':len(values),'min':[min(p[i] for p in values) for i in range(3)],'max':[max(p[i] for p in values) for i in range(3)]})
        return len(accessors)-1
    for mesh in doc['meshes']:
        for p in mesh['primitives']:
            if p.get('mode',4)!=4:raise ValueError('Expected triangle mesh')
            positions=read(p['attributes']['POSITION']);normals=read(p['attributes']['NORMAL'])
            indices=[i[0] for i in read(p['indices'])] if 'indices' in p else list(range(len(positions)))
            points=[((positions[i][1]-center[1])*scale,(positions[i][2]-center[2])*scale,-(positions[i][0]-center[0])*scale) for i in indices]
            normals=[(normals[i][1],normals[i][2],-normals[i][0]) for i in indices]
            primitives.append({'attributes':{'POSITION':accessor(points),'NORMAL':accessor(normals)},'material':p.get('material',0),'mode':4})
    output={'asset':{'version':'2.0','extras':{'creator':'apelab','sourceFile':source.name,'forward':'-Z','length':1.6}},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0}],'meshes':[{'primitives':primitives}],'materials':doc['materials'],'buffers':[{'byteLength':len(data),'uri':'data:application/octet-stream;base64,'+base64.b64encode(data).decode()}],'bufferViews':views,'accessors':accessors}
    folder.mkdir(parents=True,exist_ok=True)
    (folder/'camera_arrow_3d.gltf').write_text(json.dumps(output,separators=(',',':')),encoding='utf-8')
    shutil.copyfile(source,folder/'camera_arrow_source.glb')
    print('Converted supplied apelab arrow:',sum(accessors[p['attributes']['POSITION']]['count'] for p in primitives)//3,'triangles; original materials preserved.')
if __name__=='__main__':convert(Path(sys.argv[1]),Path(__file__).resolve().parents[1]/'assets/models')
