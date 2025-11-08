# Event Space Backend

Requirements:
- Node.js 18+
- Optional: npm or yarn

Setup:
1. cd backend
2. copy .env.example to .env and set JWT_SECRET (optional). By default it uses sqlite db at ./db.sqlite
3. npm install
4. npm run seed   # creates DB and seeds admin and spaces
5. npm start      # starts server on PORT (default 4000)

API:
- POST /api/auth/register { name, email, password }
- POST /api/auth/login { email, password } -> returns { token }
- GET  /api/spaces
- GET  /api/spaces/:id
- POST /api/spaces (admin)
- POST /api/bookings { spaceId, startTime, endTime, purpose } (auth required)
- GET  /api/bookings (auth required)
- DELETE /api/bookings/:id (auth required; user or admin)

Notes:
- Uses Sequelize + SQLite for demo. To use Postgres, replace DATABASE_URL in .env with a postgres URL and install pg.
