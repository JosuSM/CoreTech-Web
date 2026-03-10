import { Router } from 'express';
import pool from '../db.js';

const router = Router();

router.get('/brands', async (_req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT DISTINCT marca FROM Produtos WHERE marca IS NOT NULL ORDER BY marca ASC'
    );
    res.json(rows.map((r) => r.marca));
  } catch (error) {
    res.status(500).json({ error: 'Erro ao listar marcas.' });
  }
});

router.get('/', async (req, res) => {
  const { search, idcategoria, marca, prebuilt, preco_min, preco_max } = req.query;
  const searchParam = search ? `%${search}%` : null;

  try {
    const conditions = ['(? IS NULL OR p.nome LIKE ? OR p.marca LIKE ? OR p.sku LIKE ?)'];
    const params = [searchParam, searchParam, searchParam, searchParam];

    if (idcategoria) {
      conditions.push('p.idcategoria = ?');
      params.push(Number(idcategoria));
    }

    if (marca) {
      conditions.push('p.marca = ?');
      params.push(marca);
    }

    if (prebuilt !== undefined && prebuilt !== '') {
      conditions.push('p.prebuilt = ?');
      params.push(prebuilt === 'true' || prebuilt === '1' ? 1 : 0);
    }

    if (preco_min) {
      conditions.push('p.preco_base >= ?');
      params.push(Number(preco_min));
    }

    if (preco_max) {
      conditions.push('p.preco_base <= ?');
      params.push(Number(preco_max));
    }

    const sql = `
      SELECT
        p.idproduto,
        p.nome,
        p.marca,
        p.sku,
        p.preco_base,
        p.prebuilt,
        c.nome AS categoria,
        COALESCE(i.stock, 0) AS stock,
        i.localizacao
      FROM Produtos p
      LEFT JOIN Categorias c ON p.idcategoria = c.idcategoria
      LEFT JOIN Inventario i ON p.idproduto = i.idproduto
      WHERE ${conditions.join(' AND ')}
      ORDER BY p.preco_base DESC
    `;

    const [rows] = await pool.query(sql, params);
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao listar produtos.' });
  }
});

export default router;
