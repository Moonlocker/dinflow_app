# DinFlow App

Aplicativo mobile do **DinFlow** — controle financeiro pessoal com integração
WhatsApp, assinaturas e conteúdo educacional.

Mesmo backend do webapp: **Supabase** (Postgres + Auth + Storage + Realtime +
Edge Functions). O app fala direto com o Supabase (PostgREST/RPC) e invoca as
Edge Functions via `supabase.functions.invoke`.

## Stack

| Camada | Tecnologia |
| --- | --- |
| UI | Flutter (Material 3) + `provider` |
| Backend | Supabase (Postgres/RLS/Auth/Storage/Realtime/Edge Functions) |
| Gráficos | `fl_chart` |
| Relatórios | `pdf` + `excel` + `share_plus` + `path_provider` |
| Mídia | `image_picker` |
| 2FA | `otp` + `qr_flutter` |
| Links | `url_launcher` |

## Como rodar

```bash
flutter pub get
flutter run
# build de produção
flutter build apk --release
```

Configuração opcional por `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<projeto>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key> \
  --dart-define=WEB_APP_URL=https://dinflow.com.br
```

## Funcionalidades implementadas

- **Auth**: login, cadastro, recuperação de senha, alterar senha, login social
  (Google/Apple via OAuth + deep link), 2FA (TOTP).
- **Navegação configurável**: respeita `page_visibility_settings` (páginas
  ocultas/ordem) definida pelo superadmin, com Realtime.
- **Dashboard**: resumo do mês, comparação, filtro por autor, transações e
  metas recentes, contas do mês, ações rápidas e gráficos por categoria.
- **Transações**: CRUD, parcelamento, busca, filtros (tipo/categoria/autor/
  período) e paginação.
- **Relatórios**: períodos, resumo, insights, saúde financeira, gráficos
  (barras, saldo acumulado, categorias), comparação mensal e exportação
  **PDF/Excel**.
- **Metas**: CRUD, orçamento por categoria (cálculo automático), adicionar valor
  e filtros.
- **Contas fixas**: CRUD, pagar/desfazer, lançamento em transações e navegação
  por mês.
- **Educação**: listagem, abertura de link e registro de cliques.
- **Notificações**: sino com badge, lista, detalhe e marcar como lida.
- **Assistente (Chat IA)**: parser local de lançamentos em português.
- **Assinatura**: planos, ciclo Mensal/Anual, checkout/portal/cancelamento
  (Stripe) e histórico de pagamentos.
- **Configurações**: perfil (nome/país/WhatsApp/avatar), categorias,
  preferências, números WhatsApp extras, segurança (2FA + zona de perigo),
  afiliação ("Indique e Ganhe"), WhatsApp oficial e assinatura.
- **Afiliação**: código/link, estatísticas, indicações e saque via PIX.
- **Modo demonstração**: tela com dados fictícios acessível pelo login.
- **Realtime**: transações, metas, categorias, contas, pagamentos,
  notificações, educação e visibilidade de páginas.
- **Administração**: só no site; o aplicativo abre `/superadmin` no navegador.

## Publicação

Identidade, instalador de teste, chave e regras das lojas: [PUBLICACAO.md](PUBLICACAO.md).

## Configuração externa necessária

1. **Supabase Auth → URL Configuration**:
   - Adicionar `io.dinflow.app://login-callback` em *Redirect URLs*.
   - Habilitar os provedores **Google** e **Apple**.
2. Bucket `avatars` já existe no webapp.

## Pendências / próximos passos

Itens menores ainda não implementados (ou implementados de forma simplificada):

- [ ] **Modo demo "app completo"**: hoje é uma tela de preview self-contained.
      Avaliar reutilizar todo o shell com um `DemoProvider` (dados fictícios)
      interceptando os providers, como no webapp.
- [ ] **Abas de método de pagamento** (Cartão/PIX) na tela de assinatura — no
      webapp é apenas informativo; o checkout é Stripe.
- [ ] **Leitor interno de conteúdo educacional** — hoje abre o link externo
      (mesmo comportamento do webapp).
- [ ] **Analytics de páginas públicas** (Pixel/GTM) — não se aplica ao app
      autenticado; sem instrumentação.
- [ ] **Instalação PWA / landing page** — itens inerentemente web.
