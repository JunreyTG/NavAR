from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from ..database import get_db
from ..graph import CampusGraph
from ..schemas import Coordinate, RouteResponse, PathResponse
from ..spatial import compute_haversine, compute_bearing, get_cardinal_direction
from .pois import _get_poi_or_404

router = APIRouter()

@router.get('/api/v1/route', response_model=RouteResponse, tags=['Navigation'])
def get_walkable_route(start_lat: float = Query(..., ge=-90, le=90), start_lng: float = Query(..., ge=-180, le=180), destination_id: str = Query(...), db: Session = Depends(get_db)):
    destination = _get_poi_or_404(db, destination_id)
    graph = CampusGraph(db)
    start = graph.get_nearest_node(start_lat, start_lng)
    target = graph.get_nearest_node(destination.latitude, destination.longitude)
    path, graph_distance = graph.shortest_path(start, target)
    first, last = graph.nodes[start], graph.nodes[target]
    total = graph_distance + compute_haversine(start_lat, start_lng, first.latitude, first.longitude) + compute_haversine(last.latitude, last.longitude, destination.latitude, destination.longitude)
    points = [(Coordinate(lat=start_lat, lng=start_lng), 'the campus walkway')]
    points.extend((Coordinate(lat=graph.nodes[n].latitude, lng=graph.nodes[n].longitude), graph.nodes[n].name) for n in path)
    points.append((Coordinate(lat=destination.latitude, lng=destination.longitude), destination.name))
    waypoints, instructions = [points[0][0]], []
    for point, name in points[1:]:
        previous = waypoints[-1]
        distance = compute_haversine(previous.lat, previous.lng, point.lat, point.lng)
        if distance == 0:
            continue
        direction = get_cardinal_direction(compute_bearing(previous.lat, previous.lng, point.lat, point.lng))
        if distance >= 1:
            instructions.append(f'Head {direction} toward {name} for {round(distance)} m.')
        waypoints.append(point)
    instructions.append(f'Arrive at {destination.name}.')
    return RouteResponse(destination_id=destination_id, total_distance_meters=round(total, 2), estimated_walk_time_minutes=round(total / 80.0, 2), waypoints=waypoints, turn_instructions=instructions)

@router.get('/api/v1/path', response_model=PathResponse, tags=['Navigation'])
def get_shortest_path(start_node_id: str, target_node_id: str, db: Session = Depends(get_db)):
    path, distance = CampusGraph(db).shortest_path(start_node_id, target_node_id)
    return PathResponse(start_node_id=start_node_id, target_node_id=target_node_id, path=path, total_distance_meters=distance, estimated_walk_time_minutes=round(distance / 80.0, 2))


@router.get('/api/v1/reroute', response_model=RouteResponse, tags=['Navigation'])
def reroute(current_lat: float = Query(..., ge=-90, le=90), current_lng: float = Query(..., ge=-180, le=180), destination_id: str = Query(...), db: Session = Depends(get_db)):
    return get_walkable_route(current_lat, current_lng, destination_id, db)
