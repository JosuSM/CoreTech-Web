import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import pool from './db.js';

import categoriesRouter from './routes/categories.js';
import productsRouter from './routes/products.js';
import inventoryRouter from './routes/inventory.js';
import customersRouter from './routes/customers.js';
import ordersRouter from './routes/orders.js';

dotenv.config();

const app = express();
const port = Number(process.env.PORT || 4000);

app.use(cors());
app.use(express.json());

app.get('/api/health', async (_req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ status: 'ok', database: 'connected' });
  } catch (error) {
    res.status(500).json({ status: 'error', database: 'disconnected' });
  }
});

app.use('/api/categories', categoriesRouter);
app.use('/api/products', productsRouter);
app.use('/api/inventory', inventoryRouter);
app.use('/api/customers', customersRouter);
app.use('/api/orders', ordersRouter);

app.listen(port, () => {
  // Log simples para confirmar o arranque do serviço.
  console.log(`CoreTech API em http://localhost:${port}`);
});
