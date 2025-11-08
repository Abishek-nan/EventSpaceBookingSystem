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
