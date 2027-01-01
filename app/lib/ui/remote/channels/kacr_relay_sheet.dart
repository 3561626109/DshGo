// 「破甲中转站」: Kacr 的三方中转站地址卡片. The URL text the station handed
// out, nothing of its own.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../feel/feel.dart';
import '../../../l10n/l10n.dart';
import '../../common/app_sheet.dart';
import '../../common/list_page_row.dart';
import '../../common/sheet_title_bar.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';

/// The address card's text, in the order the station lists it.
class KacrRelay {
  static const name = 'Kacr（Deep1214 满血破甲中转站）';
  static const site = 'http://204.136.10.18:37837/';
  static const docs = 'https://ysc.ymy9.com/item/9yhunl';
  static const api = 'http://204.136.10.18:37837/v1';
  static const method = '本次破甲采用非传统提示词\nprefix 续写 + 透传\nassistant 前缀续写';
  static const server = '服务器：美国（需要使用 VPN）';
}

Future<void> showKacrRelaySheet(BuildContext context) =>
    showAppSheet<void>(context, isScrollControlled: true, builder: (_) => const _KacrRelaySheet());

class _KacrRelaySheet extends StatelessWidget {
  const _KacrRelaySheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitleBar(l10n.kacrRelayTitle),
            ListPageCard(
              children: [
                _CopyRow(
                  key: const ValueKey('kacr-site'),
                  icon: AppIcons.web,
                  label: l10n.kacrRelaySite,
                  value: KacrRelay.site,
                ),
                _CopyRow(
                  key: const ValueKey('kacr-docs'),
                  icon: AppIcons.document,
                  label: l10n.kacrRelayDocs,
                  value: KacrRelay.docs,
                ),
                _CopyRow(
                  key: const ValueKey('kacr-api'),
                  icon: AppIcons.apiKey,
                  label: l10n.kacrRelayApi,
                  value: KacrRelay.api,
                ),
              ],
            ),
            ListPageCard(
              margin: const EdgeInsets.only(top: 12),
              children: [
                ListPageRow(
                  icon: AppIcons.info,
                  title: l10n.kacrRelayMethod,
                  subtitle: KacrRelay.method,
                  subtitleMaxLines: 3,
                ),
                ListPageRow(
                  icon: AppIcons.cloud,
                  title: l10n.kacrRelayServer,
                  subtitle: KacrRelay.server,
                  subtitleMaxLines: 2,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One address: its label, the value in mono, and a copy key.
class _CopyRow extends StatelessWidget {
  const _CopyRow({super.key, required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = DshColors.of(context);
    return ListPageRow(
      icon: icon,
      title: label,
      subtitle: value,
      subtitleColor: colors.textTertiary,
      subtitleMaxLines: 2,
      trailing: IconButton(
        tooltip: l10n.kacrRelayCopy,
        icon: Icon(AppIcons.copy, size: 20),
        onPressed: () {
          Clipboard.setData(ClipboardData(text: value));
          Feel.tick();
        },
      ),
    );
  }
}
