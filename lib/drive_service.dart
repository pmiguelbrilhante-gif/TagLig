import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'google_config.dart';

class DriveErro implements Exception {
  DriveErro(this.codigo, [this.detalhe]);

  final String codigo;
  final String? detalhe;

  @override
  String toString() => 'DriveErro($codigo${detalhe == null ? '' : ': $detalhe'})';
}

class ArquivoDrive {
  const ArquivoDrive({
    required this.id,
    required this.nome,
    this.tamanho,
    this.tipo,
    this.criadoEm,
  });

  final String id;
  final String nome;
  final int? tamanho;
  final String? tipo;
  final DateTime? criadoEm;

  factory ArquivoDrive.deJson(Map<String, dynamic> json) => ArquivoDrive(
        id: json['id'] as String,
        nome: (json['name'] as String?) ?? '',
        tamanho: int.tryParse('${json['size'] ?? ''}'),
        tipo: json['mimeType'] as String?,
        criadoEm: DateTime.tryParse('${json['createdTime'] ?? ''}')?.toLocal(),
      );
}

class DriveService extends ChangeNotifier {
  static const String nomePasta = 'Taglig';

  static const String _tipoPasta = 'application/vnd.google-apps.folder';
  static const List<String> _escopos = [
    'https://www.googleapis.com/auth/drive.file',
  ];

  bool _iniciado = false;
  GoogleSignInAccount? _usuario;

  bool get conectado => _usuario != null;
  String? get email => _usuario?.email;

  Future<void> _iniciar() async {
    if (_iniciado) return;
    if (googleServerClientId.startsWith('COLE_AQUI')) {
      throw DriveErro('config');
    }
    await GoogleSignIn.instance.initialize(serverClientId: googleServerClientId);
    _iniciado = true;
  }

  Future<void> restaurarSessao() async {
    try {
      await _iniciar();
      if (_usuario != null) return;
      final conta =
          await GoogleSignIn.instance.attemptLightweightAuthentication();
      if (conta != null) {
        _usuario = conta;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Sessão do Google não restaurada: $e');
    }
  }

  Future<String> _tokenDeAcesso({required bool forcar}) async {
    await _iniciar();
    try {
      _usuario ??= await GoogleSignIn.instance.authenticate();
      notifyListeners();

      final cliente = _usuario!.authorizationClient;
      final autorizacao = (forcar
              ? null
              : await cliente.authorizationForScopes(_escopos)) ??
          await cliente.authorizeScopes(_escopos);
      return autorizacao.accessToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw DriveErro('cancelado');
      }
      throw DriveErro('login', e.toString());
    }
  }

  Future<void> sair() async {
    if (_iniciado) {
      await GoogleSignIn.instance.signOut();
    }
    _usuario = null;
    notifyListeners();
  }

  Future<T> _comToken<T>(Future<T> Function(String token) acao) async {
    try {
      return await acao(await _tokenDeAcesso(forcar: false));
    } on DriveErro catch (e) {
      // Token vencido: pede um novo e tenta mais uma vez.
      if (e.codigo == 'auth') {
        return acao(await _tokenDeAcesso(forcar: true));
      }
      rethrow;
    }
  }

  void _checar(http.Response resposta, String etapa) {
    if (resposta.statusCode == 401) throw DriveErro('auth');
    if (resposta.statusCode < 200 || resposta.statusCode > 299) {
      throw DriveErro('upload', '$etapa ${resposta.statusCode}: ${resposta.body}');
    }
  }

  Map<String, dynamic> _json(http.Response resposta) =>
      jsonDecode(resposta.body) as Map<String, dynamic>;

  Future<String?> _procurarPasta(
    http.Client cliente,
    Map<String, String> autorizacao,
  ) async {
    final busca = await cliente.get(
      Uri.https('www.googleapis.com', '/drive/v3/files', {
        'q': "mimeType='$_tipoPasta' and name='$nomePasta' "
            "and trashed=false and 'root' in parents",
        'fields': 'files(id)',
        'pageSize': '1',
      }),
      headers: autorizacao,
    );
    _checar(busca, 'procurar pasta');
    final achadas = _json(busca)['files'] as List<dynamic>;
    if (achadas.isEmpty) return null;
    return (achadas.first as Map<String, dynamic>)['id'] as String;
  }

  Future<String> _idDaPasta(
    http.Client cliente,
    Map<String, String> autorizacao,
  ) async {
    final existente = await _procurarPasta(cliente, autorizacao);
    if (existente != null) return existente;

    final criada = await cliente.post(
      Uri.parse('https://www.googleapis.com/drive/v3/files?fields=id'),
      headers: {
        ...autorizacao,
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({'name': nomePasta, 'mimeType': _tipoPasta}),
    );
    _checar(criada, 'criar pasta');
    return _json(criada)['id'] as String;
  }

  Future<List<ArquivoDrive>> listarHistorico() {
    return _comToken((token) async {
      final autorizacao = {'Authorization': 'Bearer $token'};
      final cliente = http.Client();
      try {
        final pasta = await _procurarPasta(cliente, autorizacao);
        if (pasta == null) return <ArquivoDrive>[];

        final lista = await cliente.get(
          Uri.https('www.googleapis.com', '/drive/v3/files', {
            'q': "'$pasta' in parents and trashed=false "
                "and mimeType!='$_tipoPasta'",
            'fields': 'files(id,name,size,mimeType,createdTime)',
            'orderBy': 'createdTime desc',
            'pageSize': '50',
          }),
          headers: autorizacao,
        );
        _checar(lista, 'listar arquivos');
        final arquivos = _json(lista)['files'] as List<dynamic>;
        return arquivos
            .map((a) => ArquivoDrive.deJson(a as Map<String, dynamic>))
            .toList();
      } finally {
        cliente.close();
      }
    });
  }

  Future<String> compartilharExistente(ArquivoDrive arquivo) {
    return _comToken((token) async {
      final autorizacao = {'Authorization': 'Bearer $token'};
      final cliente = http.Client();
      try {
        return await _liberarEPegarLink(cliente, autorizacao, arquivo.id);
      } finally {
        cliente.close();
      }
    });
  }

  Future<String> enviarEGerarLink(
    PlatformFile arquivo, {
    void Function(double progresso)? aoProgredir,
  }) async {
    final tamanho = await arquivo.length();
    if (tamanho == null) {
      throw DriveErro('upload', 'não foi possível ler o tamanho do arquivo');
    }
    return _comToken(
      (token) => _enviarStream(
        token,
        nome: arquivo.name,
        tamanho: tamanho,
        stream: arquivo.readAsByteStream(),
        aoProgredir: aoProgredir,
      ),
    );
  }

  Future<String> enviarArquivoLocalEGerarLink(
    File arquivo,
    String nome, {
    void Function(double progresso)? aoProgredir,
  }) async {
    final tamanho = await arquivo.length();
    return _comToken(
      (token) => _enviarStream(
        token,
        nome: nome,
        tamanho: tamanho,
        stream: arquivo.openRead(),
        aoProgredir: aoProgredir,
      ),
    );
  }

  Future<String> _enviarStream(
    String token, {
    required String nome,
    required int tamanho,
    required Stream<List<int>> stream,
    void Function(double)? aoProgredir,
  }) async {
    final autorizacao = {'Authorization': 'Bearer $token'};
    final cliente = http.Client();
    try {
      final pasta = await _idDaPasta(cliente, autorizacao);

      final inicio = await cliente.post(
        Uri.parse(
          'https://www.googleapis.com/upload/drive/v3/files?uploadType=resumable',
        ),
        headers: {
          ...autorizacao,
          'Content-Type': 'application/json; charset=UTF-8',
          'X-Upload-Content-Length': '$tamanho',
        },
        body: jsonEncode({
          'name': nome,
          'parents': [pasta],
        }),
      );
      _checar(inicio, 'início');
      final sessao = inicio.headers['location'];
      if (sessao == null) throw DriveErro('upload', 'sessão de envio ausente');

      final envio = http.StreamedRequest('PUT', Uri.parse(sessao))
        ..contentLength = tamanho;
      final resposta = cliente.send(envio);

      var enviados = 0;
      await envio.sink.addStream(
        stream.map((pedaco) {
          enviados += pedaco.length;
          aoProgredir?.call(tamanho == 0 ? 1 : enviados / tamanho);
          return pedaco;
        }),
      );
      await envio.sink.close();

      final fim = await http.Response.fromStream(await resposta);
      _checar(fim, 'envio');
      final id = _json(fim)['id'] as String;

      final link = await _liberarEPegarLink(cliente, autorizacao, id);
      debugPrint('Arquivo enviado ao Drive: $link');
      return link;
    } finally {
      cliente.close();
    }
  }

  Future<String> _liberarEPegarLink(
    http.Client cliente,
    Map<String, String> autorizacao,
    String id,
  ) async {
    // aqui o app libera leitura para qualquer pessoa com o link
    final permissao = await cliente.post(
      Uri.parse('https://www.googleapis.com/drive/v3/files/$id/permissions'),
      headers: {...autorizacao, 'Content-Type': 'application/json'},
      body: jsonEncode({'role': 'reader', 'type': 'anyone'}),
    );
    _checar(permissao, 'permissão');

    final info = await cliente.get(
      Uri.parse(
        'https://www.googleapis.com/drive/v3/files/$id?fields=webViewLink',
      ),
      headers: autorizacao,
    );
    _checar(info, 'link');
    final link = _json(info)['webViewLink'];
    if (link is! String) throw DriveErro('upload', 'link ausente');
    return link;
  }
}
