#!/usr/bin/env python3
"""
ExploreDAO iOS App Backend
A FastAPI-based backend service for the ExploreDAO iOS application.

This backend handles:
- Location discovery and management
- NFT generation and minting
- Bluetooth device communication
- User profile management
- Blockchain integration

Founded January 8th, 2022
"""

import asyncio
import json
import logging
import os
import uuid
from datetime import datetime, timedelta
from typing import List, Optional, Dict, Any
from pathlib import Path

import uvicorn
from fastapi import FastAPI, HTTPException, Depends, BackgroundTasks
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from pydantic.json import pydantic_encoder

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="ExploreDAO iOS Backend",
    description="Backend service for the ExploreDAO iOS application",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, restrict to specific origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Data models
class Location(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    name: str
    description: str
    latitude: float
    longitude: float
    address: str
    category: str
    rarity: str
    discovered_at: datetime = Field(default_factory=datetime.utcnow)
    image_url: Optional[str] = None

class NFT(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    token_id: str
    name: str
    description: str
    image_url: str
    metadata_url: str
    location_id: str
    rarity: str
    minted_at: datetime = Field(default_factory=datetime.utcnow)
    blockchain: str = "Ethereum"
    contract_address: str
    owner: str
    attributes: List[Dict[str, str]] = []

class Device(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    name: str
    address: str
    type: str
    is_connected: bool = False
    last_seen: datetime = Field(default_factory=datetime.utcnow)
    signal_strength: int
    battery_level: Optional[int] = None

class User(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    wallet_address: str
    username: Optional[str] = None
    email: Optional[str] = None
    profile_image: Optional[str] = None
    join_date: datetime = Field(default_factory=datetime.utcnow)
    total_discoveries: int = 0
    total_nfts: int = 0
    level: int = 1
    experience: int = 0

class LocationDiscoveryRequest(BaseModel):
    latitude: float
    longitude: float
    radius: float = 1000.0

class NFTMintRequest(BaseModel):
    token_id: str
    name: str
    description: str
    location_id: str
    rarity: str

class DeviceConnectRequest(BaseModel):
    device_address: str

# Mock database (in production, use a real database)
locations_db: List[Location] = []
nfts_db: List[NFT] = []
devices_db: List[Device] = []
users_db: List[User] = []

# Initialize mock data
def initialize_mock_data():
    """Initialize the mock database with sample data"""
    global locations_db, nfts_db, devices_db, users_db
    
    # Sample locations
    sample_locations = [
        Location(
            name="Central Park Discovery",
            description="A beautiful urban park in the heart of New York City",
            latitude=40.7829,
            longitude=-73.9654,
            address="Central Park, New York, NY",
            category="Park",
            rarity="Rare",
            image_url="https://via.placeholder.com/400x400/45B7D1/FFFFFF?text=Central+Park"
        ),
        Location(
            name="Times Square Landmark",
            description="The iconic crossroads of the world",
            latitude=40.7580,
            longitude=-73.9855,
            address="Times Square, New York, NY",
            category="Landmark",
            rarity="Common",
            image_url="https://via.placeholder.com/400x400/FF6B6B/FFFFFF?text=Times+Square"
        ),
        Location(
            name="Hidden Museum",
            description="A secret museum tucked away in the city",
            latitude=40.7505,
            longitude=-73.9934,
            address="Hidden Museum, New York, NY",
            category="Museum",
            rarity="Epic",
            image_url="https://via.placeholder.com/400x400/96CEB4/FFFFFF?text=Hidden+Museum"
        ),
        Location(
            name="Mountain Trail",
            description="A scenic hiking trail with breathtaking views",
            latitude=40.7589,
            longitude=-73.9851,
            address="Mountain Trail, New York, NY",
            category="Nature",
            rarity="Legendary",
            image_url="https://via.placeholder.com/400x400/DDA0DD/FFFFFF?text=Mountain+Trail"
        )
    ]
    
    locations_db.extend(sample_locations)
    
    # Sample NFTs
    sample_nfts = [
        NFT(
            token_id="1",
            name="Central Park Discovery NFT",
            description="A unique NFT discovered at Central Park",
            image_url="https://via.placeholder.com/400x400/45B7D1/FFFFFF?text=Central+Park+NFT",
            metadata_url="https://api.exploredao.xyz/metadata/1",
            location_id=sample_locations[0].id,
            rarity="Rare",
            contract_address="0x1234567890123456789012345678901234567890",
            owner="0xYourWalletAddress",
            attributes=[
                {"trait_type": "Category", "value": "Park"},
                {"trait_type": "Rarity", "value": "Rare"},
                {"trait_type": "Discovery Date", "value": "2024-01-15"}
            ]
        )
    ]
    
    nfts_db.extend(sample_nfts)
    
    # Sample devices
    sample_devices = [
        Device(
            name="iPhone 15 Pro",
            address="00:11:22:33:44:55",
            type="Smartphone",
            signal_strength=-55,
            battery_level=85
        ),
        Device(
            name="Apple Watch",
            address="66:77:88:99:AA:BB",
            type="Wearable",
            signal_strength=-65,
            battery_level=60
        ),
        Device(
            name="Bluetooth Beacon",
            address="CC:DD:EE:FF:00:11",
            type="Beacon",
            signal_strength=-45,
            battery_level=None
        )
    ]
    
    devices_db.extend(sample_devices)
    
    # Sample users
    sample_users = [
        User(
            wallet_address="0xYourWalletAddress",
            username="Explorer",
            email="explorer@exploredao.xyz",
            total_discoveries=4,
            total_nfts=1,
            level=5,
            experience=1250
        )
    ]
    
    users_db.extend(sample_users)

# Initialize mock data on startup
@app.on_event("startup")
async def startup_event():
    """Initialize the application on startup"""
    initialize_mock_data()
    logger.info("ExploreDAO iOS Backend initialized with mock data")

# Health check endpoint
@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "timestamp": datetime.utcnow().isoformat()}

# Location endpoints
@app.post("/api/locations/discover", response_model=List[Location])
async def discover_locations(request: LocationDiscoveryRequest):
    """Discover locations within a specified radius"""
    try:
        # In a real app, this would query a database or external API
        # For now, return mock locations within the radius
        discovered_locations = []
        
        for location in locations_db:
            # Calculate distance (simplified)
            distance = ((location.latitude - request.latitude) ** 2 + 
                       (location.longitude - request.longitude) ** 2) ** 0.5
            
            if distance * 111000 <= request.radius:  # Convert to meters
                discovered_locations.append(location)
        
        # Add some random locations for variety
        if len(discovered_locations) < 3:
            # Generate additional mock locations
            for i in range(3 - len(discovered_locations)):
                new_location = Location(
                    name=f"Discovery {i+1}",
                    description=f"A fascinating location discovered during exploration",
                    latitude=request.latitude + (i * 0.001),
                    longitude=request.longitude + (i * 0.001),
                    address="Nearby Location",
                    category="Hidden",
                    rarity="Uncommon"
                )
                discovered_locations.append(new_location)
        
        logger.info(f"Discovered {len(discovered_locations)} locations")
        return discovered_locations
        
    except Exception as e:
        logger.error(f"Error discovering locations: {e}")
        raise HTTPException(status_code=500, detail="Failed to discover locations")

@app.get("/api/locations", response_model=List[Location])
async def get_locations(page: int = 1, limit: int = 20):
    """Get paginated list of locations"""
    try:
        start_index = (page - 1) * limit
        end_index = start_index + limit
        return locations_db[start_index:end_index]
    except Exception as e:
        logger.error(f"Error getting locations: {e}")
        raise HTTPException(status_code=500, detail="Failed to get locations")

# NFT endpoints
@app.post("/api/nfts/mint")
async def mint_nft(request: NFTMintRequest):
    """Mint a new NFT"""
    try:
        # Find the location
        location = next((loc for loc in locations_db if loc.id == request.location_id), None)
        if not location:
            raise HTTPException(status_code=404, detail="Location not found")
        
        # Create the NFT
        nft = NFT(
            token_id=request.token_id,
            name=request.name,
            description=request.description,
            image_url=f"https://via.placeholder.com/400x400/45B7D1/FFFFFF?text={request.name.replace(' ', '+')}",
            metadata_url=f"https://api.exploredao.xyz/metadata/{request.token_id}",
            location_id=request.location_id,
            rarity=request.rarity,
            contract_address="0x1234567890123456789012345678901234567890",
            owner="0xYourWalletAddress",
            attributes=[
                {"trait_type": "Category", "value": location.category},
                {"trait_type": "Rarity", "value": request.rarity},
                {"trait_type": "Discovery Date", "value": datetime.utcnow().strftime("%Y-%m-%d")},
                {"trait_type": "Coordinates", "value": f"{location.latitude}, {location.longitude}"},
                {"trait_type": "Address", "value": location.address}
            ]
        )
        
        nfts_db.append(nft)
        
        # Update user stats
        user = next((u for u in users_db if u.wallet_address == "0xYourWalletAddress"), None)
        if user:
            user.total_nfts += 1
            user.experience += 100
        
        logger.info(f"Successfully minted NFT: {nft.name}")
        return {"success": True, "nft_id": nft.id}
        
    except Exception as e:
        logger.error(f"Error minting NFT: {e}")
        raise HTTPException(status_code=500, detail="Failed to mint NFT")

@app.get("/api/nfts", response_model=List[NFT])
async def get_nfts(page: int = 1, limit: int = 20):
    """Get paginated list of NFTs"""
    try:
        start_index = (page - 1) * limit
        end_index = start_index + limit
        return nfts_db[start_index:end_index]
    except Exception as e:
        logger.error(f"Error getting NFTs: {e}")
        raise HTTPException(status_code=500, detail="Failed to get NFTs")

# Device endpoints
@app.post("/api/devices/scan")
async def scan_devices():
    """Scan for available Bluetooth devices"""
    try:
        # In a real app, this would scan for actual Bluetooth devices
        # For now, return mock devices
        available_devices = [device for device in devices_db if not device.is_connected]
        
        logger.info(f"Found {len(available_devices)} available devices")
        return {
            "devices": available_devices,
            "total": len(available_devices),
            "connected": len([d for d in devices_db if d.is_connected])
        }
        
    except Exception as e:
        logger.error(f"Error scanning devices: {e}")
        raise HTTPException(status_code=500, detail="Failed to scan devices")

@app.post("/api/devices/connect")
async def connect_device(request: DeviceConnectRequest):
    """Connect to a Bluetooth device"""
    try:
        device = next((d for d in devices_db if d.address == request.device_address), None)
        if not device:
            raise HTTPException(status_code=404, detail="Device not found")
        
        device.is_connected = True
        device.last_seen = datetime.utcnow()
        
        logger.info(f"Successfully connected to device: {device.name}")
        return {"success": True, "device_id": device.id}
        
    except Exception as e:
        logger.error(f"Error connecting device: {e}")
        raise HTTPException(status_code=500, detail="Failed to connect device")

@app.post("/api/devices/disconnect")
async def disconnect_device(request: DeviceConnectRequest):
    """Disconnect from a Bluetooth device"""
    try:
        device = next((d for d in devices_db if d.address == request.device_address), None)
        if not device:
            raise HTTPException(status_code=404, detail="Device not found")
        
        device.is_connected = False
        
        logger.info(f"Successfully disconnected from device: {device.name}")
        return {"success": True}
        
    except Exception as e:
        logger.error(f"Error disconnecting device: {e}")
        raise HTTPException(status_code=500, detail="Failed to disconnect device")

@app.get("/api/devices/connected")
async def get_connected_devices():
    """Get list of connected devices"""
    try:
        connected_devices = [device for device in devices_db if device.is_connected]
        return {
            "devices": connected_devices,
            "total": len(devices_db),
            "connected": len(connected_devices)
        }
    except Exception as e:
        logger.error(f"Error getting connected devices: {e}")
        raise HTTPException(status_code=500, detail="Failed to get connected devices")

# User endpoints
@app.get("/api/users/profile", response_model=User)
async def get_user_profile(wallet_address: str):
    """Get user profile by wallet address"""
    try:
        user = next((u for u in users_db if u.wallet_address == wallet_address), None)
        if not user:
            raise HTTPException(status_code=404, detail="User not found")
        
        return user
        
    except Exception as e:
        logger.error(f"Error getting user profile: {e}")
        raise HTTPException(status_code=500, detail="Failed to get user profile")

@app.put("/api/users/profile", response_model=User)
async def update_user_profile(wallet_address: str, username: str = "", email: str = ""):
    """Update user profile"""
    try:
        user = next((u for u in users_db if u.wallet_address == wallet_address), None)
        if not user:
            raise HTTPException(status_code=404, detail="User not found")
        
        if username:
            user.username = username
        if email:
            user.email = email
        
        logger.info(f"Successfully updated user profile: {wallet_address}")
        return user
        
    except Exception as e:
        logger.error(f"Error updating user profile: {e}")
        raise HTTPException(status_code=500, detail="Failed to update user profile")

# Statistics endpoints
@app.get("/api/stats/overview")
async def get_stats_overview():
    """Get overall statistics"""
    try:
        total_locations = len(locations_db)
        total_nfts = len(nfts_db)
        total_devices = len(devices_db)
        total_users = len(users_db)
        
        # Calculate rarity distribution
        rarity_counts = {}
        for location in locations_db:
            rarity_counts[location.rarity] = rarity_counts.get(location.rarity, 0) + 1
        
        return {
            "total_locations": total_locations,
            "total_nfts": total_nfts,
            "total_devices": total_devices,
            "total_users": total_users,
            "rarity_distribution": rarity_counts,
            "last_updated": datetime.utcnow().isoformat()
        }
        
    except Exception as e:
        logger.error(f"Error getting stats: {e}")
        raise HTTPException(status_code=500, detail="Failed to get statistics")

# Background tasks
async def update_device_status():
    """Background task to update device status"""
    while True:
        try:
            for device in devices_db:
                if device.is_connected:
                    # Simulate device updates
                    device.last_seen = datetime.utcnow()
                    if device.battery_level is not None:
                        device.battery_level = max(0, device.battery_level - 1)
            
            await asyncio.sleep(60)  # Update every minute
            
        except Exception as e:
            logger.error(f"Error updating device status: {e}")
            await asyncio.sleep(60)

# Start background tasks
@app.on_event("startup")
async def start_background_tasks():
    """Start background tasks"""
    asyncio.create_task(update_device_status())

# Error handlers
@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    """Global exception handler"""
    logger.error(f"Unhandled exception: {exc}")
    return JSONResponse(
        status_code=500,
        content={"detail": "Internal server error"}
    )

if __name__ == "__main__":
    """Run the FastAPI application"""
    uvicorn.run(
        "ios_app_backend:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )
