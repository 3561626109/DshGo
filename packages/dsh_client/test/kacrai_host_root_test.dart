import 'dart:async';
import 'dart:convert';

import 'package:dsh_client/dsh_client.dart';
import 'package:test/test.dart';

class _Socket implements KacrAiSocket {
  final input = StreamController<Object?>();
  final sent = <Map<String, Object?>>[];
  List<String>? agree;

  @override
  Stream<Object?> get messages => input.stream;

  @override
  void send(String text) {
    final map = jsonDecode(text) as Map<String, Object?>;
    sent.add(map);
    if (map['t'] == 'hello') {
      receive({
        't': 'welcome',
        'v': 1,
        'conn': 'c1',
        if (map['features'] != null) 'features': agree ?? map['features'],
      });
    }
  }

  void receive(Map<String, Object?> data) {
    if (!input.isClosed) input.add(jsonEncode(data));
  }

  @override
  Future<void> close([int? code]) async {
    if (!input.isClosed) await input.close();
  }
}

void main() {
  test('host-root capability survives filtering and negotiates on caps and stream', () async {
    expect(dshGoFeatures, contains('host-root'));
    expect(const KacrAiCaps(features: ['host-root']).query['features'], 'host-root');

    final contributions = KacrAiContributions.fromJson({
      'v': 1,
      'plugins': [
        {
          'pkg': 'host-root-plugin',
          'state': 'ok',
          'native': true,
          'capabilities': ['host-root', 'unknown-future'],
          'contributes': {
            'composer.tools': [
              {
                'id': 'root-term',
                'label': 'Root',
                'requires': ['host-root'],
              },
            ],
          },
        },
      ],
    });
    expect(contributions!.plugins.single.capabilities, {'host-root'});
    expect(contributions.plugins.single.composerTools.single.requires, ['host-root']);

    final socket = _Socket();
    final stream = KacrAiStream(() async => socket, features: const ['host-root']);
    addTearDown(stream.close);
    await stream.hold();
    expect(socket.sent.first['features'], ['host-root']);
    expect(stream.negotiatedFeatures, {'host-root'});
    stream.release();
  });

  test('KacrAiHostRootEffect parses closed ops and safely drops invalid payloads', () {
    for (final op in const [
      KacrAiHostRootEffect.authorize,
      KacrAiHostRootEffect.terminal,
      KacrAiHostRootEffect.settings,
    ]) {
      final parsed = KacrAiHostRootEffect.fromJson({'type': 'hostRoot', 'op': op, 'extra': true});
      expect(parsed, KacrAiHostRootEffect(op));
      expect(parsed!.toJson(), {'type': 'hostRoot', 'op': op});
    }

    for (final bad in <Object?>[
      null,
      'hostRoot',
      <String, Object?>{},
      {'type': 'hostRoot'},
      {'type': 'hostRoot', 'op': ''},
      {'type': 'hostRoot', 'op': 'exec'},
      {'type': 'hostRoot', 'op': 42},
      {'type': 'toast', 'op': 'authorize'},
    ]) {
      expect(KacrAiHostRootEffect.fromJson(bad), isNull, reason: '$bad');
    }
  });
}
