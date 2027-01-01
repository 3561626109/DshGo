// 「模型切换」: one channel's model list, opened from its row in 「全部渠道」.
// Picking a model rewrites the 「default」 slot through the channel form's
// save path, so the next message of the agents on this channel runs on it.
//
// ```
//                     ───
//   模型切换                              (×)
//   ╭ deepseek-v4.1-flash      ✓ ╮
//   │ glm-5.3                    │
//   │ kimi-k3.1-pro              │
//   ╰────────────────────────────╯
// ```

import 'package:dsh_client/dsh_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../feel/feel.dart';
import '../../../l10n/l10n.dart';
import '../../../state/model_channels_state.dart';
import '../../common/app_sheet.dart';
import '../../common/list_page_row.dart';
import '../../common/sheet_title_bar.dart';
import '../../providers/provider_widgets.dart' show SelectionTick;
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';

/// The model the channel's agents will start new chats on.
String channelPickedModel(ModelChannel channel) =>
    channel.modelSlots['default'] ?? channel.modelSlots['opus'] ?? channel.models.firstOrNull ?? '';

Future<void> showChannelModelSheet(BuildContext context, ModelChannel channel) => showAppSheet<void>(
  context,
  isScrollControlled: true,
  builder: (_) => _ChannelModelSheet(channel: channel),
);

class _ChannelModelSheet extends ConsumerStatefulWidget {
  const _ChannelModelSheet({required this.channel});

  final ModelChannel channel;

  @override
  ConsumerState<_ChannelModelSheet> createState() => _ChannelModelSheetState();
}

class _ChannelModelSheetState extends ConsumerState<_ChannelModelSheet> {
  var _busy = false;
  String? _error;

  Future<void> _pick(String model) async {
    final channel = widget.channel;
    final previous = channelPickedModel(channel);
    if (model == previous || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(modelChannelActionsProvider)
          .save(
            id: channel.id,
            name: channel.name,
            endpoints: channel.endpoints,
            models: channel.models,
            note: channel.note,
            piProvider: channel.piProvider,
            modelSlots: {...channel.modelSlots, 'default': model},
            authHeader: channel.authHeader,
            headers: channel.headers,
            extraEnv: channel.extraEnv,
            transport: channel.transport,
            fallbackIds: channel.fallbackIds,
          );
      if (mounted) {
        Feel.tick();
        Navigator.of(context).maybePop();
      }
    } on DshException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final channel = widget.channel;
    final models = channel.models;
    final current = channelPickedModel(channel);
    final candidates = current.isEmpty || models.contains(current) ? models : [current, ...models];
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitleBar(l10n.channelModelSwitch),
            if (_error case final error?)
              ListPageCard(
                children: [ListPageRow(icon: AppIcons.error, title: error, titleMaxLines: 3)],
              ),
            ListPageCard(
              children: [
                if (candidates.isEmpty)
                  ListPageRow(
                    icon: AppIcons.info,
                    title: l10n.channelModelsEmpty,
                    subtitle: l10n.channelModelSwitchEmpty,
                    subtitleMaxLines: 2,
                  ),
                for (final model in candidates)
                  ListPageRow(
                    key: ValueKey('channel-model-pick-$model'),
                    title: model,
                    trailing: SelectionTick(checked: model == current),
                    chevron: false,
                    onTap: _busy ? null : () => _pick(model),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
