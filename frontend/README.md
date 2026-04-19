# Farmer–Buyer Marketplace Platform

## Setup Instructions

### Backend
1. `cd backend`
2. `npm install`
3. Create `.env` file (see above)
4. Start MongoDB
5. `npm run dev`

### Frontend
1. `cd frontend`
2. `flutter pub get`
3. Run emulator or device
4. `flutter run`

## Features
- Role-based auth (farmer/buyer)
- Product listing with location & image
- Order placement & real-time status update
- Cart management
- Push notifications (setup FCM)
- Map integration (Google Maps)

## API Endpoints
- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/products`
- `POST /api/products` (farmer)
- `GET /api/orders`
- `POST /api/orders`
- `PUT /api/orders/:id/status`

## Tech Stack
- Flutter (Dart)
- Node.js + Express
- MongoDB
- Socket.io