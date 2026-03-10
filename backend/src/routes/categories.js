import { Router } from 'express';
import pool from '../db.js';

const router = Router();

router.get('/', async (_req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT idcategoria, nome, descricao FROM Categorias ORDER BY nome ASC'
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao listar categorias.' });
  }
});

export default router;
