import { Router } from 'express';
import pool from '../db.js';

const router = Router();

router.get('/low-stock', async (req, res) => {
  const threshold = Number(req.query.threshold || 5);

  try {
    const [rows] = await pool.query(
      `
      SELECT
        i.idproduto,
        p.nome,
        i.stock,
        i.localizacao
      FROM Inventario i
      JOIN Produtos p ON i.idproduto = p.idproduto
      WHERE i.stock < ?
      ORDER BY i.stock ASC
      `,
      [threshold]
    );

    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao consultar stock reduzido.' });
  }
});

export default router;
