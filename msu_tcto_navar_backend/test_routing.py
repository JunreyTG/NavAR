import unittest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from app.database import Base, get_db
from app.models import POI, WalkwayNode, WalkwayEdge
from app.routers.routing import router
from app.spatial import get_cardinal_direction


class RoutingTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine('sqlite://', connect_args={'check_same_thread': False}, poolclass=StaticPool)
        Base.metadata.create_all(self.engine)
        self.sessions = sessionmaker(bind=self.engine)
        with self.sessions() as db:
            db.add_all([
                WalkwayNode(id='a', name='Start', latitude=5, longitude=119),
                WalkwayNode(id='b', name='Corner', latitude=5.001, longitude=119),
                WalkwayNode(id='c', name='CBAM', latitude=5.001, longitude=119.001),
                WalkwayEdge(source_id='a', target_id='b', distance_meters=120),
                WalkwayEdge(source_id='b', target_id='c', distance_meters=130),
                POI(id='dest', name='CBAM', building='CBAM', category='Academic', floor='Ground', zone='Main', latitude=5.001, longitude=119.001),
            ])
            db.commit()
        app = FastAPI()
        app.include_router(router)
        def database():
            with self.sessions() as db:
                yield db
        app.dependency_overrides[get_db] = database
        self.client = TestClient(app)

    def tearDown(self):
        self.client.close()
        self.engine.dispose()

    def test_route_follows_walkways_and_contract(self):
        response = self.client.get('/api/v1/route', params=dict(start_lat=5, start_lng=119, destination_id='dest'))
        self.assertEqual(response.status_code, 200)
        route = response.json()
        self.assertEqual(len(route['waypoints']), 3)
        self.assertEqual(route['total_distance_meters'], 250)
        self.assertEqual(route['estimated_walk_time_minutes'], 3.12)
        self.assertIn('North', route['turn_instructions'][0])
        self.assertIn('CBAM', route['turn_instructions'][1])
        self.assertNotIn('turn_by_turn_instructions', route)

    def test_reroute_uses_current_nearest_node(self):
        response = self.client.get('/api/v1/reroute', params=dict(current_lat=5.001, current_lng=119, destination_id='dest'))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()['total_distance_meters'], 130)
        self.assertEqual(len(response.json()['waypoints']), 2)
        self.assertEqual(self.client.get('/api/v1/reroute', params=dict(current_lat=91, current_lng=119, destination_id='dest')).status_code, 422)
        self.assertEqual(self.client.get('/api/v1/reroute', params=dict(current_lat=5, current_lng=119, destination_id='missing')).status_code, 404)

    def test_disconnected_graph_has_no_direct_fallback(self):
        with self.sessions() as db:
            db.query(WalkwayEdge).delete()
            db.commit()
        response = self.client.get('/api/v1/route', params=dict(start_lat=5, start_lng=119, destination_id='dest'))
        self.assertEqual(response.status_code, 404)

    def test_reverse_path_and_validation(self):
        response = self.client.get('/api/v1/path', params=dict(start_node_id='c', target_node_id='a'))
        self.assertEqual(response.json()['path'], ['c', 'b', 'a'])
        self.assertEqual(self.client.get('/api/v1/route', params=dict(start_lat=100, start_lng=119, destination_id='dest')).status_code, 422)
        self.assertEqual(get_cardinal_direction(359), 'North')

if __name__ == '__main__':
    unittest.main()
