# TagCash

Compartilhe um link com outro celular **só encostando um no outro**. O TagCash usa NFC para entregar o endereço, e a pessoa que recebe **não precisa ter o app instalado**.

## Visão geral

O celular que compartilha passa a se comportar como uma **tag NFC** com o link gravado dentro. Quando outro celular encosta nele, o próprio sistema do aparelho lê a tag e abre o link, do mesmo jeito que faria com uma etiqueta NFC comum.

| | Quem compartilha | Quem recebe |
|---|---|---|
| Precisa do TagCash? | Sim | Não |
| Sistema | Android com NFC e suporte a HCE | Android ou iPhone com NFC |
| O que acontece | O app emula a tag com o link | O sistema lê a tag e abre o link ou mostra uma notificação |

O app envia **links**. Para compartilhar um arquivo, suba-o num serviço de nuvem (Google Drive, por exemplo) e compartilhe o link dele.

## Como usar

### Compartilhar um link

1. Ative o **NFC** nas configurações do celular.
2. Abra o TagCash e cole ou digite o link no campo **Link**. Se faltar o `https://`, o app acrescenta sozinho.
3. Toque em **Compartilhar por NFC**.
4. Com a **tela ligada e desbloqueada**, encoste a traseira do seu celular na traseira do outro. A antena NFC costuma ficar perto da câmera ou no centro do aparelho, e pode ser preciso mexer um pouco até conectar.
5. Para encerrar, toque em **Compartilhando... toque para parar**.

> O limite é de cerca de 250 caracteres por link.


### O que a outra pessoa vê

- **Android:** o link abre no navegador (ou no app associado, como o do Google Drive). Em alguns aparelhos aparece uma notificação para tocar, ou uma pergunta de qual aplicativo usar, dependendo do fabricante, da configuração de NFC e do bloqueio de tela.
- **iPhone:** aparece sempre uma notificação de leitura de tag, e é preciso tocar nela para abrir o link. É uma regra de segurança do iOS e nenhum app consegue contornar.

> O celular que recebe precisa estar com a **tela ligada e desbloqueada**. Com a tela travada, o Android e o iOS mostram no máximo uma notificação.

## Requisitos

**Para compartilhar:**

- Celular **Android** com NFC e suporte a emulação de cartão (HCE).
- NFC ligado.

iPhone não pode compartilhar, porque o iOS não permite que apps emulem tags NFC dessa forma. iPhone pode apenas receber, pelo sistema.


## Estrutura do projeto

```
TagCash/
  lib/
    main.dart                      Interface com o Flutter
  android/app/src/main/
    AndroidManifest.xml            Permissões e registro do serviço HCE
    kotlin/com/example/nfc_share/
        MainActivity.kt            Ponte Flutter nativo e serviço preferido
        NdefHceService.kt          Emulação da tag NDEF Type 4
    res/
        xml/apduservice.xml        Declaração do AID do serviço
        values/strings.xml         Textos do serviço NFC
  assets/icon/                     Imagem do ícone do app
  pubspec.yaml                     Dependências e configuração do ícone
  README.md
```