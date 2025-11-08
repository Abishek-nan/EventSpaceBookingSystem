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
