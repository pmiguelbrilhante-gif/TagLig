# Taglig

Compartilhe um link, ou um arquivo, com outro celular **só encostando um no outro**. O Taglig usa NFC para entregar o endereço, e a pessoa que recebe **não precisa ter o app instalado**.

## Visão geral

O celular que compartilha passa a se comportar como uma **tag NFC** com o link gravado dentro. Quando outro celular encosta nele, o próprio sistema do aparelho lê a tag e abre o link, do mesmo jeito que faria com uma etiqueta NFC comum.

| | Quem compartilha | Quem recebe |
|---|---|---|
| Precisa do Taglig? | Sim | Não |
| Sistema | Android com NFC e suporte a HCE | Android ou iPhone com NFC |
| O que acontece | O app emula a tag com o link | O sistema lê a tag e abre o link ou mostra uma notificação |

Para compartilhar um **arquivo**, o app o envia ao **seu Google Drive** e gera o link automaticamente.

## Como usar

### Compartilhar um link

1. Ative o **NFC** nas configurações do celular.
2. Abra o Taglig e cole ou digite o link no campo **Link**. Se faltar o `https://`, o app acrescenta sozinho.
3. Toque em **Compartilhar por NFC**.
4. Com a **tela ligada e desbloqueada**, encoste a traseira do seu celular na traseira do outro. A antena NFC costuma ficar perto da câmera ou no centro do aparelho, e pode ser preciso mexer um pouco até conectar.
5. Para encerrar, toque em **Compartilhando... toque para parar**.

> O limite é de cerca de 250 caracteres por link.

### Compartilhar um arquivo

1. Toque em **Escolher arquivo (Google Drive)** e escolha o arquivo.
2. Confirme o aviso e, na primeira vez, entre com a sua conta Google.
3. Quando o envio terminar, o link aparece no campo e o compartilhamento por NFC começa sozinho.

> O arquivo fica no **seu** Drive e acessível a quem tiver o link. Para remover o acesso, apague o arquivo ou mude o compartilhamento dele no Drive.

### Compartilhar informações

Na seção **Compartilhar informações**, você também pode gerar links rápidos ou anotações sem sair do app:

- **Contato (WhatsApp):** abre sua agenda para escolher um contato pelo nome e gera um link `https://wa.me/...` (adicionando automaticamente o DDI `55` para números locais brasileiros sem código de país).
- **E-mail:** monta um link `mailto:...` com destinatário e assunto opcional.
- **Localização (Google Maps):** permite colar o link compartilhado do Google Maps direto no campo **Link**.
- **Anotação em imagem:** abre um editor de texto no próprio app, salva a nota como imagem `.png` e envia ao seu Google Drive para compartilhar por NFC.

### Menu lateral

O ícone de três tracinhos abre as configurações: tema **claro** ou **escuro**, idioma (**Português**, **English** e **Español**), conta Google e a seção **Sobre**, com a [Política de Privacidade](PRIVACY_POLICY.md), os [Termos de Uso](TERMS_OF_USE.md) e a versão do app.

### O que a outra pessoa vê

- **Android:** o link abre no navegador (ou no app associado, como o do Google Drive). Em alguns aparelhos aparece uma notificação para tocar, ou uma pergunta de qual aplicativo usar, dependendo do fabricante, da configuração de NFC e do bloqueio de tela.
- **iPhone:** aparece sempre uma notificação de leitura de tag, e é preciso tocar nela para abrir o link. É uma regra de segurança do iOS e nenhum app consegue contornar.

> O celular que recebe precisa estar com a **tela ligada e desbloqueada**. Com a tela travada, o Android e o iOS mostram no máximo uma notificação.

## Requisitos

**Para compartilhar:**

- Celular **Android** com NFC e suporte a emulação de cartão (HCE).
- NFC ligado.
- Para enviar arquivos: internet e uma conta Google.

iPhone não pode compartilhar, porque o iOS não permite que apps emulem tags NFC dessa forma. iPhone pode apenas receber, pelo sistema.

## Privacidade e termos de uso

O Taglig não tem servidores próprios, não exige cadastro, não mostra anúncios e não usa ferramentas de análise. Os documentos completos estão em português, inglês e espanhol:

- [Política de Privacidade](PRIVACY_POLICY.md)
- [Termos de Uso](TERMS_OF_USE.md)

Os mesmos textos estão dentro do app, em **menu lateral → Sobre**.

## Estrutura do projeto

```
Taglig/
  lib/
    main.dart                      Interface, menu lateral e temas
    configuracoes.dart             Tema, idioma e textos traduzidos
    drive_service.dart             Login Google e envio ao Drive
    google_config.dart             ID do cliente OAuth
    pagina_legal.dart              Tela da política e dos termos
    textos_legais.dart             Textos da política e dos termos
    info_app.dart                  Nome do desenvolvedor
  android/app/src/main/
    AndroidManifest.xml            Permissões e registro do serviço HCE
    kotlin/com/example/nfc_share/
        MainActivity.kt            Ponte Flutter nativo e serviço preferido
        NdefHceService.kt          Emulação da tag NDEF Type 4
    res/
        xml/apduservice.xml        Declaração do AID do serviço
        values/strings.xml         Textos do serviço NFC
  assets/icon/                     Imagem do ícone do app
  PRIVACY_POLICY.md                Política de Privacidade
  TERMS_OF_USE.md                  Termos de Uso
  pubspec.yaml                     Versão, dependências e ícone
  README.md
```
