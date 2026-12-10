# PetClub 🐾

Comunidade moderna para pessoas apaixonadas por animais. O projeto usa React + Vite no frontend e Supabase para autenticação e persistência de dados.

## Funcionalidades

- Landing page responsiva e navegação por Início, Membros, Pets e Comunidade.
- Cadastro e login com e-mail e senha (Supabase Auth).
- Perfis de membros e cadastro de pets.
- Feed comunitário com publicações, fotos por URL e curtidas na interface.
- Banco PostgreSQL com políticas Row Level Security (RLS).
- Conteúdo de demonstração para explorar a interface antes de conectar o backend.

## Tecnologias

- React 18 + Vite
- Supabase Auth + PostgreSQL + Storage
- Lucide React
- CSS responsivo

## Rodar localmente

Requer Node.js 18 ou superior.

```bash
npm install
cp .env.example .env
npm run dev
```

Abra o endereço local informado pelo Vite.

## Ativar autenticação e banco de dados

1. Crie um projeto em [Supabase](https://supabase.com/).
2. Em Project Settings → API, copie a Project URL e a chave **anon/public**.
3. Preencha `.env` com `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY`.
4. No Supabase, abra SQL Editor e execute todo o arquivo `supabase/schema.sql`.
5. Em Authentication → URL Configuration, adicione o endereço local e o domínio de produção às URLs permitidas.
6. Reinicie o servidor Vite.

> Nunca coloque a chave `service_role` no frontend. A chave anon/public é destinada ao cliente e as políticas RLS deste projeto controlam o acesso.

## Publicar

O projeto pode ser publicado no Vercel, Netlify ou GitHub Pages com build command `npm run build` e diretório de saída `dist`. Configure as duas variáveis Vite do Supabase no painel de hospedagem.

## Observações importantes

- Sem as variáveis do Supabase, a interface abre em modo demonstração. O login/cadastro real só funciona após a configuração do backend.
- Os cards de membros e pets iniciais são dados demonstrativos; os dados reais vêm do Supabase quando as telas forem conectadas à consulta do banco.
- Para produção, configure confirmação de e-mail, política de privacidade, moderação de conteúdo e limites de upload. Faça upload de imagens para o bucket `petclub-media` em vez de depender de URLs externas.
- Este repositório fornece a base da aplicação; não inclui um projeto Supabase provisionado nem credenciais.

## Estrutura

```text
.
├── index.html
├── package.json
├── vite.config.js
├── .env.example
├── src/
│   ├── App.jsx
│   ├── main.jsx
│   ├── styles.css
│   └── lib/supabase.js
└── supabase/schema.sql
```
