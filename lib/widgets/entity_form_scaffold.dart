import 'package:flutter/material.dart';

class EntityFormScaffold extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final bool dirty;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final List<Widget> children;
  final Widget? deleteAction;

  const EntityFormScaffold({
    super.key,
    required this.title,
    required this.formKey,
    required this.dirty,
    required this.saving,
    required this.onSave,
    required this.onCancel,
    required this.children,
    this.deleteAction,
  });

  static Future<bool> confirmDiscardChanges(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выйти без сохранения?'),
        content: const Text(
          'Введённые изменения будут потеряны.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Остаться'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    return leave == true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !dirty && !saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (saving) return;
        final leave = await confirmDiscardChanges(context);
        if (leave && context.mounted) {
          onCancel();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (deleteAction != null) deleteAction!,
            const SizedBox(width: 8),
          ],
        ),
        body: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...children,
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: saving
                              ? null
                              : () async {
                                  if (!dirty) {
                                    onCancel();
                                    return;
                                  }
                                  final leave =
                                      await confirmDiscardChanges(context);
                                  if (leave && context.mounted) {
                                    onCancel();
                                  }
                                },
                          child: const Text('Отмена'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: saving ? null : onSave,
                          icon: saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(saving ? 'Сохранение...' : 'Сохранить'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}