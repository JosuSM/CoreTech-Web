# CoreTech — Painel de Gestão Web

Aplicação web full-stack para monitorização e gestão da base de dados CoreTech. Permite consultar produtos, inventário, encomendas e clientes em tempo real, com filtros interativos em todas as secções.

---

## Tecnologias Utilizadas

| Camada | Tecnologia |
|---|---|
| Frontend | React 18, Vite, Axios |
| Backend | Node.js, Express 4, MySQL2 |
| Base de dados | MySQL 8.4 |
| Infraestrutura | Docker, Docker Compose |

---

## Estrutura do Projeto

```
CoreTech-Web/
├── backend/                  # API REST (Express)
│   ├── src/
│   │   ├── index.js          # Ponto de entrada do servidor
│   │   ├── db.js             # Ligação ao MySQL
│   │   └── routes/           # Rotas da API
│   │       ├── categories.js
│   │       ├── customers.js
│   │       ├── inventory.js
│   │       ├── orders.js
│   │       └── products.js
│   └── database/
│       └── coretech.sql      # Script de criação e população da BD
├── frontend/                 # Interface React (Vite)
│   └── src/
│       ├── App.jsx           # Componente principal com filtros
│       ├── styles.css        # Estilos globais
│       └── components/
│           ├── DataTable.jsx # Tabela de dados reutilizável
│           ├── FilterBar.jsx # Barra de filtros interativos
│           └── StatCard.jsx  # Cartão de estatísticas
├── docker-compose.yml        # Orquestração de serviços
├── Makefile                  # Atalhos de comandos Docker
└── start.js                  # Script de arranque interativo
```

---

## Arranque Rápido

### Opção 1 — Script Interativo (Recomendado)

Selecione o script adequado ao seu sistema operativo:

**Linux / macOS:**
```bash
./start.sh
```

**Windows (Linha de Comandos):**
```cmd
start.bat
```

**Windows (PowerShell):**
```powershell
.\start.ps1
```

**Qualquer sistema (Node.js):**
```bash
node start.js
```

O menu interativo permite escolher entre iniciar com Docker ou iniciar os serviços manualmente.

---

### Opção 2 — Docker Compose (Comando Direto)

Inicia a base de dados MySQL, o backend e o frontend num único comando:

```bash
docker compose up --build -d
```

Para verificar o estado dos serviços:

```bash
docker compose ps
```

Para consultar os registos em tempo real:

```bash
docker compose logs -f
```

Para parar todos os serviços:

```bash
docker compose down
```

Para reiniciar e apagar todos os dados persistidos:

```bash
docker compose down -v
```

**Atalhos via Makefile:**

```bash
make up      # Iniciar todos os serviços
make down    # Parar todos os serviços
make logs    # Ver registos em tempo real
make ps      # Estado dos contentores
make reset   # Reiniciar e apagar dados
make db-export              # Exportar base de dados para backups/
make db-import FILE=...     # Importar ficheiro SQL para a base de dados
```

---

## Importar e Exportar a Base de Dados

Esta funcionalidade permite transferir os dados da base de dados entre dispositivos.

### Exportar (criar cópia de segurança)

**Script interativo:**
```bash
node start.js
# Selecionar opção 3
```

**Makefile:**
```bash
make db-export
```

O ficheiro é gravado automaticamente em `backups/coretech_YYYYMMDD_HHMMSS.sql`.

> A pasta `backups/` está incluída no `.gitignore` para evitar que ficheiros de grande dimensão ou com dados sensíveis sejam enviados para o repositório.

### Importar (restaurar numa nova máquina)

1. Copie o ficheiro `.sql` de `backups/` para a nova máquina (via USB, rede, etc.).
2. Inicie os serviços com `node start.js` ou `make up`.
3. Execute a importação:

**Script interativo:**
```bash
node start.js
# Selecionar opção 4 e indicar o caminho do ficheiro
```

**Makefile:**
```bash
make db-import FILE=backups/coretech_20260310_120000.sql
```

**Comando direto:**
```bash
docker exec -i coretech-db mysql -uroot -proot CoreTech < backups/ficheiro.sql
```

---

### Opção 3 — Arranque Manual (Sem Docker)

**Passo 1 — Criar a base de dados:**

```bash
mysql -u root -p < backend/database/coretech.sql
```

**Passo 2 — Configurar e iniciar o backend:**

```bash
cd backend
cp .env.example .env
# Edite o ficheiro .env com as credenciais da sua instância MySQL
npm install
npm run dev
```

**Passo 3 — Configurar e iniciar o frontend:**

```bash
cd frontend
npm install
npm run dev
```

---

## URLs de Acesso

| Serviço | URL |
|---|---|
| Frontend | `http://localhost:5173` |
| API (via proxy do frontend) | `http://localhost:5173/api` |
| API direta | `http://localhost:4000/api` |
| MySQL | `localhost:3307` (utilizador: `root`, palavra-passe: `root`) |

---

## Endpoints da API

| Método | Rota | Descrição |
|---|---|---|
| GET | `/api/health` | Estado da ligação à base de dados |
| GET | `/api/categories` | Lista todas as categorias |
| GET | `/api/products` | Lista produtos (com filtros) |
| GET | `/api/products/brands` | Lista todas as marcas distintas |
| GET | `/api/inventory/low-stock` | Produtos com stock abaixo do limite |
| GET | `/api/customers` | Lista todos os clientes |
| GET | `/api/customers/whales` | Clientes com total gasto acima de um valor |
| GET | `/api/orders/history` | Histórico de encomendas (com filtros) |

### Parâmetros de Filtro

**`GET /api/products`**

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `search` | string | Pesquisa por nome, marca ou SKU |
| `idcategoria` | número | Filtra por categoria |
| `marca` | string | Filtra por marca |
| `prebuilt` | boolean | `true` para pré-montados, `false` para componentes |
| `preco_min` | número | Preço mínimo (€) |
| `preco_max` | número | Preço máximo (€) |

**`GET /api/orders/history`**

| Parâmetro | Tipo | Valores possíveis |
|---|---|---|
| `estado` | string | `Pendente`, `Processamento`, `Pago`, `Enviado`, `Entregue`, `Cancelado` |
| `metodo_pagamento` | string | `Multibanco`, `MBWAY`, `Cartao`, `Numerario`, `Transferencia` |

**`GET /api/customers/whales`**

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `minTotal` | número | Total mínimo gasto (padrão: 500) |
| `tipo_cliente` | string | `Individual` ou `Empresa` |

---

## Funcionalidades do Painel

- **Cartões de estatísticas** — total de produtos, pré-montados em catálogo, artigos em stock crítico e preço médio.
- **Tabela de Produtos** — filtros por pesquisa livre, categoria, marca, tipo (pré-montado ou componente) e intervalo de preço.
- **Alerta de Stock Reduzido** — configuração dinâmica do limite mínimo de stock.
- **Encomendas** — filtros por estado e método de pagamento.
- **Clientes de Alto Valor** — filtros por tipo de cliente e total mínimo gasto.

## 3) Configurar frontend

```bash
cd frontend
cp .env.example .env
npm install
npm run dev
```

Frontend por defeito: `http://localhost:5173`

## Endpoints principais

- `GET /api/health`
- `GET /api/categories`
- `GET /api/products`
- `GET /api/inventory/low-stock?threshold=5`
- `GET /api/customers`
- `GET /api/customers/whales?minTotal=500`
- `GET /api/orders/history`

## Nota

O projeto foi criado em workspace separado para manter isolamento dos restantes projetos.
Na stack Docker, a base de dados é inicializada automaticamente a partir de `backend/database/coretech.sql`.
