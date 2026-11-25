import 'dart:async';
import 'dart:convert';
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

class DriveService extends ChangeNotifier {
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

  Future<String> enviarEGerarLink(
    PlatformFile arquivo, {
    void Function(double progresso)? aoProgredir,
  }) async {
    try {
      return await _enviar(arquivo, aoProgredir, forcarToken: false);
    } on DriveErro catch (e) {
      // Token vencido: pede um novo e tenta mais uma vez.
      if (e.codigo == 'auth') {
        return _enviar(arquivo, aoProgredir, forcarToken: true);
      }
      rethrow;
    }
  }

  Future<String> _enviar(
    PlatformFile arquivo,
    void Function(double)? aoProgredir, {
    required bool forcarToken,
  }) async {
    final token = await _tokenDeAcesso(forcar: forcarToken);
    final tamanho = await arquivo.length();
    if (tamanho == null) {
      throw DriveErro('upload', 'não foi possível ler o tamanho do arquivo');
    }

    final autorizacao = {'Authorization': 'Bearer $token'};
    final cliente = http.Client();
    try {
      // aqui abre uma sessão de envio
      final inicio = await cliente.post(
        Uri.parse(
          'https://www.googleapis.com/upload/drive/v3/files?uploadType=resumable',
        ),
        headers: {
          ...autorizacao,
          'Content-Type': 'application/json; charset=UTF-8',
          'X-Upload-Content-Length': '$tamanho',
        },
        body: jsonEncode({'name': arquivo.name}),
      );
      if (inicio.statusCode == 401) throw DriveErro('auth');
      if (inicio.statusCode != 200) {
        throw DriveErro('upload', 'início ${inicio.statusCode}: ${inicio.body}');
      }
      final sessao = inicio.headers['location'];
      if (sessao == null) throw DriveErro('upload', 'sessão de envio ausente');

    
      final envio = http.StreamedRequest('PUT', Uri.parse(sessao))
        ..contentLength = tamanho;
      final resposta = cliente.send(envio);

      var enviados = 0;
      await envio.sink.addStream(
        arquivo.readAsByteStream().map((pedaco) {
          enviados += pedaco.length;
          aoProgredir?.call(tamanho == 0 ? 1 : enviados / tamanho);
          return pedaco;
        }),
      );
      await envio.sink.close();

      final fim = await http.Response.fromStream(await resposta);
      if (fim.statusCode != 200 && fim.statusCode != 201) {
        throw DriveErro('upload', 'envio ${fim.statusCode}: ${fim.body}');
      }
      final id = (jsonDecode(fim.body) as Map<String, dynamic>)['id'] as String;

      // aqui o app libera leitura para qualquer pessoa com o link
      final permissao = await cliente.post(
        Uri.parse('https://www.googleapis.com/drive/v3/files/$id/permissions'),
        headers: {...autorizacao, 'Content-Type': 'application/json'},
        body: jsonEncode({'role': 'reader', 'type': 'anyone'}),
      );
      if (permissao.statusCode != 200) {
        throw DriveErro(
          'upload',
          'permissão ${permissao.statusCode}: ${permissao.body}',
        );
      }

      final info = await cliente.get(
        Uri.parse(
          'https://www.googleapis.com/drive/v3/files/$id?fields=webViewLink',
        ),
        headers: autorizacao,
      );
      if (info.statusCode != 200) {
        throw DriveErro('upload', 'link ${info.statusCode}: ${info.body}');
      }
      final link = (jsonDecode(info.body) as Map<String, dynamic>)['webViewLink'];
      if (link is! String) throw DriveErro('upload', 'link ausente');

      debugPrint('Arquivo enviado ao Drive: $link');
      return link;
    } finally {
      cliente.close();
    }
  }
}