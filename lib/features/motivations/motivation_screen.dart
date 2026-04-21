import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/motivation_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_notifier.dart';
import '../widgets/motivation_card.dart';
import '../widgets/generate_dialog.dart';

/// Halaman utama aplikasi setelah login.
/// Menampilkan daftar motivasi dengan infinite scroll dan
/// floating button untuk membuka dialog generate.
class MotivationScreen extends StatefulWidget {
  const MotivationScreen({super.key});

  @override
  State<MotivationScreen> createState() => _MotivationScreenState();
}

class _MotivationScreenState extends State<MotivationScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Fetch awal saat screen pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MotivationProvider>().fetchMotivations();
    });

    // Listener untuk infinite scroll
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<MotivationProvider>().fetchMotivations();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _openGenerateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const GenerateDialog(),
    );
  }

  Future<void> _handleRefresh() async {
    final provider = context.read<MotivationProvider>();
    provider.reset();
    await provider.fetchMotivations();
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
              context.read<MotivationProvider>().reset();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<MotivationProvider>();
    final themeNotifier = context.watch<ThemeNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delcom Motivation',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Halo, ${auth.currentUser?.displayName ?? ''}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          // Toggle dark/light mode
          IconButton(
            icon: Icon(
              themeNotifier.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'Ganti Tema',
            onPressed: themeNotifier.toggleTheme,
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Keluar',
            onPressed: _showLogoutDialog,
          ),
        ],
      ),

      // FAB Generate
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openGenerateDialog,
        icon: const Icon(Icons.auto_awesome),
        label: const Text(
          'Generate',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),

      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _handleRefresh,
            color: AppTheme.primary,
            child: _buildBody(provider),
          ),

          // Overlay loading saat generate sedang berjalan
          if (provider.isGenerating)
            Container(
              color: Colors.black.withValues(alpha: 0.4),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'AI sedang membuat motivasi...',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(MotivationProvider provider) {
    // State: error saat fetch pertama dan belum ada data
    if (provider.errorMessage != null && provider.motivations.isEmpty) {
      return _buildErrorState(provider);
    }

    // State: loading awal (shimmer)
    if (provider.isLoading && provider.motivations.isEmpty) {
      return _buildShimmerLoading();
    }

    // State: data kosong
    if (!provider.isLoading && provider.motivations.isEmpty) {
      return _buildEmptyState();
    }

    // State: ada data
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(top: 8, bottom: 120),
      itemCount: provider.motivations.length + 1,
      itemBuilder: (context, index) {
        if (index < provider.motivations.length) {
          return MotivationCard(
            motivation: provider.motivations[index],
            number: index + 1,
          );
        } else {
          // Footer: loading lebih / end of list
          if (provider.isLoading) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
            );
          } else if (!provider.hasMore) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  '— Semua ${provider.motivations.length} motivasi telah dimuat —',
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }
      },
    );
  }

  // ── State Widgets ────────────────────────────────────────────────

  Widget _buildShimmerLoading() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Shimmer.fromColors(
          baseColor: isDark
              ? const Color(0xFF1E293B)
              : const Color(0xFFE2E8F0),
          highlightColor: isDark
              ? const Color(0xFF334155)
              : const Color(0xFFF8FAFC),
          child: Container(
            height: 110,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Motivasi',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tekan tombol Generate untuk membuat\nmotivasi pertama Anda!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openGenerateDialog,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generate Sekarang'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(MotivationProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded,
                size: 72, color: Colors.red.shade300),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Data',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _handleRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
