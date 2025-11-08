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
