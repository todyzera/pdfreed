# PDFReader (iPad 4 / iOS 10.3.4, offline)

Leitor PDF offline para iPad 4 (iOS 10.3.4, 32-bit armv7).
- Sem login, sem rede, sem iCloud.
- Lê PDFs da pasta Documents do app.
- Transferência PC -> iPad por USB (iTunes/3uTools File Sharing).
- Anotações: caneta, marca-texto, borracha, desfazer, limpar.
- **Palm rejection**: modo "Só caneta: ON" aceita só stylus (Apple Pencil/canetas compatíveis) e ignora palma/dedo.

## Colocar PDFs
1. Conecte o iPad no PC.
2. 3uTools > Arquivos / File Sharing (ou iTunes > Compartilhamento de Arquivos) > PDFReader.
3. Arraste PDFs para Documents.
4. Abra o app e toque no PDF.

## Anotações
- Barra inferior no PDF: `Só caneta`, `Caneta`, `Marca-texto`, `Borracha`, `Desfazer`, `Limpar`.
- `Só caneta: ON` = palm rejection (ignora toque de dedo/palma; aceita stylus). `OFF` = aceita dedo.
- Anotações salvas localmente por PDF em `.annotations/`.

## Limites
- Viewer usa UIWebView (compatível iOS 10). Renderização boa para leitura; zoom/scroll nativos.
- Anotações ficam sobre a visão do documento (camada local). Não alteram o PDF original.
- iPad 4 não suporta Apple Pencil; palm rejection funciona com stylus que o iOS 10 reconheça como `UITouchTypeStylus`. Se sua caneta touch reporta como dedo, use "Só caneta: OFF" e apoie com cuidado / use luva anti-toque.

## Build (Mac/Xcode ou GitHub Actions)
- Deployment target: iOS 10.0
- Architectures: armv7 + arm64

### GitHub Actions (Windows)
1. Suba esta pasta para um repo GitHub.
2. Actions > Build IPA > Run workflow.
3. Baixe artifact `PDFReader-unsigned-ipa`.

### Instalação (3uTools/Sideloadly)
1. 3uTools > Apps > Import & Install > selecione IPA.
2. Se pedir assinatura, use Apple ID (Sideloadly pode assinar automaticamente).
3. iPad: Ajustes > Geral > Gerenciamento de Dispositivo > Confiar.
4. Apple ID grátis: certificado expira ~7 dias (reinstalar/ressinar).

## Nota 32-bit
iPad 4 = armv7. IPA precisa conter armv7. Apps 64-bit only não instalam.
