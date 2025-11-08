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
