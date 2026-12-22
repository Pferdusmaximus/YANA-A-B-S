import 'package:flutter/material.dart';

import '../../core/language/l10n.dart';

class ChatPlaceholder extends StatelessWidget {
  const ChatPlaceholder({super.key});

  @override
  Widget build(BuildContext context) =>
      Center(child: Text(context.l10n.chatPlaceholder));
}
