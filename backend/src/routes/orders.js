import { Router } from 'express';
import pool from '../db.js';

const router = Router();

router.get('/history', async (req, res) => {
  const { estado, metodo_pagamento } = req.query;

  const validEstados = ['Pendente', 'Processamento', 'Pago', 'Enviado', 'Entregue', 'Cancelado'];
  const validMetodos = ['Multibanco', 'MBWAY', 'Cartao', 'Numerario', 'Transferencia'];

  const estadoFilter = validEstados.includes(estado) ? estado : null;
  const metodoFilter = validMetodos.includes(metodo_pagamento) ? metodo_pagamento : null;

  try {
    const conditions = [];
    const params = [];

    if (estadoFilter) {
      conditions.push('e.estado = ?');
      params.push(estadoFilter);
    }

    if (metodoFilter) {
      conditions.push('e.metodo_pagamento = ?');
      params.push(metodoFilter);
    }

    const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

    const [rows] = await pool.query(
      `
      SELECT
        e.idencomenda,
        c.nome AS cliente,
        c.tipo_cliente,
        e.data_encomenda,
        e.estado,
        e.metodo_pagamento,
        p.nome AS produto,
        i.quantidade,
        i.preco,
        (i.quantidade * i.preco) AS subtotal,
        g.num_serie,
        g.data_fim AS validade_garantia
      FROM Encomendas e
      JOIN Clientes c ON c.idclientes = e.idclientes
      JOIN Items_Encomenda i ON i.idencomenda = e.idencomenda
      JOIN Produtos p ON p.idproduto = i.idproduto
      LEFT JOIN Garantias g ON g.iditem = i.iditem
      ${whereClause}
      ORDER BY e.data_encomenda DESC
      `,
      params
    );

    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao consultar o histórico de encomendas.' });
  }
});

export default router;
