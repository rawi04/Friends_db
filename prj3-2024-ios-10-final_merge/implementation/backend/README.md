# Friends App - Backend

## Table of Contents
- [Description](#description)
- [Installation](#installation)
- [Usage](#usage)
- [API Documentation](#api-documentation)
- [Configuration](#configuration)
- [Tech Stack](#tech-stack)

## Description
_..._

## Installation

### Prerequisites
- Docker
- Node.js

### Steps
1. Clone the repository:
   ```bash
   git clone <https://github.com/FontysVenlo/prj3-2024-ios-10.git>
   ```
2. Navigate to the backend directory:
   ```bash
   cd prj3-2024-ios-10/implementation/backend
   ```
3. Install dependencies:
   ```bash
   npm install
   ```
4. Set up environment variables. Create a `.env` file in the root directory (friends_server) and add the following:
   ```plaintext
   POSTGRES_USER=admin
   POSTGRES_PASSWORD=admin
   ```

5. Start the server:
   ```bash
   npm run dev
   ```

## Usage
To run the backend server locally:
```bash
npm start
```

## API Documentation

### Authentication
- **POST** `/auth/login` - Log in a user.
  - **Request Body**: 
    ```json
    {
      "username": "your_username",
      "password": "your_password"
    }
    ```
  - **Response**:
    ```json
    {
      "token": "your_jwt_token"
    }
    ```

### Users
- **GET** `/api/users` - Fetches all users.
- **GET** `/api/users/:id` - Fetches a specific user by ID.

_Add more endpoints as needed, with details about request/response._

## Configuration
- **Environment Variables**: List any important environment variables needed in `.env`.
  - `PORT`: The port the server will run on.
  - `DATABASE_URL`: Database connection URL.
  - `JWT_SECRET`: Secret for JWT signing.

## Tech Stack
- **Node.js**
- **TypeScript**
- **LoopBack 4**
