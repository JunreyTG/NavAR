# MSU-TCTO NavAR Backend Service

Geospatial FastAPI backend for Mindanao State University - Tawi-Tawi College of Technology and Oceanography (MSU-TCTO) wayfinding. It serves 11 campus ground-truth POIs, optional zone/category/search filters, and Haversine distance plus compass bearing when a user location is provided.

POI responses also include `description`, `image_url`, `image_caption`, and
`image_source` for the photo gallery. These fields are accepted by admin POI
create/update endpoints. Startup adds missing columns to the existing SQLite
table without replacing records, and fills missing seeded gallery metadata.
Bundled image paths resolve in the Flutter app; HTTPS URLs are also supported.

## Project Structure

```
msu_tcto_navar_backend/
├── main.py             # FastAPI application and lifespan
├── app/                # Configuration, ORM, schemas, spatial helpers, graph, seed, routers
├── requirements.txt    # Python dependencies
├── .env.example        # Template for local environment settings
├── Dockerfile          # Container image
├── run.sh              # Local virtualenv setup and start script
└── README.md
```

Copy `.env.example` to `.env` if you want to override the defaults below. The backend creates and seeds its local SQLite database on startup.

| Variable      | Default                              | Purpose                          |
| ------------- | ------------------------------------ | -------------------------------- |
| `APP_NAME`    | `MSU-TCTO NavAR Backend API`         | FastAPI title                    |
| `ENV`         | `development`                        | Runtime environment label        |
| `HOST`        | `0.0.0.0`                            | Bind address                     |
| `PORT`        | `8000`                               | Bind port                        |
| `CORS_ORIGINS`| `*`                                  | Allowed CORS origins (comma list)|

## Endpoints

| Method | Path                   | Description |
| ------ | ---------------------- | ----------- |
| `GET`  | `/`                    | Health check with POI, walkway node, and edge counts |
| `GET`  | `/api/v1/pois`         | List POIs |
| `GET`  | `/api/v1/pois/{poi_id}`| Single POI (`404` if missing) |
| `GET`  | `/api/v1/zones`        | Zone names with POI counts |
| `GET`  | `/api/v1/route`        | GPS-to-POI route over persisted walkway edges |
| `GET`  | `/api/v1/path`         | Shortest walkway path between node IDs |

Routes return `turn_instructions` with cardinal directions. Walking time is
distance / 80 metres per minute. Startup seeds 11 walkway nodes and 12 edges
alongside the existing POIs. See [implementation notes](../IMPLEMENTATION_NOTES.md)
for graph geometry and map-source limitations.

`GET /api/v1/pois` query parameters:

- `zone` (optional) — case-insensitive substring match
- `category` (optional) — case-insensitive substring match
- `search` (optional) — matches `name`, `building`, or `floor`
- `user_lat` / `user_lng` (optional) — when both are set, each POI includes `distance_meters` and `bearing_degrees`

`GET /api/v1/pois/{poi_id}` also accepts optional `user_lat` and `user_lng`.

Interactive Swagger UI: [http://localhost:8000/docs](http://localhost:8000/docs)

## Native Run Script

Requires Python 3 and bash (`run.sh` creates `venv` if missing, installs dependencies, then starts the API).

```bash
chmod +x run.sh
./run.sh
```

On Windows PowerShell:

```powershell
python -m venv venv
.\venv\Scripts\python.exe -m pip install -r requirements.txt
.\venv\Scripts\python.exe main.py
```

The API listens on `http://0.0.0.0:8000`.

## Docker

```bash
docker build -t msu-navar-backend .
docker run -p 8000:8000 msu-navar-backend
```

Then open [http://localhost:8000/docs](http://localhost:8000/docs).
