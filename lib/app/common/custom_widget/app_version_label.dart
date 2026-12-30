import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'info_pill_widget.dart';

/// "ResellerBrain v1.0.3 (3)" of the installed app.
class AppVersionLabel extends StatefulWidget {
  const AppVersionLabel({super.key});

  @override
  State<AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<AppVersionLabel> {
  late final _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => FutureBuilder<PackageInfo>(
    future: _info,
    builder: (context, snapshot) {
      final info = snapshot.data;
      return info == null
          ? const SizedBox.shrink()
          : InfoPill(
              text: 'ResellerBrain v${info.version} (${info.buildNumber})',
            );
    },
  );
}
