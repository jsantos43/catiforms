# CatiForms

**Crie formulários, compartilhe um link e analise as respostas**

Plataforma web de criação, compartilhamento e análise de formulários, desenvolvida para o
**Banco de Talentos 2026 da CATI Jr.**

![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=flat&logo=typescript&logoColor=white)
![React](https://img.shields.io/badge/React_19-20232A?style=flat&logo=react&logoColor=61DAFB)
![Node.js](https://img.shields.io/badge/Node.js_24-339933?style=flat&logo=nodedotjs&logoColor=white)
![Express](https://img.shields.io/badge/Express_5-000000?style=flat&logo=express&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL_18-4169E1?style=flat&logo=postgresql&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-2D3748?style=flat&logo=prisma&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![License](https://img.shields.io/badge/licença-MIT-green?style=flat)

---

## 💡 Sobre o projeto

O **CatiForms** é um sistema para criar formulários, compartilhá-los por link e reunir as
respostas em um só lugar.

O projeto foi desenvolvido para uma demanda do **Banco de Talentos da CATI Jr.** e segue os
requisitos definidos no [documento do processo](BANCO_DE_TALENTO-REQUISITIOS.pdf). A proposta é
oferecer à CATI Jr. uma **plataforma de formulários própria**, para usar no dia a dia em processos
seletivos, pesquisas internas e coleta de feedbacks, mantendo todos os dados sob controle da empresa.

> O atendimento a cada requisito pode ser conferido em [`Requisitos.md`](Requisitos.md).

---

## ✨ Features

### Para quem cria
- 🔐 **Cadastro e login** com username único e senha protegida por hash (bcrypt).
- 📝 **Editor de formulários** com título, descrição e três tipos de pergunta:
  - **Discursiva**: resposta em texto livre;
  - **Múltipla escolha**: quantas opções quiser, sem limite de marcação;
  - **Escolha única com justificativa**: o respondente escolhe uma opção e explica o porquê.
- 📧 **Coleta de e-mail opcional**, ativada por formulário com um clique.
- 🛟 **Proteção contra perda de trabalho**: o navegador avisa antes de sair com um formulário não publicado.
- 🔗 **Link público gerado automaticamente** na publicação, com botão de copiar.
- 🔒 **Formulários imutáveis após a publicação**: as respostas coletadas nunca ficam inconsistentes.

### Para quem responde
- 🌍 **Sem cadastro**: basta abrir o link.
- 📱 **Página responsiva**, funciona no celular e no computador.
- ✅ **Validação clara e acessível**: todas as perguntas são obrigatórias, e os erros aparecem
  junto de cada campo, com foco automático no primeiro problema.

### Para quem analisa
- 📊 **Painel com todos os formulários** da plataforma, com busca por título ou criador e contagem
  de perguntas e respostas.
- 🔍 **Duas visualizações de respostas**: **individual** (uma resposta completa por vez) e **por
  pergunta** (todas as respostas de uma pergunta lado a lado).
- 📥 **Exportação em CSV**, pronta para o Excel em português (separador `;` e acentuação correta).
- 📄 **Exportação em PDF**, com layout de impressão dedicado que mostra só o formulário e as respostas.

---

## 🔑 Autenticação com JWT

A autenticação foi construída do zero, com foco em segurança:

| Mecanismo | Como funciona |
| --- | --- |
| **Access token (JWT)** | Assinado com `HS256`, vale **15 minutos** e é enviado em um cookie `httpOnly`, inacessível ao JavaScript da página (proteção contra XSS). |
| **Refresh token** | Token aleatório de 512 bits com validade de **7 dias**. No banco fica guardado apenas o **hash SHA-256**, nunca o token em si. |
| **Rotação de tokens** | A cada renovação, um novo refresh token é emitido e o anterior deixa de valer. |
| **Renovação transparente** | Quando o access token expira, o front-end renova a sessão sozinho e repete a requisição. O usuário não percebe nada. |
| **Logout de verdade** | Cada usuário tem uma `sessionVersion`. No logout ela é incrementada, invalidando na hora qualquer token já emitido. |
| **Senhas** | Armazenadas com **bcrypt**. O login leva o mesmo tempo para usuários existentes e inexistentes, o que dificulta descobrir usernames cadastrados. |

---

## 🛠️ Tecnologias

### Back-end (`api/`)
| Ferramenta | Uso |
| --- | --- |
| **Node.js 24** + **TypeScript** | Runtime e tipagem estática em todo o código |
| **Express 5** | Servidor HTTP e roteamento da API REST |
| **Prisma ORM** | Modelagem do banco, contrato tipado e queries |
| **PostgreSQL 18** | Banco de dados relacional |
| **Zod** | Validação dos dados de entrada de cada rota |
| **jsonwebtoken** | Emissão e verificação dos tokens JWT |
| **bcrypt** | Hash das senhas |
| **cookie-parser** | Leitura dos cookies de sessão |
| **tsx** / **Prettier** | Hot reload em desenvolvimento e formatação do código |

### Front-end (`app/`)
| Ferramenta | Uso |
| --- | --- |
| **React 19** + **TypeScript** | Interface |
| **React Router 7** | Rotas públicas, de visitante e protegidas |
| **Vite** | Build e servidor de desenvolvimento, com proxy para a API |
| **CSS Modules** | Estilos isolados por componente, com tokens de design |
| **ESLint** | Padronização do código |

### Infraestrutura
- **Docker**: em produção, uma única imagem reúne PostgreSQL, API e front-end. Em desenvolvimento, o
  Docker Compose sobe só o banco.
- **GitHub Actions**: publica a imagem no GitHub Container Registry a cada push na `main`.

---

## 🏗️ Arquitetura

```
CatiForms/
├── api/                    # API REST
│   └── src/
│       ├── routes/         # Definição das rotas
│       ├── middlewares/    # Autenticação, validação, bloqueio de forms publicados, erros
│       ├── controllers/    # Camada HTTP (request → response)
│       ├── services/       # Regras de negócio e acesso ao banco
│       ├── schemas/        # Schemas Zod de validação
│       ├── errors/         # Erros padronizados da API
│       └── prisma/         # Contrato do banco de dados
├── app/                    # Front-end React
│   └── src/
│       ├── api/            # Cliente HTTP e chamadas à API
│       ├── auth/           # Contexto de sessão e guardas de rota
│       ├── pages/          # Telas da aplicação
│       ├── components/     # Componentes reutilizáveis
│       └── layouts/        # Layouts (autenticado, público, login)
├── deploy/                 # Compose de produção e entrypoint da imagem
├── Dockerfile              # Imagem única de produção
└── compose.yaml            # Banco de dados para desenvolvimento
```

O back-end segue uma arquitetura em camadas (**routes → middlewares → controllers → services**),
o que deixa a API modular e fácil de integrar a outros sistemas internos da empresa. No banco,
**formulários, perguntas, respostas e respostas por pergunta são entidades independentes e
relacionadas**.

### Principais rotas da API

| Método | Rota | Descrição | Auth |
| --- | --- | --- | :---: |
| `POST` | `/user` | Cadastro de usuário | |
| `POST` | `/auth/login` | Login | |
| `POST` | `/auth/refresh` | Renova a sessão | |
| `POST` | `/auth/logout` | Logout | ✅ |
| `GET` | `/forms` | Lista todos os formulários | ✅ |
| `POST` | `/forms` | Cria um formulário | ✅ |
| `GET` | `/forms/:id` | Detalhes de um formulário | ✅ |
| `POST` | `/forms/:id/questions` | Adiciona uma pergunta | ✅ |
| `GET` | `/forms/:id/responses` | Respostas de um formulário | ✅ |
| `GET` | `/f/:slug` | Formulário público para resposta | |
| `POST` | `/f/:slug/responses` | Envia uma resposta | |

---

## 🚀 Como executar (desenvolvimento)

### Pré-requisitos
- [Node.js 24](https://nodejs.org/)
- [Docker](https://www.docker.com/) com Docker Compose, usado só para o banco.

### Passo a passo

```bash
git clone https://github.com/jsantos43/CatiForms.git
cd CatiForms

# Banco de dados
docker compose up -d

# API
cd api
cp .env.example .env
npm install
npm run db:update   # cria as tabelas (repita quando o contrato mudar)
npm run dev
```

Em outro terminal, o front-end:

```bash
cd app
npm install
npm run dev
```

Pronto! Acesse **http://localhost:5173**.

| Serviço | Endereço |
| --- | --- |
| Front-end | http://localhost:5173 |
| API | http://localhost:3000 |
| PostgreSQL | `localhost:5432` (usuário, senha e banco: `catiforms`) |

### Variáveis de ambiente (`api/.env`)

| Variável | Descrição |
| --- | --- |
| `DATABASE_URL` | String de conexão do PostgreSQL |
| `PORT` | Porta da API (padrão `3000`, a mesma que o proxy do front-end usa) |
| `NODE_ENV` | `development` ou `production` |
| `JWT_SECRET` | Segredo usado para assinar os tokens. Use um valor longo e aleatório. |

---

## 📦 Deploy

A imagem `ghcr.io/jsantos43/catiforms` contém tudo: PostgreSQL, API e front-end. No servidor basta o
Docker e o arquivo [`deploy/compose.yaml`](deploy/compose.yaml):

```bash
mkdir catiforms && cd catiforms
# copie o deploy/compose.yaml para cá e ajuste a porta e o BASE_PATH
docker compose up -d
```

As tabelas são criadas e atualizadas sozinhas quando o container inicia. Se uma atualização for perder
dados, ela é recusada e o container não sobe: veja o motivo em `docker compose logs`.

O nginx do servidor só repassa as requisições para a porta publicada. O caminho é o mesmo do `BASE_PATH`
(com ele vazio, use `location /`), e o `proxy_pass` não leva barra no fim:

```nginx
location /catiforms {
    proxy_pass http://127.0.0.1:9000;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

O login funciona em HTTP e em HTTPS. Em HTTPS os cookies recebem a marca `Secure`, o que depende do
`X-Forwarded-Proto` acima. Prefira **HTTPS** em sites abertos na internet: em HTTP, senhas e cookies
passam pela rede sem criptografia.

| Tarefa | Comando |
| --- | --- |
| Atualizar | `docker compose pull && docker compose up -d` |
| Ver logs | `docker compose logs -f` |
| Backup com o site no ar | `docker compose exec -T catiforms pg_dump -U catiforms catiforms > backup.sql` |
| Migrar de servidor | `docker compose down`, copie a pasta inteira (com `sudo`, mantendo donos e permissões) e rode `docker compose up -d` no novo |

A pasta `data/` guarda o banco e o segredo do JWT, gerado na primeira execução. Não a copie com o
container ligado: a cópia do banco pode sair corrompida.

### Publicação da imagem

Cada push na `main` faz o GitHub Actions gerar e publicar uma imagem nova. O servidor não é alterado:
para atualizá-lo, rode o comando "Atualizar" da tabela acima.

---

## 👤 Autor

**João Pedro Tomaz dos Santos**, [@jsantos43](https://github.com/jsantos43)

Projeto desenvolvido para o **Banco de Talentos 2026 da CATI Jr.**

---

## 📄 Licença

Distribuído sob a licença MIT. Veja o arquivo [`LICENSE`](LICENSE) para mais detalhes.
