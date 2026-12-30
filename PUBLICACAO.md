# Publicação do DinFlow nas lojas

Regras conferidas em 29/12/2026 nas páginas oficiais. Confira de novo antes de enviar.

## Identidade

| Item | Valor |
| --- | --- |
| Nome | DinFlow |
| Identificador (Android e iPhone) | `br.com.dinflow.app` — não muda depois da primeira publicação |
| Versão | `pubspec.yaml` e `AppConfig.appVersion`; aumente o número após o `+` a cada envio |
| Ícone da loja | `store/icone-512.png` |
| Privacidade | https://dinflow.com.br/politica |
| Exclusão de conta | https://dinflow.com.br/excluir-conta |
| Suporte | suporte@dinflow.com.br |

## Instalador de teste

No GitHub: **Actions → Aplicativo → Run workflow**. O arquivo `dinflow-teste-android`
fica disponível por 14 dias. Ele usa uma chave de teste, que muda a cada geração:
desinstale o anterior antes de instalar o novo. As lojas não aceitam este arquivo.

## Versão das lojas

Sempre com `STORE_BUILD=true`, que esconde preços, planos, pagamento e o portal do
Stripe. O Google permite aplicativo só de uso, sem botão que leve a pagamento fora
da loja. A assinatura continua sendo feita no site.

### Chave de publicação (Android)

1. Com o Java 21 instalado, crie a chave **fora** desta pasta e guarde uma cópia segura:
   `keytool -genkey -v -keystore dinflow-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Crie `android/key.properties` (ignorado pelo Git):
   ```
   storeFile=C:/caminho/dinflow-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```
3. `flutter build appbundle --release --dart-define=STORE_BUILD=true`

Nunca envie a chave nem as senhas ao GitHub.

## Google Play

- Conta de desenvolvedor. Conta pessoal criada depois de 13/11/2023 precisa de teste
  fechado com 12 pessoas por 14 dias seguidos antes de publicar.
- Android 16 (API 36) como alvo mínimo.
- Declarar recursos financeiros e preencher a segurança dos dados.
- Informar o endereço de exclusão de conta e um login de teste para a análise.

## App Store

- Conta Apple Developer e um Mac ou serviço com Xcode 26 ou mais novo.
- Quem oferece entrada com Google deve oferecer uma opção equivalente: ligar
  "Entrar com a Apple" (`AppConfig.enabledOAuthProviders` + Supabase + permissão no Xcode).
- Risco: a regra 3.1.3(b) pede compra dentro do aplicativo para assinaturas vendidas
  fora. A exceção 3.1.3(f), de aplicativo gratuito que acompanha um serviço web, não cita
  finanças pessoais. No Brasil, link externo é aceito ao lado da compra da Apple.
- Login de teste para a análise.

## Antes de enviar

- [ ] Atualizar a política de privacidade: o texto atual descreve outro produto e diz
      que não há acesso às conversas do WhatsApp, o que não vale para o DinFlow de hoje.
- [ ] Testar no celular: entrar, duas etapas, lançamento, notificação, relatório, foto.
- [ ] Capturas de tela, descrição e imagem de destaque.
