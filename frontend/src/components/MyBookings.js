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
