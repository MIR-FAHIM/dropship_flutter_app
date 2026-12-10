import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../controller/app_version_admin_controller.dart';
import '../model/app_version_admin_model.dart';

/// Admin list of mobile app releases: add, edit, activate / deactivate.
class AppVersionAdminView extends GetView<AppVersionAdminController> {
  const AppVersionAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    controller.ensureLoaded();
    return Obx(() {
      final items = controller.visibleVersions;
      return ColoredBox(
        color: AppColors.backgroundColor,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Row(
                children: [
                  for (final p in const ['all', 'android', 'ios'])
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        label: Text(_platformLabel(p)),
                        selected: controller.platform.value == p,
                        onSelected: (_) => controller.platform.value = p,
                        selectedColor: AppColors.primaryColor.withValues(
                          alpha: .2,
                        ),
                      ),
                    ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Release'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'The newest active build per platform is offered to users. '
                'Builds below "min supported" are forced to update.',
                style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11),
              ),
            ),
            Expanded(child: _body(context, items)),
          ],
        ),
      );
    });
  }

  Widget _body(BuildContext context, List<AppVersionAdminModel> items) {
    if (controller.isLoading.value && controller.versions.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.primaryColor),
      );
    }
    if (controller.errorMessage.value != null && controller.versions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.errorMessage.value!,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.homeTextColor2),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: controller.load,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: controller.load,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 90),
                Icon(
                  Icons.system_update_outlined,
                  size: 48,
                  color: AppColors.homeTextColor3,
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'No releases yet. Add one after publishing to the store.',
                    style: TextStyle(color: AppColors.homeTextColor2),
                  ),
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
              itemCount: items.length,
              itemBuilder: (context, i) => _VersionCard(
                version: items[i],
                controller: controller,
                onEdit: () => _openForm(context, existing: items[i]),
              ),
            ),
    );
  }

  Future<void> _openForm(
    BuildContext context, {
    AppVersionAdminModel? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.secondbackgroundColor,
      builder: (_) => _VersionForm(controller: controller, existing: existing),
    );
  }
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({
    required this.version,
    required this.controller,
    required this.onEdit,
  });

  final AppVersionAdminModel version;
  final AppVersionAdminController controller;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final small = TextStyle(color: AppColors.homeTextColor3, fontSize: 11);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          child: Row(
            children: [
              Icon(
                version.platform == 'ios'
                    ? Icons.phone_iphone
                    : Icons.android_rounded,
                color: version.isActive
                    ? AppColors.primaryColor
                    : AppColors.homeTextColor3,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${version.versionName} (${version.buildNumber})',
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (version.isForceUpdate)
                          _Tag('FORCED', AppColors.redTextColor),
                        if (!version.isActive)
                          _Tag('INACTIVE', AppColors.homeTextColor3),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Min supported build ${version.minSupportedBuild}'
                      '${version.releasedAt.isNotEmpty ? ' · ${version.releasedAt.split('T').first}' : ''}',
                      style: small,
                    ),
                    if (version.releaseNotes.isNotEmpty)
                      Text(
                        version.releaseNotes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                  ],
                ),
              ),
              Obx(
                () => controller.togglingId.value == version.id
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Switch(
                        value: version.isActive,
                        onChanged: (_) async {
                          final error = await controller.toggle(version);
                          if (error != null) {
                            Get.snackbar('Could not update', error);
                          }
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w700),
    ),
  );
}

class _VersionForm extends StatefulWidget {
  const _VersionForm({required this.controller, this.existing});

  final AppVersionAdminController controller;
  final AppVersionAdminModel? existing;

  @override
  State<_VersionForm> createState() => _VersionFormState();
}

class _VersionFormState extends State<_VersionForm> {
  final _formKey = GlobalKey<FormState>();
  late String _platform;
  late bool _force;
  late bool _active;
  late final TextEditingController _version;
  late final TextEditingController _build;
  late final TextEditingController _minBuild;
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late final TextEditingController _storeUrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _platform = e?.platform ?? 'android';
    _force = e?.isForceUpdate ?? false;
    _active = e?.isActive ?? true;
    _version = TextEditingController(text: e?.versionName ?? '');
    _build = TextEditingController(text: e == null ? '' : '${e.buildNumber}');
    _minBuild = TextEditingController(
      text: e == null ? '' : '${e.minSupportedBuild}',
    );
    _title = TextEditingController(text: e?.title ?? '');
    _notes = TextEditingController(text: e?.releaseNotes ?? '');
    _storeUrl = TextEditingController(text: e?.storeUrl ?? '');
  }

  @override
  void dispose() {
    for (final c in [_version, _build, _minBuild, _title, _notes, _storeUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);
    final error = await widget.controller.save({
      'platform': _platform,
      'version_name': _version.text.trim(),
      'build_number': _build.text.trim(),
      'min_supported_build': _minBuild.text.trim().isEmpty
          ? '0'
          : _minBuild.text.trim(),
      'is_force_update': _force ? '1' : '0',
      'is_active': _active ? '1' : '0',
      'title': _title.text.trim(),
      'release_notes': _notes.text.trim(),
      'store_url': _storeUrl.text.trim(),
    }, id: widget.existing?.id);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
      Get.snackbar(
        'Saved',
        widget.existing == null ? 'Release added' : 'Release updated',
      );
    } else {
      setState(() => _error = error);
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? _number(String? v, {bool required = true}) {
    if (v == null || v.trim().isEmpty) return required ? 'Required' : null;
    return int.tryParse(v.trim()) == null ? 'Whole number' : null;
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: AppColors.homeTextColor1);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.existing == null ? 'New release' : 'Edit release',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.homeTextColor1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'android', label: Text('Android')),
                    ButtonSegment(value: 'ios', label: Text('iOS')),
                  ],
                  selected: {_platform},
                  onSelectionChanged: (s) => setState(() => _platform = s.first),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _version,
                        style: style,
                        decoration: const InputDecoration(
                          labelText: 'Version name',
                          hintText: '1.2.0',
                        ),
                        validator: _required,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _build,
                        style: style,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Build number',
                          hintText: '12',
                        ),
                        validator: _number,
                      ),
                    ),
                  ],
                ),
                TextFormField(
                  controller: _minBuild,
                  style: style,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Min supported build',
                    helperText: 'Older builds must update. Leave empty for 0.',
                  ),
                  validator: (v) => _number(v, required: false),
                ),
                TextFormField(
                  controller: _storeUrl,
                  style: style,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Store URL',
                    hintText: 'https://play.google.com/store/apps/details?id=…',
                  ),
                  validator: (v) {
                    final r = _required(v);
                    if (r != null) return r;
                    final uri = Uri.tryParse(v!.trim());
                    return uri == null || !uri.hasScheme
                        ? 'Enter a full URL'
                        : null;
                  },
                ),
                TextFormField(
                  controller: _title,
                  style: style,
                  decoration: const InputDecoration(
                    labelText: 'Dialog title (optional)',
                  ),
                ),
                TextFormField(
                  controller: _notes,
                  style: style,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: "Release notes (what's new)",
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _force,
                  onChanged: (v) => setState(() => _force = v),
                  title: Text('Force update', style: style),
                  subtitle: Text(
                    'Everyone below this build must update',
                    style: TextStyle(color: AppColors.homeTextColor3),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                  title: Text('Active', style: style),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _error!,
                      style: TextStyle(color: AppColors.redTextColor),
                    ),
                  ),
                Obx(
                  () => FilledButton(
                    onPressed: widget.controller.isSaving.value
                        ? null
                        : _submit,
                    child: Text(
                      widget.controller.isSaving.value ? 'Saving…' : 'Save',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _platformLabel(String p) => switch (p) {
  'android' => 'Android',
  'ios' => 'iOS',
  _ => 'All',
};
