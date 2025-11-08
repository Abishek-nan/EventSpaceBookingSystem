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
