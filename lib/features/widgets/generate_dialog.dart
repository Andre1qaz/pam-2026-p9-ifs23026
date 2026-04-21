import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/motivation_provider.dart';
import '../../core/theme/app_theme.dart';

/// Dialog untuk input tema dan jumlah motivasi yang ingin di-generate.
/// Dialog tidak bisa ditutup saat proses generate sedang berjalan.
class GenerateDialog extends StatefulWidget {
  const GenerateDialog({super.key});

  @override
  State<GenerateDialog> createState() => _GenerateDialogState();
}

class _GenerateDialogState extends State<GenerateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _themeController = TextEditingController();
  final _totalController = TextEditingController();

  @override
  void dispose() {
    _themeController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<MotivationProvider>();
    final success = await provider.generate(
      _themeController.text.trim(),
      int.parse(_totalController.text.trim()),
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Motivasi berhasil di-generate!'),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      // Error ditampilkan di dalam dialog
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MotivationProvider>(
      builder: (context, provider, _) {
        return PopScope(
          // Cegah close dialog saat loading
          canPop: !provider.isGenerating,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.auto_awesome, color: AppTheme.primary, size: 22),
                SizedBox(width: 8),
                Text(
                  'Generate Motivasi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            content: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Masukkan tema dan jumlah motivasi yang ingin dibuat oleh AI.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  // Input Tema
                  TextFormField(
                    controller: _themeController,
                    enabled: !provider.isGenerating,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Tema Motivasi',
                      hintText: 'Contoh: belajar, kerja keras...',
                      prefixIcon: Icon(Icons.lightbulb_outline),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Tema tidak boleh kosong';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  // Input Jumlah
                  TextFormField(
                    controller: _totalController,
                    enabled: !provider.isGenerating,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Motivasi',
                      hintText: '1 – 10',
                      prefixIcon: Icon(Icons.format_list_numbered),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Jumlah tidak boleh kosong';
                      }
                      final n = int.tryParse(val.trim());
                      if (n == null) return 'Masukkan angka yang valid';
                      if (n < 1) return 'Minimal 1 motivasi';
                      if (n > 10) return 'Maksimal 10 motivasi';
                      return null;
                    },
                  ),

                  // Tampilkan error generate jika ada
                  if (provider.generateError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline,
                              color: Colors.red.shade600, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              provider.generateError!,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              // Tombol Cancel
              TextButton(
                onPressed:
                    provider.isGenerating ? null : () => Navigator.pop(context),
                child: const Text('Batal'),
              ),

              // Tombol Generate
              ElevatedButton(
                onPressed: provider.isGenerating ? null : _submit,
                child: provider.isGenerating
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Generate'),
              ),
            ],
          ),
        );
      },
    );
  }
}
