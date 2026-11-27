import heapq
from fastapi import HTTPException
from .models import WalkwayNode, WalkwayEdge
from .spatial import compute_haversine

class CampusGraph:
    def __init__(self, db):
        self.nodes = {n.id: n for n in db.query(WalkwayNode).all()}
        self.adjacency = {n: [] for n in self.nodes}
        for edge in db.query(WalkwayEdge).all():
            if edge.source_id in self.nodes and edge.target_id in self.nodes:
                if edge.distance_meters < 0:
                    raise HTTPException(503, 'Invalid walkway edge distance.')
                self.adjacency[edge.source_id].append((edge.target_id, edge.distance_meters))
                self.adjacency[edge.target_id].append((edge.source_id, edge.distance_meters))

    def get_nearest_node(self, lat, lng):
        if not self.nodes:
            raise HTTPException(503, 'Campus walkway graph is empty.')
        return min(self.nodes, key=lambda key: compute_haversine(lat, lng, self.nodes[key].latitude, self.nodes[key].longitude))

    def shortest_path(self, start, target):
        if start not in self.nodes or target not in self.nodes:
            raise HTTPException(404, 'Node not found in campus graph.')
        queue = [(0.0, start, [start])]
        visited = set()
        while queue:
            distance, node, path = heapq.heappop(queue)
            if node in visited:
                continue
            if node == target:
                return path, round(distance, 2)
            visited.add(node)
            for neighbor, weight in self.adjacency[node]:
                if neighbor not in visited:
                    heapq.heappush(queue, (distance + weight, neighbor, path + [neighbor]))
        raise HTTPException(404, 'No walkable route found.')
