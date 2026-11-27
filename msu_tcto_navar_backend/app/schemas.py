from typing import List, Optional
from pydantic import BaseModel, Field

class Coordinate(BaseModel):
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)


class POIBase(BaseModel):
    description: Optional[str] = None
    image_url: Optional[str] = None
    image_caption: Optional[str] = None
    image_source: Optional[str] = None
    name: str
    building: str
    category: str
    floor: str
    zone: str
    coordinates: Coordinate


class POIResponse(POIBase):
    id: str
    distance_meters: Optional[float] = None
    bearing_degrees: Optional[float] = None


class POICreate(BaseModel):
    description: Optional[str] = None
    image_url: Optional[str] = None
    image_caption: Optional[str] = None
    image_source: Optional[str] = None
    id: str
    name: str
    building: str
    category: str
    floor: str
    zone: str
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)


class POIUpdate(BaseModel):
    description: Optional[str] = None
    image_url: Optional[str] = None
    image_caption: Optional[str] = None
    image_source: Optional[str] = None
    name: Optional[str] = None
    building: Optional[str] = None
    category: Optional[str] = None
    floor: Optional[str] = None
    zone: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None


class ZoneSummary(BaseModel):
    zone: str
    poi_count: int


class RouteResponse(BaseModel):
    destination_id: str
    total_distance_meters: float
    estimated_walk_time_minutes: float
    waypoints: List[Coordinate]
    turn_instructions: List[str]


class PathResponse(BaseModel):
    start_node_id: str
    target_node_id: str
    path: List[str]
    total_distance_meters: float
    estimated_walk_time_minutes: float
