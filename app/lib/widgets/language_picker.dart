import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../providers/language_provider.dart';

/// Nut chon Tieng Viet / English, dung o man Dang nhap va Tai khoan.
class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(languageProvider);
    return PopupMenuButton<AppLanguage>(
      tooltip: tr.language,
      initialValue: current,
      onSelected: (language) =>
          ref.read(languageProvider.notifier).choose(language),
      itemBuilder: (_) => [
        for (final language in AppLanguage.values)
          PopupMenuItem(value: language, child: Text(language.label)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current.label),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}

/// Ve lai toan bo giao dien khi doi ngon ngu, ke ca cac man dang mo phia sau
/// va widget const (Flutter bo qua widget const neu khong duoc danh dau).
/// Nho vay man nao cung chi can goi `tr.xxx`, khong mat vi tri dang xem.
class RebuildOnLanguageChange extends StatefulWidget {
  const RebuildOnLanguageChange({
    super.key,
    required this.language,
    required this.child,
  });

  final AppLanguage language;
  final Widget child;

  @override
  State<RebuildOnLanguageChange> createState() =>
      _RebuildOnLanguageChangeState();
}

class _RebuildOnLanguageChangeState extends State<RebuildOnLanguageChange> {
  @override
  void didUpdateWidget(RebuildOnLanguageChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language == widget.language) return;

    // Doi khung hinh hien tai ve xong roi moi danh dau
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.visitChildElements(_markDirty);
    });
  }

  void _markDirty(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_markDirty);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
