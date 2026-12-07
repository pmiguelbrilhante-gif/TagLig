class SecaoLegal {
  const SecaoLegal(this.titulo, this.corpo);

  final String titulo;
  final String corpo;
}

class DocumentoLegal {
  const DocumentoLegal({
    required this.titulo,
    required this.atualizado,
    required this.secoes,
  });

  final String titulo;
  final String atualizado;
  final List<SecaoLegal> secoes;
}

class TextosLegais {
  static DocumentoLegal privacidade(String idioma) =>
      _privacidade[idioma] ?? _privacidade['en']!;

  static DocumentoLegal termos(String idioma) =>
      _termos[idioma] ?? _termos['en']!;

  static const Map<String, DocumentoLegal> _privacidade = {
    'pt':
    DocumentoLegal(
      titulo: 'Política de Privacidade',
      atualizado: 'Última atualização: 07/12/2026',
      secoes: [
        SecaoLegal('1. Sobre esta política', 'Esta política explica como o Taglig trata informações. O Taglig compartilha links entre celulares por NFC (incluindo links gerados a partir de contatos, e-mail ou localização) e, se você quiser, envia arquivos ou anotações convertidas em imagem para o seu próprio Google Drive para gerar um link. O desenvolvedor é Paulo Miguel.'),
        SecaoLegal('2. O que o Taglig não faz', 'O Taglig não tem servidores próprios, não exige cadastro, não exibe anúncios e não usa ferramentas de análise ou rastreamento. O desenvolvedor não recebe nem armazena os seus dados.'),
        SecaoLegal('3. Informações usadas no seu aparelho', '• Link digitado ou gerado: fica apenas na memória do app enquanto você compartilha e deixa de ser entregue quando você para o compartilhamento ou fecha o app. Ele não é gravado em armazenamento permanente.\n• Contatos selecionados: quando você escolhe compartilhar um contato, o app lê apenas o número do contato escolhido para montar o link de WhatsApp ou ligação no seu aparelho, sem enviar sua agenda a lugar nenhum.\n• Anotações em imagem: quando você cria uma anotação, ela é convertida em imagem PNG e salva localmente na pasta do app antes de ser enviada ao seu Google Drive.\n• Preferências: o tema e o idioma escolhidos são guardados somente no seu aparelho.\n• NFC: enquanto o compartilhamento está ativo, qualquer aparelho que encostar no seu pode ler o link. Compartilhe apenas links que você quer que a outra pessoa receba.'),
        SecaoLegal('4. Login com Google e Google Drive', 'Essas funções só são usadas quando você toca em Escolher arquivo ou envia uma anotação em imagem. Ao entrar com a sua conta Google, o app recebe da Google o seu e-mail, mostrado no menu, e um token de acesso temporário. O app pede apenas permissão para acessar os arquivos que ele mesmo cria no seu Drive (escopo drive.file) e não enxerga o restante do seu Drive.\n\nO arquivo que você escolher é enviado diretamente do seu aparelho para a Google, sem passar por servidor do desenvolvedor. O app define o arquivo como visível para qualquer pessoa que tiver o link, e você confirma isso antes de cada envio. Você pode remover esse acesso a qualquer momento no próprio Google Drive.\n\nOs arquivos enviados ficam numa pasta chamada Taglig, na raiz do seu Drive, e o app lê o conteúdo dessa pasta para mostrar o seu histórico de arquivos. Depois do primeiro login, o app tenta manter a sua conta conectada neste aparelho, para você não precisar entrar de novo a cada uso.\n\nO app não guarda o seu e-mail nem o token em arquivos próprios. Para encerrar a sessão, toque em Sair no menu. Para revogar a permissão do app, acesse myaccount.google.com/permissions.\n\nO uso e a transferência, para qualquer outro aplicativo, das informações recebidas das APIs do Google pelo Taglig seguem a Política de Dados do Usuário dos Serviços de API do Google, incluindo os requisitos de Uso Limitado.'),
        SecaoLegal('5. Compartilhamento com terceiros', 'O Taglig não vende nem compartilha informações com terceiros. Os únicos serviços envolvidos são os da Google (login e Google Drive), que seguem a política de privacidade da Google. Quem abrir o link verá o arquivo conforme as permissões definidas no Drive.'),
        SecaoLegal('6. Permissões do aplicativo', '• NFC: para entregar o link ao outro celular.\n• Internet: para entrar com a conta Google e enviar o arquivo ao Drive.\n• Contatos: solicitada apenas quando você escolhe compartilhar um contato da agenda como link de WhatsApp ou ligação.\n\nO app não acessa a sua localização via GPS, câmera nem microfone.'),
        SecaoLegal('7. Seus direitos e como apagar seus dados', 'Como o desenvolvedor não guarda os seus dados, não existe cadastro para excluir. Para apagar o que existe no seu aparelho, pare o compartilhamento, toque em Sair no menu e limpe os dados do app nas configurações do Android. Para apagar arquivos enviados, remova-os do seu Google Drive.\n\nSe você está no Brasil, os seus direitos previstos na Lei Geral de Proteção de Dados (LGPD) continuam valendo, e você pode falar com o desenvolvedor pelo contato abaixo.'),
        SecaoLegal('8. Crianças', 'O Taglig não é direcionado a crianças e não coleta intencionalmente informações de menores.'),
        SecaoLegal('9. Mudanças nesta política', 'Esta política pode ser atualizada. A data da última atualização aparece no topo, e a versão em vigor é a que está no app e no repositório do projeto.'),
        SecaoLegal('10. Contato', 'Desenvolvedor: Paulo Miguel\nDúvidas ou pedidos: pmiguelbrilhante@gmail.com'),
      ],
    ),
    'en':
    DocumentoLegal(
      titulo: 'Privacy Policy',
      atualizado: 'Last updated: December 7, 2026',
      secoes: [
        SecaoLegal('1. About this policy', 'This policy explains how Taglig handles information. Taglig shares links between phones over NFC (including links generated from contacts, email or location) and, if you choose, uploads files or notes converted to images to your own Google Drive to create a link. The developer is Paulo Miguel.'),
        SecaoLegal('2. What Taglig does not do', 'Taglig has no servers of its own, does not require registration, shows no ads, and uses no analytics or tracking tools. The developer does not receive or store your data.'),
        SecaoLegal('3. Information used on your device', '• Typed or generated link: kept only in the app\'s memory while you share, and no longer delivered once you stop sharing or close the app. It is not saved to permanent storage.\n• Selected contacts: when you choose to share a contact, the app reads only the chosen contact\'s phone number to build a WhatsApp or call link on your device, without sending your contacts anywhere.\n• Image notes: when you create a note, it is converted into a PNG image and saved locally in the app\'s folder before being uploaded to your Google Drive.\n• Preferences: the theme and language you choose are stored only on your device.\n• NFC: while sharing is active, any device that touches yours can read the link. Share only links you want the other person to receive.'),
        SecaoLegal('4. Google sign-in and Google Drive', 'These features are used only when you tap Choose file or upload an image note. When you sign in with your Google account, the app receives your email from Google, shown in the menu, and a temporary access token. The app only asks for permission to access files it creates itself in your Drive (the drive.file scope) and cannot see the rest of your Drive.\n\nThe file you choose is sent directly from your device to Google, without passing through any server of the developer. The app sets the file to be visible to anyone with the link, and you confirm this before every upload. You can remove this access at any time in Google Drive itself.\n\nUploaded files are kept in a folder called Taglig at the root of your Drive, and the app reads that folder to show your file history. After the first sign-in, the app tries to keep your account connected on this device so you do not have to sign in again each time.\n\nThe app does not keep your email or the token in its own files. To end the session, tap Sign out in the menu. To revoke the app\'s permission, visit myaccount.google.com/permissions.\n\nTaglig\'s use and transfer to any other app of information received from Google APIs adheres to the Google API Services User Data Policy, including the Limited Use requirements.'),
        SecaoLegal('5. Sharing with third parties', 'Taglig does not sell or share information with third parties. The only services involved are Google\'s (sign-in and Google Drive), which follow Google\'s privacy policy. Anyone who opens the link will see the file according to the permissions set in Drive.'),
        SecaoLegal('6. App permissions', '• NFC: to deliver the link to the other phone.\n• Internet: to sign in with your Google account and upload the file to Drive.\n• Contacts: requested only when you choose to share a contact from your address book as a WhatsApp or call link.\n\nThe app does not access your GPS location, camera or microphone.'),
        SecaoLegal('7. Your rights and how to delete your data', 'Since the developer does not keep your data, there is no account to delete. To erase what exists on your device, stop sharing, tap Sign out in the menu, and clear the app\'s data in Android settings. To delete uploaded files, remove them from your Google Drive.\n\nIf you are in Brazil, your rights under the General Data Protection Law (LGPD) remain in force, and you can contact the developer using the details below.'),
        SecaoLegal('8. Children', 'Taglig is not directed at children and does not knowingly collect information from minors.'),
        SecaoLegal('9. Changes to this policy', 'This policy may be updated. The date of the last update appears at the top, and the version in force is the one in the app and in the project repository.'),
        SecaoLegal('10. Contact', 'Developer: Paulo Miguel\nQuestions or requests: pmiguelbrilhante@gmail.com'),
      ],
    ),
    'es':
    DocumentoLegal(
      titulo: 'Política de Privacidad',
      atualizado: 'Última actualización: 07/12/2026',
      secoes: [
        SecaoLegal('1. Sobre esta política', 'Esta política explica cómo Taglig trata la información. Taglig comparte enlaces entre teléfonos por NFC (incluidos enlaces generados a partir de contactos, correo o ubicación) y, si lo deseas, sube archivos o notas convertidas en imagen a tu propio Google Drive para generar un enlace. El desarrollador es Paulo Miguel.'),
        SecaoLegal('2. Lo que Taglig no hace', 'Taglig no tiene servidores propios, no exige registro, no muestra anuncios y no usa herramientas de análisis ni de seguimiento. El desarrollador no recibe ni almacena tus datos.'),
        SecaoLegal('3. Información usada en tu dispositivo', '• Enlace escrito o generado: se mantiene solo en la memoria de la app mientras compartes y deja de entregarse cuando detienes el uso compartido o cierras la app. No se guarda en almacenamiento permanente.\n• Contactos seleccionados: cuando eliges compartir un contacto, la app lee solo el número del contacto elegido para crear el enlace de WhatsApp o llamada en tu dispositivo, sin enviar tu agenda a ningún sitio.\n• Notas en imagen: cuando creas una nota, se convierte en una imagen PNG y se guarda localmente en la carpeta de la app antes de subirse a tu Google Drive.\n• Preferencias: el tema y el idioma elegidos se guardan solo en tu dispositivo.\n• NFC: mientras el uso compartido está activo, cualquier dispositivo que toque el tuyo puede leer el enlace. Comparte solo enlaces que quieras que la otra persona reciba.'),
        SecaoLegal('4. Inicio de sesión con Google y Google Drive', 'Estas funciones se usan solo cuando tocas Elegir archivo o subes una nota en imagen. Al iniciar sesión con tu cuenta de Google, la app recibe de Google tu correo electrónico, que se muestra en el menú, y un token de acceso temporal. La app solo pide permiso para acceder a los archivos que ella misma crea en tu Drive (ámbito drive.file) y no ve el resto de tu Drive.\n\nEl archivo que elijas se envía directamente desde tu dispositivo a Google, sin pasar por ningún servidor del desarrollador. La app establece que el archivo sea visible para cualquier persona con el enlace, y lo confirmas antes de cada envío. Puedes quitar ese acceso en cualquier momento en el propio Google Drive.\n\nLos archivos subidos se guardan en una carpeta llamada Taglig en la raíz de tu Drive, y la app lee esa carpeta para mostrar tu historial de archivos. Después del primer inicio de sesión, la app intenta mantener tu cuenta conectada en este dispositivo para que no tengas que iniciar sesión cada vez.\n\nLa app no guarda tu correo ni el token en archivos propios. Para cerrar la sesión, toca Cerrar sesión en el menú. Para revocar el permiso de la app, visita myaccount.google.com/permissions.\n\nEl uso y la transferencia a cualquier otra app de la información recibida de las API de Google por Taglig cumplen la Política de Datos de Usuario de los Servicios de API de Google, incluidos los requisitos de Uso Limitado.'),
        SecaoLegal('5. Compartir con terceros', 'Taglig no vende ni comparte información con terceros. Los únicos servicios involucrados son los de Google (inicio de sesión y Google Drive), que siguen la política de privacidad de Google. Quien abra el enlace verá el archivo según los permisos definidos en Drive.'),
        SecaoLegal('6. Permisos de la aplicación', '• NFC: para entregar el enlace al otro teléfono.\n• Internet: para iniciar sesión con tu cuenta de Google y subir el archivo a Drive.\n• Contactos: se solicita solo cuando eliges compartir un contacto de tu agenda como enlace de WhatsApp o llamada.\n\nLa app no accede a tu ubicación GPS, cámara ni micrófono.'),
        SecaoLegal('7. Tus derechos y cómo borrar tus datos', 'Como el desarrollador no guarda tus datos, no existe una cuenta que eliminar. Para borrar lo que hay en tu dispositivo, detén el uso compartido, toca Cerrar sesión en el menú y borra los datos de la app en los ajustes de Android. Para borrar los archivos subidos, elimínalos de tu Google Drive.\n\nSi estás en Brasil, tus derechos de la Ley General de Protección de Datos (LGPD) siguen vigentes y puedes contactar al desarrollador con los datos de abajo.'),
        SecaoLegal('8. Niños', 'Taglig no está dirigido a niños y no recopila intencionalmente información de menores.'),
        SecaoLegal('9. Cambios en esta política', 'Esta política puede actualizarse. La fecha de la última actualización aparece arriba, y la versión vigente es la que está en la app y en el repositorio del proyecto.'),
        SecaoLegal('10. Contacto', 'Desarrollador: Paulo Miguel\nDudas o solicitudes: pmiguelbrilhante@gmail.com'),
      ],
    ),
  };

  static const Map<String, DocumentoLegal> _termos = {
    'pt':
    DocumentoLegal(
      titulo: 'Termos de Uso',
      atualizado: 'Última atualização: 07/12/2026',
      secoes: [
        SecaoLegal('1. Aceitação', 'Ao usar o Taglig, você concorda com estes termos. Se não concordar, não use o app.'),
        SecaoLegal('2. O serviço', 'O Taglig é uma ferramenta gratuita para compartilhar links por NFC (incluindo links de contato, e-mail ou localização) e, opcionalmente, enviar arquivos ou anotações em imagem ao seu Google Drive para gerar um link. O app está em desenvolvimento e pode mudar ou deixar de existir.'),
        SecaoLegal('3. Uso permitido', 'Você pode usar o app para fins pessoais e lícitos. É proibido usar o Taglig para compartilhar conteúdo ilegal, que viole direitos de terceiros (como direitos autorais), que contenha vírus ou golpes, ou para assediar, enganar ou prejudicar outras pessoas. Você é o único responsável pelos links e arquivos que compartilha.'),
        SecaoLegal('4. Google Drive e a sua conta', 'O envio de arquivos depende do Google Drive e da sua conta Google, sujeitos aos termos e às políticas da Google. O arquivo fica no seu Drive, usa o seu espaço de armazenamento e fica acessível a qualquer pessoa que tiver o link até você remover o acesso. O desenvolvedor não tem acesso aos seus arquivos nem controle sobre eles.'),
        SecaoLegal('5. Compatibilidade e comportamento dos aparelhos', 'O Taglig depende de NFC e de emulação de cartão (HCE) no celular que compartilha. O comportamento do celular que recebe varia conforme o fabricante, o sistema e as configurações: ele pode abrir o link direto, mostrar uma notificação, pedir para escolher um aplicativo ou acionar outro recurso de NFC, como uma carteira digital. O desenvolvedor não controla esses comportamentos.'),
        SecaoLegal('6. Sem garantias', 'O app é oferecido como está, sem garantia de funcionamento contínuo, de compatibilidade com todos os aparelhos ou de ausência de erros.'),
        SecaoLegal('7. Limitação de responsabilidade', 'Dentro dos limites da lei, o desenvolvedor não se responsabiliza por danos decorrentes do uso do app, incluindo perda de dados, acesso de terceiros a arquivos ou links que você tenha compartilhado, ou indisponibilidade de serviços da Google.'),
        SecaoLegal('8. Propriedade intelectual', 'O nome Taglig, o ícone e o código pertencem ao desenvolvedor. O uso do código segue a licença indicada no repositório do projeto, quando houver.'),
        SecaoLegal('9. Mudanças nos termos', 'Estes termos podem ser atualizados. Continuar usando o app depois da mudança significa que você concorda com a nova versão.'),
        SecaoLegal('10. Lei aplicável', 'Estes termos são regidos pelas leis do Brasil.'),
        SecaoLegal('11. Contato', 'Desenvolvedor: Paulo Miguel\nDúvidas ou pedidos: pmiguelbrilhante@gmail.com'),
      ],
    ),
    'en':
    DocumentoLegal(
      titulo: 'Terms of Use',
      atualizado: 'Last updated: December 7, 2026',
      secoes: [
        SecaoLegal('1. Acceptance', 'By using Taglig, you agree to these terms. If you do not agree, do not use the app.'),
        SecaoLegal('2. The service', 'Taglig is a free tool for sharing links over NFC (including contact, email or location links) and, optionally, uploading files or image notes to your Google Drive to create a link. The app is under development and may change or cease to exist.'),
        SecaoLegal('3. Permitted use', 'You may use the app for personal, lawful purposes. You must not use Taglig to share illegal content, content that infringes the rights of others (such as copyright), content containing viruses or scams, or to harass, deceive or harm other people. You are solely responsible for the links and files you share.'),
        SecaoLegal('4. Google Drive and your account', 'File uploads depend on Google Drive and your Google account, which are subject to Google\'s terms and policies. The file stays in your Drive, uses your storage space, and is accessible to anyone with the link until you remove access. The developer has no access to your files and no control over them.'),
        SecaoLegal('5. Device compatibility and behavior', 'Taglig depends on NFC and card emulation (HCE) on the sharing phone. The behavior of the receiving phone varies by manufacturer, system and settings: it may open the link directly, show a notification, ask you to choose an app, or trigger another NFC feature, such as a digital wallet. The developer does not control these behaviors.'),
        SecaoLegal('6. No warranties', 'The app is provided as is, with no guarantee of continuous operation, compatibility with all devices, or freedom from errors.'),
        SecaoLegal('7. Limitation of liability', 'Within the limits of the law, the developer is not liable for damages arising from use of the app, including data loss, access by third parties to files or links you have shared, or unavailability of Google services.'),
        SecaoLegal('8. Intellectual property', 'The Taglig name, icon and code belong to the developer. Use of the code follows the license stated in the project repository, where one exists.'),
        SecaoLegal('9. Changes to the terms', 'These terms may be updated. Continuing to use the app after a change means you agree to the new version.'),
        SecaoLegal('10. Governing law', 'These terms are governed by the laws of Brazil.'),
        SecaoLegal('11. Contact', 'Developer: Paulo Miguel\nQuestions or requests: pmiguelbrilhante@gmail.com'),
      ],
    ),
    'es':
    DocumentoLegal(
      titulo: 'Términos de Uso',
      atualizado: 'Última actualización: 07/12/2026',
      secoes: [
        SecaoLegal('1. Aceptación', 'Al usar Taglig, aceptas estos términos. Si no estás de acuerdo, no uses la app.'),
        SecaoLegal('2. El servicio', 'Taglig es una herramienta gratuita para compartir enlaces por NFC (incluidos enlaces de contacto, correo o ubicación) y, opcionalmente, subir archivos o notas en imagen a tu Google Drive para generar un enlace. La app está en desarrollo y puede cambiar o dejar de existir.'),
        SecaoLegal('3. Uso permitido', 'Puedes usar la app con fines personales y lícitos. Está prohibido usar Taglig para compartir contenido ilegal, que infrinja derechos de terceros (como derechos de autor), que contenga virus o estafas, o para acosar, engañar o perjudicar a otras personas. Eres el único responsable de los enlaces y archivos que compartes.'),
        SecaoLegal('4. Google Drive y tu cuenta', 'La subida de archivos depende de Google Drive y de tu cuenta de Google, sujetos a los términos y políticas de Google. El archivo queda en tu Drive, usa tu espacio de almacenamiento y es accesible para cualquiera con el enlace hasta que quites el acceso. El desarrollador no tiene acceso a tus archivos ni control sobre ellos.'),
        SecaoLegal('5. Compatibilidad y comportamiento de los dispositivos', 'Taglig depende de NFC y de la emulación de tarjeta (HCE) en el teléfono que comparte. El comportamiento del teléfono que recibe varía según el fabricante, el sistema y los ajustes: puede abrir el enlace directamente, mostrar una notificación, pedir que elijas una aplicación o activar otra función de NFC, como una cartera digital. El desarrollador no controla esos comportamientos.'),
        SecaoLegal('6. Sin garantías', 'La app se ofrece tal cual, sin garantía de funcionamiento continuo, de compatibilidad con todos los dispositivos ni de ausencia de errores.'),
        SecaoLegal('7. Limitación de responsabilidad', 'Dentro de los límites de la ley, el desarrollador no se responsabiliza por daños derivados del uso de la app, incluida la pérdida de datos, el acceso de terceros a archivos o enlaces que hayas compartido, o la indisponibilidad de servicios de Google.'),
        SecaoLegal('8. Propiedad intelectual', 'El nombre Taglig, el icono y el código pertenecen al desarrollador. El uso del código sigue la licencia indicada en el repositorio del proyecto, cuando exista.'),
        SecaoLegal('9. Cambios en los términos', 'Estos términos pueden actualizarse. Seguir usando la app después de un cambio significa que aceptas la nueva versión.'),
        SecaoLegal('10. Ley aplicable', 'Estos términos se rigen por las leyes de Brasil.'),
        SecaoLegal('11. Contacto', 'Desarrollador: Paulo Miguel\nDudas o solicitudes: pmiguelbrilhante@gmail.com'),
      ],
    ),
  };
}
