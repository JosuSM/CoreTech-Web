import { Router } from 'express';
import pool from '../db.js';

const router = Router();

router.get('/', async (_req, res) => {
  try {
    const [rows] = await pool.query(
      `
      SELECT
        c.idclientes,
        c.nome,
        c.email,
        c.tipo_cliente,
        COUNT(e.idencomenda) AS total_encomendas,
        COALESCE(SUM(e.total), 0) AS total_gasto
      FROM Clientes c
      LEFT JOIN Encomendas e ON c.idclientes = e.idclientes
      GROUP BY c.idclientes, c.nome, c.email, c.tipo_cliente
      ORDER BY total_gasto DESC
      `
    );

    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao listar clientes.' });
  }
});

router.get('/whales', async (req, res) => {
  const minTotal = Number(req.query.minTotal ?? 500);
  const { tipo_cliente } = req.query;

  const validTipos = ['Individual', 'Empresa'];
  const tipoFilter = validTipos.includes(tipo_cliente) ? tipo_cliente : null;

  try {
    const whereClause = tipoFilter ? 'WHERE c.tipo_cliente = ?' : '';
    const queryParams = tipoFilter ? [tipoFilter, minTotal] : [minTotal];

    const [rows] = await pool.query(
      `
      SELECT
        c.nome,
        c.tipo_cliente,
        COUNT(e.idencomenda) AS total_encomendas,
        SUM(e.total) AS total_gasto
      FROM Clientes c
      JOIN Encomendas e ON c.idclientes = e.idclientes
      ${whereClause}
      GROUP BY c.idclientes, c.nome, c.tipo_cliente
      HAVING SUM(e.total) > ?
      ORDER BY total_gasto DESC
      `,
      queryParams
    );

    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao listar clientes de alto valor.' });
  }
});

export default router;
