import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Configuracoes extends ChangeNotifier {
  Configuracoes._(this._prefs, this._tema, this._idioma);

  static const Map<String, String> idiomasSuportados = {
    'pt': 'Português',
    'en': 'English',
    'es': 'Español',
  };

  final SharedPreferences _prefs;
  ThemeMode _tema;
  String _idioma;

  static Future<Configuracoes> carregar() async {
    final prefs = await SharedPreferences.getInstance();

    // tema escuro
    final tema =
        prefs.getString('tema') == 'light' ? ThemeMode.light : ThemeMode.dark;

    var idioma = prefs.getString('idioma');
    if (idioma == null || !idiomasSuportados.containsKey(idioma)) {
      final sistema = PlatformDispatcher.instance.locale.languageCode;
      idioma = idiomasSuportados.containsKey(sistema) ? sistema : 'en';
    }
    return Configuracoes._(prefs, tema, idioma);
  }

  ThemeMode get tema => _tema;
  String get idioma => _idioma;
  Locale get locale => Locale(_idioma);

  Future<void> definirTema(ThemeMode modo) async {
    _tema = modo;
    notifyListeners();
    await _prefs.setString('tema', modo == ThemeMode.light ? 'light' : 'dark');
  }

  Future<void> definirIdioma(String codigo) async {
    if (!idiomasSuportados.containsKey(codigo)) return;
    _idioma = codigo;
    notifyListeners();
    await _prefs.setString('idioma', codigo);
  }

  /// cai pro inglês (só se faltar a chave)
  String t(String chave) =>
      _textos[_idioma]?[chave] ?? _textos['en']![chave] ?? chave;

  static const Map<String, Map<String, String>> _textos = {
    'pt': {
      'arquivo_titulo': 'Compartilhar arquivo',
      'arquivo_explica':
          'O arquivo é enviado ao seu Google Drive e vira um link automaticamente.',
      'botao_arquivo': 'Escolher arquivo (Google Drive)',
      'enviando': 'Enviando arquivo...',
      'confirma_titulo': 'Tornar o arquivo acessível?',
      'confirma_texto':
          'O arquivo "{nome}" será enviado ao seu Google Drive e ficará acessível a qualquer pessoa que tiver o link.',
      'continuar': 'Continuar',
      'cancelar': 'Cancelar',
      'arquivo_enviado': 'Arquivo',
      'conta_google': 'Conta Google',
      'nao_conectado': 'Não conectado',
      'sair': 'Sair',
      'erro_config': 'O login do Google ainda não foi configurado no app.',
      'erro_cancelado': 'Login cancelado.',
      'erro_login': 'Não foi possível entrar com o Google.',
      'erro_upload': 'Falha ao enviar o arquivo. Tente de novo.',
      'configuracoes': 'Configurações',
      'historico_titulo': 'Meus arquivos',
      'historico_vazio': 'Nenhum arquivo ainda. Os arquivos que você enviar ficam na pasta "Taglig" do seu Drive.',
      'historico_toque': 'Toque em um arquivo para compartilhar de novo.',
      'historico_atualizar': 'Atualizar',
      'preparando_link': 'Preparando link...',
      'erro_historico': 'Não foi possível carregar os arquivos.',
      'sobre': 'Sobre',
      'politica_privacidade': 'Política de Privacidade',
      'termos_uso': 'Termos de Uso',
      'versao': 'Versão',
      'tema': 'Tema',
      'claro': 'Claro',
      'escuro': 'Escuro',
      'idioma': 'Idioma',
      'compartilhar_link': 'Compartilhar link',
      'campo_link': 'Link',
      'dica_link': 'https://exemplo.com',
      'botao_compartilhar': 'Compartilhar por NFC',
      'botao_parar': 'Compartilhando... toque para parar',
      'instrucao':
          'Mantenha a tela ligada e encoste a traseira deste celular no outro.',
      'aviso_vazio': 'Digite ou cole um link primeiro.',
      'aviso_sem_hce': 'Este aparelho não suporta emulação de cartão NFC (HCE).',
      'aviso_nfc_desligado':
          'O NFC está desligado. Ative nas configurações do celular.',
      'aviso_pronto': 'Pronto! Encoste a traseira deste celular no outro.',
      'aviso_erro': 'Erro ao preparar o NFC.',
      'info_titulo': 'Compartilhar informações',
      'info_explica': 'Gere links de contato, e-mail, localização ou crie uma anotação em imagem.',
      'info_contato': 'Contato (WhatsApp / Ligação)',
      'info_email': 'E-mail',
      'info_localizacao': 'Localização (Google Maps)',
      'info_anotacao': 'Anotação em imagem',
      'contato_sem_permissao': 'Permissão de contatos negada.',
      'contato_sem_numero': 'Este contato não possui número salvo.',
      'contato_como_compartilhar': 'Como compartilhar este número?',
      'contato_whatsapp': 'Link do WhatsApp',
      'contato_ligacao': 'Link de ligação',
      'email_titulo': 'Compartilhar e-mail',
      'email_campo': 'Endereço de e-mail',
      'email_assunto': 'Assunto (opcional)',
      'gerar_link': 'Usar link',
      'maps_titulo': 'Localização via Google Maps',
      'maps_explica': 'Abra o Google Maps, toque em Compartilhar no local desejado, copie o link e cole abaixo.',
      'maps_campo': 'Link do Google Maps',
      'nota_titulo': 'Nova anotação',
      'nota_dica': 'Digite sua anotação aqui...',
      'nota_vazia': 'Escreva algo antes de continuar.',
      'nota_enviar': 'Gerar imagem e compartilhar',
    },
    'en': {
      'arquivo_titulo': 'Share file',
      'arquivo_explica':
          'The file is uploaded to your Google Drive and turned into a link automatically.',
      'botao_arquivo': 'Choose file (Google Drive)',
      'enviando': 'Uploading file...',
      'confirma_titulo': 'Make the file accessible?',
      'confirma_texto':
          'The file "{nome}" will be uploaded to your Google Drive and will be accessible to anyone who has the link.',
      'continuar': 'Continue',
      'cancelar': 'Cancel',
      'arquivo_enviado': 'File',
      'conta_google': 'Google account',
      'nao_conectado': 'Not signed in',
      'sair': 'Sign out',
      'erro_config': 'Google sign-in has not been set up in the app yet.',
      'erro_cancelado': 'Sign-in cancelled.',
      'erro_login': 'Could not sign in with Google.',
      'erro_upload': 'Failed to upload the file. Please try again.',
      'configuracoes': 'Settings',
      'historico_titulo': 'My files (Taglig folder)',
      'historico_vazio': 'No files yet. Files you upload are kept in the "Taglig" folder in your Drive.',
      'historico_toque': 'Tap a file to share it again.',
      'historico_atualizar': 'Refresh',
      'preparando_link': 'Preparing link...',
      'erro_historico': 'Could not load the files.',
      'sobre': 'About',
      'politica_privacidade': 'Privacy Policy',
      'termos_uso': 'Terms of Use',
      'versao': 'Version',
      'tema': 'Theme',
      'claro': 'Light',
      'escuro': 'Dark',
      'idioma': 'Language',
      'compartilhar_link': 'Share link',
      'campo_link': 'Link',
      'dica_link': 'https://example.com',
      'botao_compartilhar': 'Share via NFC',
      'botao_parar': 'Sharing... tap to stop',
      'instrucao':
          'Keep the screen on and touch the back of this phone to the other one.',
      'aviso_vazio': 'Type or paste a link first.',
      'aviso_sem_hce': 'This device does not support NFC card emulation (HCE).',
      'aviso_nfc_desligado': 'NFC is turned off. Turn it on in your phone settings.',
      'aviso_pronto': 'Ready! Touch the back of this phone to the other one.',
      'aviso_erro': 'Error preparing NFC.',
      'info_titulo': 'Share information',
      'info_explica': 'Generate contact, email, or location links, or create an image note.',
      'info_contato': 'Contact (WhatsApp / Call)',
      'info_email': 'Email',
      'info_localizacao': 'Location (Google Maps)',
      'info_anotacao': 'Image note',
      'contato_sem_permissao': 'Contacts permission denied.',
      'contato_sem_numero': 'This contact has no saved phone number.',
      'contato_como_compartilhar': 'How do you want to share this number?',
      'contato_whatsapp': 'WhatsApp link',
      'contato_ligacao': 'Phone call link',
      'email_titulo': 'Share email',
      'email_campo': 'Email address',
      'email_assunto': 'Subject (optional)',
      'gerar_link': 'Use link',
      'maps_titulo': 'Location via Google Maps',
      'maps_explica': 'Open Google Maps, tap Share on the desired place, copy the link and paste it below.',
      'maps_campo': 'Google Maps link',
      'nota_titulo': 'New note',
      'nota_dica': 'Type your note here...',
      'nota_vazia': 'Write something before continuing.',
      'nota_enviar': 'Create image and share',
    },
    'es': {
      'arquivo_titulo': 'Compartir archivo',
      'arquivo_explica':
          'El archivo se sube a tu Google Drive y se convierte en un enlace automáticamente.',
      'botao_arquivo': 'Elegir archivo (Google Drive)',
      'enviando': 'Subiendo archivo...',
      'confirma_titulo': '¿Hacer accesible el archivo?',
      'confirma_texto':
          'El archivo "{nome}" se subirá a tu Google Drive y será accesible para cualquiera que tenga el enlace.',
      'continuar': 'Continuar',
      'cancelar': 'Cancelar',
      'arquivo_enviado': 'Archivo',
      'conta_google': 'Cuenta de Google',
      'nao_conectado': 'Sin sesión',
      'sair': 'Cerrar sesión',
      'erro_config': 'El inicio de sesión de Google aún no está configurado en la app.',
      'erro_cancelado': 'Inicio de sesión cancelado.',
      'erro_login': 'No se pudo iniciar sesión con Google.',
      'erro_upload': 'Error al subir el archivo. Inténtalo de nuevo.',
      'configuracoes': 'Configuración',
      'historico_titulo': 'Mis archivos (carpeta Taglig)',
      'historico_vazio': 'Aún no hay archivos. Los archivos que subas se guardan en la carpeta "Taglig" de tu Drive.',
      'historico_toque': 'Toca un archivo para compartirlo de nuevo.',
      'historico_atualizar': 'Actualizar',
      'preparando_link': 'Preparando enlace...',
      'erro_historico': 'No se pudieron cargar los archivos.',
      'sobre': 'Acerca de',
      'politica_privacidade': 'Política de Privacidad',
      'termos_uso': 'Términos de Uso',
      'versao': 'Versión',
      'tema': 'Tema',
      'claro': 'Claro',
      'escuro': 'Oscuro',
      'idioma': 'Idioma',
      'compartilhar_link': 'Compartir enlace',
      'campo_link': 'Enlace',
      'dica_link': 'https://ejemplo.com',
      'botao_compartilhar': 'Compartir por NFC',
      'botao_parar': 'Compartiendo... toca para detener',
      'instrucao':
          'Mantén la pantalla encendida y acerca la parte trasera de este teléfono al otro.',
      'aviso_vazio': 'Escribe o pega un enlace primero.',
      'aviso_sem_hce': 'Este dispositivo no admite la emulación de tarjeta NFC (HCE).',
      'aviso_nfc_desligado':
          'El NFC está desactivado. Actívalo en los ajustes del teléfono.',
      'aviso_pronto': '¡Listo! Acerca la parte trasera de este teléfono al otro.',
      'aviso_erro': 'Error al preparar el NFC.',
      'info_titulo': 'Compartir información',
      'info_explica': 'Genera enlaces de contacto, correo o ubicación, o crea una nota en imagen.',
      'info_contato': 'Contacto (WhatsApp / Llamada)',
      'info_email': 'Correo electrónico',
      'info_localizacao': 'Ubicación (Google Maps)',
      'info_anotacao': 'Nota en imagen',
      'contato_sem_permissao': 'Permiso de contactos denegado.',
      'contato_sem_numero': 'Este contacto no tiene ningún número guardado.',
      'contato_como_compartilhar': '¿Cómo compartir este número?',
      'contato_whatsapp': 'Enlace de WhatsApp',
      'contato_ligacao': 'Enlace de llamada',
      'email_titulo': 'Compartir correo',
      'email_campo': 'Dirección de correo',
      'email_assunto': 'Asunto (opcional)',
      'gerar_link': 'Usar enlace',
      'maps_titulo': 'Ubicación vía Google Maps',
      'maps_explica': 'Abre Google Maps, toca Compartir en el lugar deseado, copia el enlace y pégalo abajo.',
      'maps_campo': 'Enlace de Google Maps',
      'nota_titulo': 'Nueva nota',
      'nota_dica': 'Escribe tu nota aquí...',
      'nota_vazia': 'Escribe algo antes de continuar.',
      'nota_enviar': 'Generar imagen y compartir',
    },
  };
}