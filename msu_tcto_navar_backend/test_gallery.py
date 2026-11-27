import unittest
from sqlalchemy import create_engine, text, inspect
from sqlalchemy.orm import Session
from app.catalog import migrate_gallery_columns, seed_gallery
from app.models import POI
from app.routers.pois import _to_poi_response

class GalleryTests(unittest.TestCase):
    def test_existing_database_is_migrated_without_replacing_records(self):
        engine = create_engine('sqlite://')
        with engine.begin() as c:
            c.execute(text('CREATE TABLE pois (id VARCHAR PRIMARY KEY, name VARCHAR, building VARCHAR, category VARCHAR, floor VARCHAR, zone VARCHAR, latitude FLOAT, longitude FLOAT)'))
            c.execute(text("INSERT INTO pois VALUES ('poi_01','My Registrar','Admin','Office','Ground','Main',5,119)"))
        migrate_gallery_columns(engine)
        migrate_gallery_columns(engine)
        self.assertIn('image_url', [c['name'] for c in inspect(engine).get_columns('pois')])
        with Session(engine) as db:
            seed_gallery(db, POI)
            db.commit()
            poi = db.get(POI, 'poi_01')
            self.assertEqual(poi.name, 'My Registrar')
            self.assertIn('Campus overview', poi.image_caption)
            self.assertTrue(_to_poi_response(poi).description)
            poi.description = 'Custom description'
            db.commit()
            seed_gallery(db, POI)
            db.commit()
            self.assertEqual(poi.description, 'Custom description')
        engine.dispose()

if __name__ == '__main__':
    unittest.main()
