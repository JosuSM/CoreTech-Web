import { useEffect, useMemo, useState, useCallback } from 'react';
import axios from 'axios';
import StatCard from './components/StatCard.jsx';
import DataTable from './components/DataTable.jsx';
import FilterBar from './components/FilterBar.jsx';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://localhost:4000/api'
});

const ESTADOS_ENCOMENDA = ['Pendente', 'Processamento', 'Pago', 'Enviado', 'Entregue', 'Cancelado'];
const METODOS_PAGAMENTO = ['Multibanco', 'MBWAY', 'Cartao', 'Numerario', 'Transferencia'];
const TIPOS_CLIENTE = ['Individual', 'Empresa'];

const INIT_PRODUCT  = { search: '', idcategoria: '', marca: '', prebuilt: '', preco_min: '', preco_max: '' };
const INIT_ORDER    = { estado: '', metodo_pagamento: '' };
const INIT_CUSTOMER = { tipo_cliente: '', minTotal: '500' };
const INIT_STOCK    = { threshold: '5' };

export default function App() {
  const [categories, setCategories] = useState([]);
  const [brands, setBrands] = useState([]);
  const [products, setProducts] = useState([]);
  const [lowStock, setLowStock] = useState([]);
  const [whales, setWhales] = useState([]);
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);

  const [productFilters, setProductFilters] = useState(INIT_PRODUCT);
  const [orderFilters, setOrderFilters] = useState(INIT_ORDER);
  const [customerFilters, setCustomerFilters] = useState(INIT_CUSTOMER);
  const [stockFilters, setStockFilters] = useState(INIT_STOCK);

  const fetchProducts = useCallback(async (f) => {
    const params = {};
    if (f.search)      params.search      = f.search;
    if (f.idcategoria) params.idcategoria = f.idcategoria;
    if (f.marca)       params.marca       = f.marca;
    if (f.prebuilt !== '') params.prebuilt = f.prebuilt;
    if (f.preco_min)   params.preco_min   = f.preco_min;
    if (f.preco_max)   params.preco_max   = f.preco_max;
    const res = await api.get('/products', { params });
    setProducts(res.data);
  }, []);

  const fetchOrders = useCallback(async (f) => {
    const params = {};
    if (f.estado)            params.estado            = f.estado;
    if (f.metodo_pagamento)  params.metodo_pagamento  = f.metodo_pagamento;
    const res = await api.get('/orders/history', { params });
    setOrders(res.data);
  }, []);

  const fetchCustomers = useCallback(async (f) => {
    const params = { minTotal: f.minTotal || 0 };
    if (f.tipo_cliente) params.tipo_cliente = f.tipo_cliente;
    const res = await api.get('/customers/whales', { params });
    setWhales(res.data);
  }, []);

  const fetchStock = useCallback(async (f) => {
    const res = await api.get('/inventory/low-stock', { params: { threshold: f.threshold || 5 } });
    setLowStock(res.data);
  }, []);

  useEffect(() => {
    const init = async () => {
      try {
        const [catRes, brandRes] = await Promise.all([
          api.get('/categories'),
          api.get('/products/brands')
        ]);
        setCategories(catRes.data);
        setBrands(brandRes.data);

        await Promise.all([
          fetchProducts(INIT_PRODUCT),
          fetchOrders(INIT_ORDER),
          fetchCustomers(INIT_CUSTOMER),
          fetchStock(INIT_STOCK)
        ]);
      } catch (err) {
        console.error('Erro ao carregar dados iniciais', err);
      } finally {
        setLoading(false);
      }
    };
    init();
  }, [fetchProducts, fetchOrders, fetchCustomers, fetchStock]);

  const handleProduct = (key, value) => {
    const next = { ...productFilters, [key]: value };
    setProductFilters(next);
    fetchProducts(next);
  };

  const handleOrder = (key, value) => {
    const next = { ...orderFilters, [key]: value };
    setOrderFilters(next);
    fetchOrders(next);
  };

  const handleCustomer = (key, value) => {
    const next = { ...customerFilters, [key]: value };
    setCustomerFilters(next);
    fetchCustomers(next);
  };

  const handleStock = (key, value) => {
    const next = { ...stockFilters, [key]: value };
    setStockFilters(next);
    fetchStock(next);
  };

  const stats = useMemo(() => {
    const totalProducts = products.length;
    const prebuiltCount = products.filter((item) => item.prebuilt).length;
    const stockCritical = lowStock.length;
    const averagePrice = totalProducts
      ? (products.reduce((sum, p) => sum + Number(p.preco_base), 0) / totalProducts).toFixed(2)
      : '0.00';

    return { totalProducts, prebuiltCount, stockCritical, averagePrice };
  }, [products, lowStock]);

  return (
    <div className="app-shell">
      <header className="hero">
        <p className="eyebrow">CoreTech Platform</p>
        <h1>Control Center</h1>
        <p className="subtitle">
          Monitorização de produtos, stock crítico e clientes de alto valor em tempo real.
        </p>
      </header>

      <section className="stats-grid">
        <StatCard label="Produtos" value={stats.totalProducts} accent="cyan" />
        <StatCard label="Pré-montados" value={stats.prebuiltCount} accent="amber" />
        <StatCard label="Stock Crítico" value={stats.stockCritical} accent="pink" />
        <StatCard label="Preço Médio" value={`${stats.averagePrice} EUR`} accent="lime" />
      </section>

      {loading ? (
        <div className="panel" style={{ padding: '1.5rem', marginTop: '1.1rem' }}>
          A carregar dados...
        </div>
      ) : (
        <main className="grid-layout">
          <DataTable
            title="Produtos"
            filters={
              <FilterBar
                filters={[
                  { key: 'search',      type: 'text',   label: 'Pesquisa',        value: productFilters.search,      placeholder: 'Nome, marca ou SKU…' },
                  { key: 'idcategoria', type: 'select', label: 'Categoria',       value: productFilters.idcategoria, options: categories.map((c) => ({ value: c.idcategoria, label: c.nome })) },
                  { key: 'marca',       type: 'select', label: 'Marca',           value: productFilters.marca,       options: brands.map((b) => ({ value: b, label: b })) },
                  { key: 'prebuilt',    type: 'select', label: 'Pré-montado',     value: productFilters.prebuilt,    options: [{ value: 'true', label: 'Sim' }, { value: 'false', label: 'Não' }] },
                  { key: 'preco_min',   type: 'number', label: 'Preço Mín. (€)', value: productFilters.preco_min,   placeholder: '0',  min: 0 },
                  { key: 'preco_max',   type: 'number', label: 'Preço Máx. (€)', value: productFilters.preco_max,   placeholder: '∞', min: 0 }
                ]}
                onChange={handleProduct}
                onReset={() => { setProductFilters(INIT_PRODUCT); fetchProducts(INIT_PRODUCT); }}
              />
            }
            columns={[
              { key: 'nome',       label: 'Nome' },
              { key: 'marca',      label: 'Marca' },
              { key: 'categoria',  label: 'Categoria' },
              { key: 'stock',      label: 'Stock' },
              { key: 'preco_base', label: 'Preço Base' }
            ]}
            rows={products.map((row) => ({
              ...row,
              preco_base: `${Number(row.preco_base).toFixed(2)} EUR`
            }))}
          />

          <DataTable
            title="Alerta de Stock Reduzido"
            filters={
              <FilterBar
                filters={[
                  { key: 'threshold', type: 'number', label: 'Limite de Stock', value: stockFilters.threshold, placeholder: '5', min: 0 }
                ]}
                onChange={handleStock}
                onReset={() => { setStockFilters(INIT_STOCK); fetchStock(INIT_STOCK); }}
              />
            }
            columns={[
              { key: 'nome',        label: 'Produto' },
              { key: 'stock',       label: 'Stock Atual' },
              { key: 'localizacao', label: 'Localização' }
            ]}
            rows={lowStock}
          />

          <DataTable
            title="Encomendas"
            filters={
              <FilterBar
                filters={[
                  { key: 'estado',           type: 'select', label: 'Estado',    value: orderFilters.estado,           options: ESTADOS_ENCOMENDA.map((e) => ({ value: e, label: e })) },
                  { key: 'metodo_pagamento', type: 'select', label: 'Pagamento', value: orderFilters.metodo_pagamento, options: METODOS_PAGAMENTO.map((m) => ({ value: m, label: m })) }
                ]}
                onChange={handleOrder}
                onReset={() => { setOrderFilters(INIT_ORDER); fetchOrders(INIT_ORDER); }}
              />
            }
            columns={[
              { key: 'cliente',          label: 'Cliente' },
              { key: 'estado',           label: 'Estado' },
              { key: 'metodo_pagamento', label: 'Pagamento' },
              { key: 'produto',          label: 'Produto' },
              { key: 'quantidade',       label: 'Qtd.' },
              { key: 'subtotal',         label: 'Subtotal' },
              { key: 'data_encomenda',   label: 'Data' }
            ]}
            rows={orders.map((row) => ({
              ...row,
              subtotal: `${Number(row.subtotal).toFixed(2)} EUR`,
              data_encomenda: new Date(row.data_encomenda).toLocaleDateString('pt-PT')
            }))}
          />

          <DataTable
            title="Clientes de Alto Valor"
            filters={
              <FilterBar
                filters={[
                  { key: 'tipo_cliente', type: 'select', label: 'Tipo de Cliente',  value: customerFilters.tipo_cliente, options: TIPOS_CLIENTE.map((t) => ({ value: t, label: t })) },
                  { key: 'minTotal',     type: 'number', label: 'Total Mínimo (€)', value: customerFilters.minTotal,     placeholder: '500', min: 0 }
                ]}
                onChange={handleCustomer}
                onReset={() => { setCustomerFilters(INIT_CUSTOMER); fetchCustomers(INIT_CUSTOMER); }}
              />
            }
            columns={[
              { key: 'nome',             label: 'Cliente' },
              { key: 'tipo_cliente',     label: 'Tipo' },
              { key: 'total_encomendas', label: 'Encomendas' },
              { key: 'total_gasto',      label: 'Total Gasto' }
            ]}
            rows={whales.map((row) => ({
              ...row,
              total_gasto: `${Number(row.total_gasto).toFixed(2)} EUR`
            }))}
          />
        </main>
      )}
    </div>
  );
}
