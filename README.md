# PepPlaybook - pagamento + login + leitor protegido

Fluxo: landing -> "Get access" -> Stripe Checkout ($17) -> pagou -> pagina de
sucesso -> cria conta (email + senha) -> login -> leitor liberado.
Sem pagar/logar, /reader manda para /login.

## PASSO A PASSO

### 1. Supabase - criar a tabela
- Supabase -> seu projeto -> SQL Editor -> New query.
- Cole o conteudo de `supabase.sql` -> Run.
(Se a tabela ja existir de uma tentativa anterior, pode rodar de novo sem
problema: o comando ignora se ja existe.)

### 2. GitHub - subir o projeto
- Repositorio novo, vazio.
- Abra a pasta descompactada e arraste TODO o conteudo de dentro dela
  (app, content, public, package.json, etc.) direto para o GitHub -
  nao arraste uma pasta "por fora".
- Commit.

### 3. Vercel - importar e configurar
- Add New -> Project -> importe o repositorio.
- Antes de Deploy, va em Environment Variables e adicione as 7:

  STRIPE_SECRET_KEY             = sua secret/restricted key do Stripe
  STRIPE_PRICE_ID                = price_1ToB30C04zyKYg7p5F5Dd909
  STRIPE_WEBHOOK_SECRET           = (preencha no passo 4)
  NEXT_PUBLIC_SUPABASE_URL       = https://iyiudzfczagmctlmpvjm.supabase.co
  NEXT_PUBLIC_SUPABASE_ANON_KEY  = sua anon public do Supabase
  SUPABASE_SERVICE_ROLE_KEY      = sua service_role do Supabase
  NEXT_PUBLIC_SITE_URL            = https://SEU-PROJETO.vercel.app

  Cuidado ao colar: nao pode sobrar espaco ou quebra de linha no fim do
  valor. Cole e confira se o campo termina exatamente no ultimo caractere.

- Deploy. Anote a URL final.

### 4. Stripe - registrar o webhook
- Stripe -> Developers -> Webhooks -> Add endpoint.
- URL: https://SEU-PROJETO.vercel.app/api/webhook
- Evento: checkout.session.completed
- Copie o "Signing secret" (whsec_...) -> Vercel -> Environment Variables ->
  STRIPE_WEBHOOK_SECRET -> cole -> Redeploy.

### 5. Testar
- Abra o site -> Get access -> paga -> /success -> Create my account ->
  define senha -> abre o leitor.
- Sem pagar, abrir /reader direto manda para /login (nao entra).

## Por que nao vai mais quebrar o site inteiro
O middleware (peca que checava a sessao) agora tem blindagem: se qualquer
chave do Supabase estiver ausente ou malformada, ele apenas deixa passar
em vez de derrubar o site com erro 500. A rota /reader tambem confere a
sessao por conta propria, com o mesmo tipo de protecao. Ou seja: o pior
cenario agora e o reader nao proteger direito, nunca o site inteiro cair.

## Seguranca
Chaves secretas (Stripe secret, Supabase service_role) ficam SO nas
Environment Variables da Vercel, nunca no GitHub. Como foram digitadas no
chat, o ideal e gerar novas (rotacionar) no Stripe e no Supabase antes do
lancamento real.
