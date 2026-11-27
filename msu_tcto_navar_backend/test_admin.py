from io import BytesIO
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from PIL import Image
from fastapi import FastAPI
from fastapi.testclient import TestClient
from app.routers import admin
import test_routing

class AdminTests(test_routing.RoutingTests):
    def setUp(self):
        super().setUp()
        self.client.app.include_router(admin.router)
        self.temp = TemporaryDirectory()
        self.uploads = patch.object(admin, 'UPLOAD_DIR', Path(self.temp.name))
        self.uploads.start()

    def tearDown(self):
        self.uploads.stop()
        self.temp.cleanup()
        super().tearDown()

    def test_buildings_includes_buildings_backed_by_office_records(self):
        from app.routers.pois import router
        self.client.app.include_router(router)
        response = self.client.get('/api/v1/pois', params={'category': 'Buildings'})
        self.assertEqual(response.status_code, 200)
        self.assertEqual([p['id'] for p in response.json()], ['dest'])
        self.assertEqual(response.json()[0]['building'], 'CBAM')

    def test_create_conflict_and_coordinate_validation(self):
        data = dict(id='new', name='Office', building='Main', category='Offices', floor='Ground', zone='Main', latitude=5, longitude=119)
        self.assertEqual(self.client.post('/api/v1/admin/pois', json=data).status_code, 201)
        self.assertEqual(self.client.post('/api/v1/admin/pois', json=data).status_code, 409)
        data.update(id='invalid', latitude=100)
        self.assertEqual(self.client.post('/api/v1/admin/pois', json=data).status_code, 422)

    def test_photo_validates_image_and_updates_record(self):
        image = BytesIO()
        Image.new('RGB', (4, 4)).save(image, format='JPEG')
        data = image.getvalue()
        response = self.client.post('/api/v1/admin/pois/dest/upload-photo', files={'file': ('photo.jpg', data, 'image/jpeg')})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()['image_url'], '/static/uploads/dest.jpg')
        self.assertEqual((Path(self.temp.name) / 'dest.jpg').read_bytes(), data)
        for filename, payload, code in [('fake.jpg', b'not an image', 415), ('photo.png', data, 415), ('large.jpg', b'x' * (5 * 1024 * 1024 + 1), 413)]:
            self.assertEqual(self.client.post('/api/v1/admin/pois/dest/upload-photo', files={'file': (filename, payload)}).status_code, code)
        self.assertEqual(self.client.post('/api/v1/admin/pois/missing/upload-photo', files={'file': ('photo.jpg', data)}).status_code, 404)
