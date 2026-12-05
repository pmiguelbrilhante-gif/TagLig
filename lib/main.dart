import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'configuracoes.dart';
import 'drive_service.dart';
import 'info_app.dart';
import 'pagina_legal.dart';
import 'textos_legais.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await Configuracoes.carregar();
  runApp(TagligApp(config: config));
}

class TagligApp extends StatelessWidget {
  const TagligApp({super.key, required this.config});

  final Configuracoes config;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: config,
      builder: (context, _) {
        return MaterialApp(
          title: 'Taglig',
          debugShowCheckedModeBanner: false,
          themeMode: config.tema,
          theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
          darkTheme: _temaPreto(),
          locale: config.locale,
          supportedLocales: const [Locale('pt'), Locale('en'), Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: LinkScreen(config: config),
        );
      },
    );
  }
}

/// tema escuro
ThemeData _temaPreto() {
  final base = ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.dark,
  );
  final esquema = base.copyWith(
    surface: Colors.black,
    surfaceContainerLowest: Colors.black,
    surfaceContainerLow: const Color(0xFF0C0C0C),
    surfaceContainer: const Color(0xFF111111),
    surfaceContainerHigh: const Color(0xFF161616),
    surfaceContainerHighest: const Color(0xFF1C1C1C),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: Colors.black,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black,
      surfaceTintColor: Colors.transparent,
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: Colors.black,
      surfaceTintColor: Colors.transparent,
    ),
  );
}

class LinkScreen extends StatefulWidget {
  const LinkScreen({super.key, required this.config});

  final Configuracoes config;

  @override
  State<LinkScreen> createState() => _LinkScreenState();
}

class _LinkScreenState extends State<LinkScreen> {
  static const MethodChannel _hce = MethodChannel('nfc_share/hce');

  final TextEditingController _urlController = TextEditingController();
  final DriveService _drive = DriveService();
  bool _compartilhando = false;
  bool _enviando = false;
  double? _progresso;
  String? _nomeArquivoEnviado;
  String _versao = '';
  String _textoProgresso = '';
  List<ArquivoDrive>? _historico;
  bool _carregandoHistorico = false;
  bool _historicoAberto = false;

  Configuracoes get _c => widget.config;

  @override
  void initState() {
    super.initState();
    _carregarVersao();
    _drive.restaurarSessao();
  }

  /// lê a versão real do app
  Future<void> _carregarVersao() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() => _versao = info.version);
      }
    } catch (e) {
      debugPrint('Não foi possível ler a versão: $e');
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _drive.dispose();
    _hce.invokeMethod('clear');
    super.dispose();
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _iniciarCompartilhamento() async {
    final texto = _urlController.text.trim();
    if (texto.isEmpty) {
      _aviso(_c.t('aviso_vazio'));
      return;
    }
    final link = texto.contains('://') ? texto : 'https://$texto';

    try {
      final suportado = await _hce.invokeMethod<bool>('isHceSupported') ?? false;
      if (!suportado) {
        _aviso(_c.t('aviso_sem_hce'));
        return;
      }
      final ligado = await _hce.invokeMethod<bool>('isNfcEnabled') ?? false;
      if (!ligado) {
        _aviso(_c.t('aviso_nfc_desligado'));
        return;
      }
      await _hce.invokeMethod('setUrl', {'url': link});
      if (!mounted) return;
      setState(() => _compartilhando = true);
      _aviso(_c.t('aviso_pronto'));
    } on PlatformException catch (e) {
      _aviso(e.message ?? _c.t('aviso_erro'));
    }
  }

  Future<void> _pararCompartilhamento() async {
    await _hce.invokeMethod('clear');
    if (!mounted) return;
    setState(() => _compartilhando = false);
  }

  String _mensagemErro(DriveErro e) {
    debugPrint('Erro do Drive: $e');
    switch (e.codigo) {
      case 'config':
        return _c.t('erro_config');
      case 'cancelado':
        return _c.t('erro_cancelado');
      case 'login':
        return _c.t('erro_login');
      default:
        return _c.t('erro_upload');
    }
  }

  Future<bool> _confirmarPublico(String nome) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(_c.t('confirma_titulo')),
        content: Text(_c.t('confirma_texto').replaceAll('{nome}', nome)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: Text(_c.t('cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text(_c.t('continuar')),
          ),
        ],
      ),
    );
    return confirmou == true && mounted;
  }

  /// aqui o app escolhe um arquivo, envia pro drive e já compartilha o link
  Future<void> _enviarArquivo() async {
    if (_enviando) return;

    final arquivo = await FilePicker.pickFile();
    if (arquivo == null || !mounted) return;
    if (!await _confirmarPublico(arquivo.name)) return;

    if (_compartilhando) await _pararCompartilhamento();
    if (!mounted) return;
    setState(() {
      _enviando = true;
      _progresso = 0;
      _textoProgresso = _c.t('enviando');
    });

    try {
      final link = await _drive.enviarEGerarLink(
        arquivo,
        aoProgredir: (p) {
          if (mounted) setState(() => _progresso = p);
        },
      );
      if (!mounted) return;
      _urlController.text = link;
      setState(() => _nomeArquivoEnviado = arquivo.name);
      await _iniciarCompartilhamento();
      if (_historicoAberto) _carregarHistorico();
    } on DriveErro catch (e) {
      _aviso(_mensagemErro(e));
    } catch (e) {
      debugPrint('Erro inesperado no envio: $e');
      _aviso(_c.t('erro_upload'));
    } finally {
      if (mounted) {
        setState(() {
          _enviando = false;
          _progresso = null;
        });
      }
    }
  }

  Future<void> _carregarHistorico() async {
    if (_carregandoHistorico) return;
    setState(() => _carregandoHistorico = true);
    try {
      final lista = await _drive.listarHistorico();
      if (mounted) setState(() => _historico = lista);
    } on DriveErro catch (e) {
      debugPrint('Erro ao listar o histórico: $e');
      if (e.codigo == 'upload') {
        _aviso(_c.t('erro_historico'));
      } else {
        _aviso(_mensagemErro(e));
      }
    } catch (e) {
      debugPrint('Erro inesperado no histórico: $e');
      _aviso(_c.t('erro_historico'));
    } finally {
      if (mounted) setState(() => _carregandoHistorico = false);
    }
  }

  Future<void> _compartilharDoHistorico(ArquivoDrive arquivo) async {
    if (_enviando) return;
    if (!await _confirmarPublico(arquivo.nome)) return;

    if (_compartilhando) await _pararCompartilhamento();
    if (!mounted) return;
    setState(() {
      _enviando = true;
      _progresso = null;
      _textoProgresso = _c.t('preparando_link');
    });

    try {
      final link = await _drive.compartilharExistente(arquivo);
      if (!mounted) return;
      _urlController.text = link;
      setState(() => _nomeArquivoEnviado = arquivo.nome);
      await _iniciarCompartilhamento();
    } on DriveErro catch (e) {
      _aviso(_mensagemErro(e));
    } catch (e) {
      debugPrint('Erro inesperado ao compartilhar do histórico: $e');
      _aviso(_c.t('erro_upload'));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  IconData _iconeDoArquivo(String? tipo) {
    if (tipo == null) return Icons.insert_drive_file_outlined;
    if (tipo.startsWith('image/')) return Icons.image_outlined;
    if (tipo.startsWith('video/')) return Icons.video_file_outlined;
    if (tipo.startsWith('audio/')) return Icons.audio_file_outlined;
    if (tipo == 'application/pdf') return Icons.picture_as_pdf_outlined;
    return Icons.insert_drive_file_outlined;
  }

  String _descricaoDoArquivo(ArquivoDrive arquivo) {
    final partes = <String>[];

    final bytes = arquivo.tamanho;
    if (bytes != null) {
      if (bytes < 1024) {
        partes.add('$bytes B');
      } else if (bytes < 1024 * 1024) {
        partes.add('${(bytes / 1024).toStringAsFixed(0)} KB');
      } else {
        partes.add('${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB');
      }
    }

    final data = arquivo.criadoEm;
    if (data != null) {
      final dia = data.day.toString().padLeft(2, '0');
      final mes = data.month.toString().padLeft(2, '0');
      partes.add(_c.idioma == 'en' ? '$mes/$dia/${data.year}' : '$dia/$mes/${data.year}');
    }
    return partes.join(' · ');
  }

  Widget _secaoHistorico() {
    final lista = _historico;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      shape: const Border(),
      collapsedShape: const Border(),
      leading: const Icon(Icons.history),
      title: Text(_c.t('historico_titulo')),
      onExpansionChanged: (aberto) {
        _historicoAberto = aberto;
        if (aberto && lista == null) _carregarHistorico();
      },
      children: [
        if (_carregandoHistorico)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (lista == null || lista.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(_c.t('historico_vazio')),
          )
        else ...[
          Text(_c.t('historico_toque'),
              style: Theme.of(context).textTheme.bodySmall),
          for (final arquivo in lista)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_iconeDoArquivo(arquivo.tipo)),
              title: Text(arquivo.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(_descricaoDoArquivo(arquivo)),
              onTap: _enviando ? null : () => _compartilharDoHistorico(arquivo),
            ),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _carregandoHistorico ? null : _carregarHistorico,
            icon: const Icon(Icons.refresh),
            label: Text(_c.t('historico_atualizar')),
          ),
        ),
      ],
    );
  }

  void _abrirDocumento(DocumentoLegal documento) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaginaLegal(documento: documento)),
    );
  }

  /// Menu lateral
  Widget _menuLateral() {
    final textos = Theme.of(context).textTheme;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(_c.t('configuracoes'), style: textos.titleLarge),
            const SizedBox(height: 28),
            Text(_c.t('tema'), style: textos.titleSmall),
            const SizedBox(height: 10),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode),
                  label: Text(_c.t('claro')),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode),
                  label: Text(_c.t('escuro')),
                ),
              ],
              selected: {_c.tema},
              onSelectionChanged: (escolha) => _c.definirTema(escolha.first),
            ),
            const SizedBox(height: 28),
            Text(_c.t('idioma'), style: textos.titleSmall),
            const SizedBox(height: 4),
            for (final item in Configuracoes.idiomasSuportados.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.value),
                trailing: item.key == _c.idioma ? const Icon(Icons.check) : null,
                onTap: () => _c.definirIdioma(item.key),
              ),
            const SizedBox(height: 28),
            Text(_c.t('conta_google'), style: textos.titleSmall),
            ListenableBuilder(
              listenable: _drive,
              builder: (context, _) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.account_circle),
                title: Text(_drive.email ?? _c.t('nao_conectado')),
                trailing: _drive.conectado
                    ? TextButton(
                        onPressed: () async {
                          await _drive.sair();
                          if (mounted) setState(() => _historico = null);
                        },
                        child: Text(_c.t('sair')),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 28),
            Text(_c.t('sobre'), style: textos.titleSmall),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(_c.t('politica_privacidade')),
              onTap: () => _abrirDocumento(TextosLegais.privacidade(_c.idioma)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description_outlined),
              title: Text(_c.t('termos_uso')),
              onTap: () => _abrirDocumento(TextosLegais.termos(_c.idioma)),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Text('Taglig', style: textos.titleSmall),
            if (_versao.isNotEmpty)
              Text('${_c.t('versao')} $_versao', style: textos.bodySmall),
            Text('© ${DateTime.now().year} $nomeDesenvolvedor',
                style: textos.bodySmall),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Taglig'), centerTitle: true),
      drawer: _menuLateral(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_c.t('compartilhar_link'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _urlController,
                    enabled: !_compartilhando && !_enviando,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: _c.t('campo_link'),
                      hintText: _c.t('dica_link'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_compartilhando)
                    FilledButton.icon(
                      onPressed: _enviando ? null : _iniciarCompartilhamento,
                      icon: const Icon(Icons.nfc),
                      label: Text(_c.t('botao_compartilhar')),
                    )
                  else
                    FilledButton.tonalIcon(
                      onPressed: _pararCompartilhamento,
                      icon: const Icon(Icons.stop),
                      label: Text(_c.t('botao_parar')),
                    ),
                  if (_compartilhando)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _c.t('instrucao'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(_c.t('arquivo_titulo'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(_c.t('arquivo_explica')),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _enviando ? null : _enviarArquivo,
                    icon: const Icon(Icons.upload_file),
                    label: Text(_c.t('botao_arquivo')),
                  ),
                  if (_enviando) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: _progresso),
                    const SizedBox(height: 4),
                    Text(_textoProgresso, textAlign: TextAlign.center),
                  ],
                  if (_nomeArquivoEnviado != null && !_enviando) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_c.t('arquivo_enviado')}: $_nomeArquivoEnviado',
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 4),
                  _secaoHistorico(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}