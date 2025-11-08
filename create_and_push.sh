#!/usr/bin/env bash
set -euo pipefail

# create_and_push.sh
# Usage:
# 1) git clone https://github.com/Abishek-nan/EventSpaceBookingSystem.git
# 2) cd EventSpaceBookingSystem
# 3) Save this file as create_and_push.sh (paste into nano, save)
# 4) chmod +x create_and_push.sh
# 5) ./create_and_push.sh
#
# This script creates the full project file tree (backend + frontend + top-level files),
# stages, commits, sets branch to main, and pushes to origin/main using your local git auth.

REPO_ROOT="$(pwd)"
echo "Running in: ${REPO_ROOT}"

# Safety check: ensure inside a git repo
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ERROR: This directory is not a git repository. Clone your repo first."
  echo "  git clone https://github.com/Abishek-nan/EventSpaceBookingSystem.git"
  echo "  cd EventSpaceBookingSystem"
  exit 1
fi

# Warn if repo already has commits
if git rev-parse --verify HEAD >/dev/null 2>&1; then
  echo "Warning: repository already has commits."
  echo "If you have important work, abort now with Ctrl-C."
  read -r -p "Press Enter to continue and add the project files, or Ctrl-C to abort..."
fi

ROOT_DIR="${REPO_ROOT}"

echo "Creating project files under ${ROOT_DIR} ..."

# Top-level files
cat > "${ROOT_DIR}/README.md" <<'EOF'
# Event Space Booking System

This repository contains a minimal, functional full-stack Event Space Booking system.

Structure
- backend/ — Node.js + Express + Sequelize (SQLite) API
- frontend/ — React frontend (Create React App style)

Quick start (local)
1. Backend
   - cd backend
   - cp .env.example .env
   - npm install
   - npm run seed
   - npm start
   - Server runs on: http://localhost:4000

2. Frontend
   - cd frontend
   - npm install
   - npm start
   - Frontend runs on: http://localhost:3000

Seeded admin (from seed script)
- email: admin@example.com
- password: adminpass

Notes
- Do NOT commit real secrets (.env with secrets) to a public repository.
- If you prefer Postgres, set DATABASE_URL in .env and install pg.
- This is a demo: consider adding validation, tests, and production-grade security for real deployments.
EOF

cat > "${ROOT_DIR}/.gitignore" <<'EOF'
node_modules/
.env
db.sqlite
.DS_Store
frontend/node_modules/
backend/node_modules/
EOF

cat > "${ROOT_DIR}/LICENSE" <<'EOF'
MIT License

Copyright (c) 2025 Abishek-nan

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF

# Backend directories
mkdir -p "${ROOT_DIR}/backend"
mkdir -p "${ROOT_DIR}/backend/models"
mkdir -p "${ROOT_DIR}/backend/controllers"
mkdir -p "${ROOT_DIR}/backend/routes"
mkdir -p "${ROOT_DIR}/backend/middleware"
mkdir -p "${ROOT_DIR}/backend/seeders"

cat > "${ROOT_DIR}/backend/package.json" <<'EOF'
{
  "name": "event-space-backend",
  "version": "1.0.0",
  "description": "Backend for Event Space Booking System",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js",
    "seed": "node seeders/seed.js"
  },
  "dependencies": {
    "bcrypt": "^5.1.0",
    "cors": "^2.8.5",
    "dotenv": "^16.0.3",
    "express": "^4.18.2",
    "jsonwebtoken": "^9.0.0",
    "sequelize": "^6.32.1",
    "sqlite3": "^5.1.6"
  },
  "devDependencies": {
    "nodemon": "^2.0.22"
  }
}
EOF

cat > "${ROOT_DIR}/backend/.env.example" <<'EOF'
# Copy to .env and fill values
JWT_SECRET=your_jwt_secret_here
PORT=4000
DATABASE_URL=sqlite:./db.sqlite
EOF

cat > "${ROOT_DIR}/backend/server.js" <<'EOF'
const app = require('./app');
const { sequelize } = require('./models');

const PORT = process.env.PORT || 4000;

(async () => {
  try {
    await sequelize.sync(); // In production, use migrations
    console.log('Database synced');
    app.listen(PORT, () => console.log(`Server listening on port ${PORT}`));
  } catch (err) {
    console.error('Failed to start server:', err);
  }
})();
EOF

cat > "${ROOT_DIR}/backend/app.js" <<'EOF'
require('dotenv').config();
const express = require('express');
const cors = require('cors');

const authRoutes = require('./routes/auth');
const spacesRoutes = require('./routes/spaces');
const bookingsRoutes = require('./routes/bookings');

const app = express();
app.use(cors());
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/spaces', spacesRoutes);
app.use('/api/bookings', bookingsRoutes);

app.get('/', (req, res) => res.json({ message: 'Event Space Booking API' }));

module.exports = app;
EOF

cat > "${ROOT_DIR}/backend/models/index.js" <<'EOF'
const { Sequelize } = require('sequelize');
const path = require('path');

const dbUrl = process.env.DATABASE_URL || `sqlite:${path.join(__dirname, '..', 'db.sqlite')}`;

const sequelize = new Sequelize(dbUrl, {
  logging: false
});

const User = require('./user')(sequelize);
const Space = require('./space')(sequelize);
const Booking = require('./booking')(sequelize);

// Associations
User.hasMany(Booking, { foreignKey: 'userId' });
Booking.belongsTo(User, { foreignKey: 'userId' });

Space.hasMany(Booking, { foreignKey: 'spaceId' });
Booking.belongsTo(Space, { foreignKey: 'spaceId' });

module.exports = {
  sequelize,
  Sequelize,
  User,
  Space,
  Booking
};
EOF

cat > "${ROOT_DIR}/backend/models/user.js" <<'EOF'
const { DataTypes } = require('sequelize');
const bcrypt = require('bcrypt');

module.exports = (sequelize) => {
  const User = sequelize.define('User', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    email: { type: DataTypes.STRING, unique: true, allowNull: false },
    name: { type: DataTypes.STRING, allowNull: false },
    passwordHash: { type: DataTypes.STRING, allowNull: false },
    isAdmin: { type: DataTypes.BOOLEAN, defaultValue: false }
  }, {
    tableName: 'users',
    timestamps: true
  });

  User.prototype.validPassword = async function(password) {
    return bcrypt.compare(password, this.passwordHash);
  };

  return User;
};
EOF

cat > "${ROOT_DIR}/backend/models/space.js" <<'EOF'
const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  const Space = sequelize.define('Space', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    name: { type: DataTypes.STRING, allowNull: false },
    location: { type: DataTypes.STRING },
    capacity: { type: DataTypes.INTEGER },
    description: { type: DataTypes.TEXT }
  }, {
    tableName: 'spaces',
    timestamps: true
  });

  return Space;
};
EOF

cat > "${ROOT_DIR}/backend/models/booking.js" <<'EOF'
const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  const Booking = sequelize.define('Booking', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    startTime: { type: DataTypes.DATE, allowNull: false },
    endTime: { type: DataTypes.DATE, allowNull: false },
    purpose: { type: DataTypes.STRING },
    status: { type: DataTypes.ENUM('confirmed', 'cancelled', 'pending'), defaultValue: 'confirmed' }
  }, {
    tableName: 'bookings',
    timestamps: true
  });

  return Booking;
};
EOF

cat > "${ROOT_DIR}/backend/middleware/auth.js" <<'EOF'
const jwt = require('jsonwebtoken');
const { User } = require('../models');

const JWT_SECRET = process.env.JWT_SECRET || 'fallback_secret';

async function authMiddleware(req, res, next) {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Bearer ')) return res.status(401).json({ error: 'Missing token' });
  const token = auth.slice(7);
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    const user = await User.findByPk(payload.id);
    if (!user) return res.status(401).json({ error: 'User not found' });
    req.user = user;
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid token', details: err.message });
  }
}

function adminOnly(req, res, next) {
  if (!req.user || !req.user.isAdmin) return res.status(403).json({ error: 'Admin only' });
  next();
}

module.exports = { authMiddleware, adminOnly };
EOF

cat > "${ROOT_DIR}/backend/controllers/authController.js" <<'EOF'
const { User } = require('../models');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'fallback_secret';

async function register(req, res) {
  const { name, email, password } = req.body;
  if (!email || !password || !name) return res.status(400).json({ error: 'name,email,password required' });
  try {
    const existing = await User.findOne({ where: { email } });
    if (existing) return res.status(400).json({ error: 'Email already registered' });
    const passwordHash = await bcrypt.hash(password, 10);
    const user = await User.create({ name, email, passwordHash });
    const token = jwt.sign({ id: user.id }, JWT_SECRET, { expiresIn: '7d' });
    res.json({ token, user: { id: user.id, name: user.name, email: user.email } });
  } catch (err) {
    res.status(500).json({ error: 'Registration failed', details: err.message });
  }
}

async function login(req, res) {
  const { email, password } = req.body;
  if (!email || !password) return res.status(400).json({ error: 'email,password required' });
  try {
    const user = await User.findOne({ where: { email } });
    if (!user) return res.status(400).json({ error: 'Invalid credentials' });
    const ok = await user.validPassword(password);
    if (!ok) return res.status(400).json({ error: 'Invalid credentials' });
    const token = jwt.sign({ id: user.id }, JWT_SECRET, { expiresIn: '7d' });
    res.json({ token, user: { id: user.id, name: user.name, email: user.email } });
  } catch (err) {
    res.status(500).json({ error: 'Login failed', details: err.message });
  }
}

module.exports = { register, login };
EOF

cat > "${ROOT_DIR}/backend/controllers/spaceController.js" <<'EOF'
const { Space } = require('../models');

async function listSpaces(req, res) {
  const spaces = await Space.findAll();
  res.json(spaces);
}

async function createSpace(req, res) {
  const { name, location, capacity, description } = req.body;
  if (!name) return res.status(400).json({ error: 'name required' });
  const space = await Space.create({ name, location, capacity, description });
  res.status(201).json(space);
}

async function getSpace(req, res) {
  const space = await Space.findByPk(req.params.id);
  if (!space) return res.status(404).json({ error: 'Not found' });
  res.json(space);
}

async function updateSpace(req, res) {
  const space = await Space.findByPk(req.params.id);
  if (!space) return res.status(404).json({ error: 'Not found' });
  await space.update(req.body);
  res.json(space);
}

async function deleteSpace(req, res) {
  const space = await Space.findByPk(req.params.id);
  if (!space) return res.status(404).json({ error: 'Not found' });
  await space.destroy();
  res.json({ success: true });
}

module.exports = { listSpaces, createSpace, getSpace, updateSpace, deleteSpace };
EOF

cat > "${ROOT_DIR}/backend/controllers/bookingController.js" <<'EOF'
const { Booking, Space } = require('../models');
const { Op } = require('sequelize');

function overlaps(startA, endA, startB, endB) {
  return (startA < endB) && (startB < endA);
}

async function createBooking(req, res) {
  const user = req.user;
  const { spaceId, startTime, endTime, purpose } = req.body;
  if (!spaceId || !startTime || !endTime) return res.status(400).json({ error: 'spaceId,startTime,endTime required' });

  const start = new Date(startTime), end = new Date(endTime);
  if (isNaN(start.getTime()) || isNaN(end.getTime()) || start >= end) return res.status(400).json({ error: 'Invalid start/end' });

  const space = await Space.findByPk(spaceId);
  if (!space) return res.status(404).json({ error: 'Space not found' });

  // Check for overlapping bookings
  const conflict = await Booking.findOne({
    where: {
      spaceId,
      status: 'confirmed',
      [Op.and]: [
        { startTime: { [Op.lt]: end } },
        { endTime: { [Op.gt]: start } }
      ]
    }
  });
  if (conflict) return res.status(409).json({ error: 'Space already booked for that time' });

  const booking = await Booking.create({
    userId: user.id,
    spaceId,
    startTime: start,
    endTime: end,
    purpose,
    status: 'confirmed'
  });
  res.status(201).json(booking);
}

async function listBookings(req, res) {
  const user = req.user;
  // Admin can view all
  const where = req.user.isAdmin ? {} : { userId: user.id };
  const bookings = await Booking.findAll({
    where,
    include: [{ model: Space, attributes: ['id', 'name', 'location'] }]
  });
  res.json(bookings);
}

async function cancelBooking(req, res) {
  const booking = await Booking.findByPk(req.params.id);
  if (!booking) return res.status(404).json({ error: 'Booking not found' });
  if (!req.user.isAdmin && booking.userId !== req.user.id) return res.status(403).json({ error: 'Not allowed' });
  booking.status = 'cancelled';
  await booking.save();
  res.json({ success: true });
}

module.exports = { createBooking, listBookings, cancelBooking };
EOF

cat > "${ROOT_DIR}/backend/routes/auth.js" <<'EOF'
const express = require('express');
const router = express.Router();
const { register, login } = require('../controllers/authController');

router.post('/register', register);
router.post('/login', login);

module.exports = router;
EOF

cat > "${ROOT_DIR}/backend/routes/spaces.js" <<'EOF'
const express = require('express');
const router = express.Router();
const { listSpaces, createSpace, getSpace, updateSpace, deleteSpace } = require('../controllers/spaceController');
const { authMiddleware, adminOnly } = require('../middleware/auth');

router.get('/', listSpaces);
router.get('/:id', getSpace);

// Admin routes
router.post('/', authMiddleware, adminOnly, createSpace);
router.put('/:id', authMiddleware, adminOnly, updateSpace);
router.delete('/:id', authMiddleware, adminOnly, deleteSpace);

module.exports = router;
EOF

cat > "${ROOT_DIR}/backend/routes/bookings.js" <<'EOF'
const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/auth');
const { createBooking, listBookings, cancelBooking } = require('../controllers/bookingController');

router.use(authMiddleware);

router.post('/', createBooking);
router.get('/', listBookings);
router.delete('/:id', cancelBooking);

module.exports = router;
EOF

cat > "${ROOT_DIR}/backend/seeders/seed.js" <<'EOF'
// Run with: npm run seed
require('dotenv').config();
const { sequelize, Space, User } = require('../models');
const bcrypt = require('bcrypt');

(async () => {
  try {
    await sequelize.sync({ force: true });
    console.log('DB synced (force)');

    // Create an admin user
    const passwordHash = await bcrypt.hash('adminpass', 10);
    await User.create({ name: 'Admin', email: 'admin@example.com', passwordHash, isAdmin: true });

    const spaces = [
      { name: 'Grand Ballroom', location: '1st Floor', capacity: 300, description: 'Large ballroom for conferences and weddings.' },
      { name: 'Conference Room A', location: '2nd Floor', capacity: 40, description: 'Medium-sized meeting room with AV.' },
      { name: 'Rooftop Terrace', location: 'Rooftop', capacity: 120, description: 'Open-air space with city views.' }
    ];
    for (const s of spaces) await Space.create(s);
    console.log('Seeded spaces and admin user');
    process.exit(0);
  } catch (err) {
    console.error('Seeding failed', err);
    process.exit(1);
  }
})();
EOF

cat > "${ROOT_DIR}/backend/README.md" <<'EOF'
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
EOF

# Frontend directories and files
mkdir -p "${ROOT_DIR}/frontend"
mkdir -p "${ROOT_DIR}/frontend/src"
mkdir -p "${ROOT_DIR}/frontend/src/components"
mkdir -p "${ROOT_DIR}/frontend/public"

cat > "${ROOT_DIR}/frontend/package.json" <<'EOF'
{
  "name": "event-space-frontend",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-scripts": "5.0.1"
  },
  "scripts": {
    "start": "PORT=3000 react-scripts start",
    "build": "react-scripts build"
  }
}
EOF

cat > "${ROOT_DIR}/frontend/public/index.html" <<'EOF'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width,initial-scale=1" />
    <title>Event Space Booking</title>
  </head>
  <body>
    <div id="root"></div>
    <!-- react-scripts will inject scripts in development -->
  </body>
</html>
EOF

cat > "${ROOT_DIR}/frontend/src/index.js" <<'EOF'
import React from 'react';
import { createRoot } from 'react-dom/client';
import App from './App';
import './App.css';

const root = createRoot(document.getElementById('root'));
root.render(<App />);
EOF

cat > "${ROOT_DIR}/frontend/src/App.js" <<'EOF'
import React, { useState, useEffect } from 'react';
import Login from './components/Login';
import Register from './components/Register';
import SpacesList from './components/SpacesList';
import MyBookings from './components/MyBookings';
import api from './api';

function App() {
  const [token, setToken] = useState(localStorage.getItem('token'));
  const [user, setUser] = useState(JSON.parse(localStorage.getItem('user')) || null);

  useEffect(() => {
    if (token) {
      localStorage.setItem('token', token);
    } else {
      localStorage.removeItem('token');
    }
    if (user) localStorage.setItem('user', JSON.stringify(user)); else localStorage.removeItem('user');
  }, [token, user]);

  async function handleLogin({ token, user }) {
    setToken(token);
    setUser(user);
  }

  function logout() {
    setToken(null);
    setUser(null);
  }

  return (
    <div className="container">
      <header>
        <h1>Event Space Booking</h1>
        <div className="auth">
          {user ? (
            <div>
              <span>Welcome, {user.name}</span>
              <button onClick={logout}>Logout</button>
            </div>
          ) : (
            <div>
              <small>Not logged in</small>
            </div>
          )}
        </div>
      </header>

      <main>
        {!user ? (
          <div className="auth-forms">
            <Login onLogin={handleLogin} />
            <Register onRegister={handleLogin} />
          </div>
        ) : (
          <>
            <SpacesList token={token} />
            <MyBookings token={token} />
          </>
        )}
      </main>

      <footer>
        <small>Demo Event Space Booking System</small>
      </footer>
    </div>
  );
}

export default App;
EOF

cat > "${ROOT_DIR}/frontend/src/api.js" <<'EOF'
const API_BASE = process.env.REACT_APP_API_BASE || 'http://localhost:4000/api';

async function request(path, options = {}, token) {
  const headers = options.headers || {};
  headers['Content-Type'] = 'application/json';
  if (token) headers['Authorization'] = `Bearer ${token}`;
  const res = await fetch(`${API_BASE}${path}`, { ...options, headers });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw { status: res.status, data };
  return data;
}

export default {
  auth: {
    register: (payload) => request('/auth/register', { method: 'POST', body: JSON.stringify(payload) }),
    login: (payload) => request('/auth/login', { method: 'POST', body: JSON.stringify(payload) })
  },
  spaces: {
    list: () => request('/spaces', { method: 'GET' })
  },
  bookings: {
    create: (payload, token) => request('/bookings', { method: 'POST', body: JSON.stringify(payload) }, token),
    list: (token) => request('/bookings', { method: 'GET' }, token),
    cancel: (id, token) => request(`/bookings/${id}`, { method: 'DELETE' }, token)
  }
};
EOF

cat > "${ROOT_DIR}/frontend/src/components/Login.js" <<'EOF'
import React, { useState } from 'react';
import api from '../api';

export default function Login({ onLogin }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [err, setErr] = useState('');

  async function submit(e) {
    e.preventDefault();
    setErr('');
    try {
      const data = await api.auth.login({ email, password });
      onLogin({ token: data.token, user: data.user });
    } catch (e) {
      setErr(e.data?.error || 'Login failed');
    }
  }

  return (
    <div className="card">
      <h3>Login</h3>
      <form onSubmit={submit}>
        <input value={email} onChange={e => setEmail(e.target.value)} placeholder="Email" />
        <input value={password} onChange={e => setPassword(e.target.value)} placeholder="Password" type="password" />
        <button type="submit">Login</button>
      </form>
      {err && <div className="error">{err}</div>}
    </div>
  );
}
EOF

cat > "${ROOT_DIR}/frontend/src/components/Register.js" <<'EOF'
import React, { useState } from 'react';
import api from '../api';

export default function Register({ onRegister }) {
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [err, setErr] = useState('');

  async function submit(e) {
    e.preventDefault();
    setErr('');
    try {
      const data = await api.auth.register({ name, email, password });
      onRegister({ token: data.token, user: data.user });
    } catch (e) {
      setErr(e.data?.error || 'Registration failed');
    }
  }

  return (
    <div className="card">
      <h3>Register</h3>
      <form onSubmit={submit}>
        <input value={name} onChange={e => setName(e.target.value)} placeholder="Name" />
        <input value={email} onChange={e => setEmail(e.target.value)} placeholder="Email" />
        <input value={password} onChange={e => setPassword(e.target.value)} placeholder="Password" type="password" />
        <button type="submit">Register</button>
      </form>
      {err && <div className="error">{err}</div>}
    </div>
  );
}
EOF

cat > "${ROOT_DIR}/frontend/src/components/SpacesList.js" <<'EOF'
import React, { useEffect, useState } from 'react';
import api from '../api';
import BookSpace from './BookSpace';

export default function SpacesList({ token }) {
  const [spaces, setSpaces] = useState([]);
  const [selected, setSelected] = useState(null);
  const [error, setError] = useState('');

  useEffect(() => {
    api.spaces.list()
      .then(setSpaces)
      .catch(e => setError(e.data?.error || 'Failed to load spaces'));
  }, []);

  return (
    <div className="card">
      <h3>Available Spaces</h3>
      {error && <div className="error">{error}</div>}
      <ul className="spaces">
        {spaces.map(s => (
          <li key={s.id}>
            <div>
              <strong>{s.name}</strong> <span>({s.capacity} ppl)</span>
              <div className="muted">{s.location}</div>
              <div>{s.description}</div>
            </div>
            <div>
              <button onClick={() => setSelected(s)}>Book</button>
            </div>
          </li>
        ))}
      </ul>

      {selected && <BookSpace space={selected} token={token} onClose={() => setSelected(null)} />}
    </div>
  );
}
EOF

cat > "${ROOT_DIR}/frontend/src/components/BookSpace.js" <<'EOF'
import React, { useState } from 'react';
import api from '../api';

export default function BookSpace({ space, token, onClose }) {
  const [start, setStart] = useState('');
  const [end, setEnd] = useState('');
  const [purpose, setPurpose] = useState('');
  const [msg, setMsg] = useState('');

  async function submit(e) {
    e.preventDefault();
    setMsg('');
    try {
      const booking = await api.bookings.create({
        spaceId: space.id,
        startTime: start,
        endTime: end,
        purpose
      }, token);
      setMsg('Booking confirmed!');
      setTimeout(() => { onClose(); }, 1000);
    } catch (e) {
      setMsg(e.data?.error || 'Booking failed');
    }
  }

  return (
    <div className="modal">
      <div className="modal-content card">
        <h4>Book: {space.name}</h4>
        <form onSubmit={submit}>
          <label>Start (ISO):</label>
          <input value={start} onChange={e => setStart(e.target.value)} placeholder="2025-11-10T09:00:00Z" />
          <label>End (ISO):</label>
          <input value={end} onChange={e => setEnd(e.target.value)} placeholder="2025-11-10T12:00:00Z" />
          <label>Purpose:</label>
          <input value={purpose} onChange={e => setPurpose(e.target.value)} placeholder="Meeting / Wedding" />
          <div className="modal-actions">
            <button type="submit">Confirm Booking</button>
            <button type="button" onClick={onClose}>Cancel</button>
          </div>
        </form>
        {msg && <div className="muted">{msg}</div>}
      </div>
    </div>
  );
}
EOF

cat > "${ROOT_DIR}/frontend/src/components/MyBookings.js" <<'EOF'
import React, { useEffect, useState } from 'react';
import api from '../api';

export default function MyBookings({ token }) {
  const [bookings, setBookings] = useState([]);
  const [err, setErr] = useState('');

  async function load() {
    try {
      const data = await api.bookings.list(token);
      setBookings(data);
    } catch (e) {
      setErr(e.data?.error || 'Failed to load bookings');
    }
  }

  useEffect(() => { load(); }, [token]);

  async function cancel(id) {
    try {
      await api.bookings.cancel(id, token);
      load();
    } catch (e) {
      setErr(e.data?.error || 'Cancel failed');
    }
  }

  return (
    <div className="card">
      <h3>My Bookings</h3>
      {err && <div className="error">{err}</div>}
      <ul>
        {bookings.map(b => (
          <li key={b.id}>
            <div>
              <strong>{b.Space?.name || 'Unknown Space'}</strong> — {new Date(b.startTime).toLocaleString()} to {new Date(b.endTime).toLocaleString()}
              <div className="muted">{b.purpose || ''} — status: {b.status}</div>
            </div>
            {b.status !== 'cancelled' && <button onClick={() => cancel(b.id)}>Cancel</button>}
          </li>
        ))}
      </ul>
    </div>
  );
}
EOF

cat > "${ROOT_DIR}/frontend/src/App.css" <<'EOF'
body { font-family: Arial, sans-serif; background:#f6f8fa; color:#111; margin:0; padding:0;}
.container { max-width:1000px; margin:20px auto; padding:10px;}
header { display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;}
.card { background:#fff; padding:12px; border-radius:6px; box-shadow:0 1px 2px rgba(0,0,0,0.05); margin-bottom:12px;}
.auth-forms { display:flex; gap:12px; }
input { display:block; width:100%; margin:6px 0 12px; padding:8px; }
button { padding:8px 12px; margin-left:6px; }
.spaces { list-style:none; padding:0; }
.spaces li { display:flex; justify-content:space-between; border-bottom:1px solid #eee; padding:8px 0; }
.muted { color:#666; font-size:0.9em; }
.error { color:crimson; margin-top:6px; }
.modal { position:fixed; left:0; top:0; right:0; bottom:0; display:flex; align-items:center; justify-content:center; background:rgba(0,0,0,0.4); }
.modal-content { width:420px; }
.modal-actions { display:flex; gap:8px; justify-content:flex-end; }
footer { margin-top:20px; text-align:center; color:#666; }
EOF

cat > "${ROOT_DIR}/frontend/README.md" <<'EOF'
# Event Space Frontend

Requirements:
- Node.js 18+
- npm

Setup:
1. cd frontend
2. npm install
3. Start the backend (see backend/README)
4. npm start
5. Open http://localhost:3000

Notes:
- The frontend expects backend at http://localhost:4000/api by default. Change REACT_APP_API_BASE to point elsewhere.
EOF

# Set permissions
chmod -R a+r "${ROOT_DIR}"

echo "All files created. Now staging and committing..."

# Stage, commit and push
git add .
git commit -m "Add project files" || echo "Nothing to commit or commit failed."

# Ensure branch main
git branch -M main || true

echo "Pushing to origin main..."
git push -u origin main

echo "Done. If push succeeded, your repository on GitHub should now contain all files."
echo "Open: https://github.com/Abishek-nan/EventSpaceBookingSystem"
