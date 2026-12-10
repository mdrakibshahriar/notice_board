import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>();
    final gap = spacing?.md ?? 16;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('app.title')),
        actions: [
          PopupMenuButton<Locale>(
            tooltip: context.tr('language.choose'),
            onSelected: (locale) => context.setLocale(locale),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: const Locale('en'),
                child: Text(context.tr('language.english')),
              ),
              PopupMenuItem(
                value: const Locale('bn'),
                child: Text(context.tr('language.bangla')),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(gap),
          child: Text(
            context.tr('notices.empty'),
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
