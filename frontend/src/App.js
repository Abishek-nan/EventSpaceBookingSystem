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
