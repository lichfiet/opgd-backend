import logging

from fastapi import FastAPI, Response
from fastapi.middleware.cors import CORSMiddleware
from mangum import Mangum
import uvicorn

import routes 

#
# Configure logging
# 
logger = logging.getLogger(__name__)
logging.basicConfig(level=logging.INFO)


#
# FastAPI App
#
server = FastAPI(
    title="OPGD Mail and Manifest API",
    access_log=True
    )

server.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://onpointgaragedoors.com",
        "https://www.onpointgaragedoors.com",
        "https://opgd.trevorlichfield.com",  # interim domain until onpointgaragedoors.com moves over
        "https://main.d2zc31p60frx1d.amplifyapp.com",
        "http://localhost:5173",
        "http://localhost:4173",  # vite preview
    ],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allow_headers=["Content-Type", "Authorization", "X-API-KEY"],
    expose_headers=["*"],
    max_age=3600,
)

#
# Create Mangum app wrapper (for lambda)
#
handler = Mangum(
    app=server,
    api_gateway_base_path='/prod',
    lifespan="off"
    )

#
# Register Routes
#
logger.info('Registering routes...')
server.include_router(routes.router)

logger.info(server.routes)

@server.get("/health")
def health() -> dict:
    """
    Health check endpoint.

    Returns:
        dict: Simple message confirming API is operational
    """
    return {"status": "OK"}

#
# Test Server Starting
#
if __name__ == "__main__":
    logger.info('Starting uvicorn server on http://0.0.0.0:8000')
    uvicorn.run(
        server,
        host="0.0.0.0",
        port=8000,
        log_level="debug",
        access_log=False,
        log_config=None  # Use our custom logging configuration instead of yaml file
    )
