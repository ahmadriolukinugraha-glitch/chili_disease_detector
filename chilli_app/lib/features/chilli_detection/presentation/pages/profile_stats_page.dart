import 'package:flutter/material.dart';

import '../../../../core/storage/token_storage.dart';
import '../../../auth/data/auth_service.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../data/models/detection_model.dart';
import '../../data/services/detection_service.dart';
import 'history_page.dart';

class ProfileStatsPage extends StatefulWidget {
  const ProfileStatsPage({super.key});

  @override
  State<ProfileStatsPage> createState() => _ProfileStatsPageState();
}

class _ProfileStatsPageState extends State<ProfileStatsPage> {
  String _farmerName = 'Petani';
  List<DetectionResult> _histories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final name = await TokenStorage.getUserName();
      final data = await DetectionService.getMyHistories();
      if (!mounted) return;
      setState(() {
        if (name != null && name.isNotEmpty) _farmerName = name;
        _histories = data;
      });
    } catch (_) {
      // Tetap tampilkan profil meski riwayat gagal dimuat
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalScans = _histories.length;
    final healthyCount = _histories
        .where((e) => e.classLabel.toLowerCase().contains('healthy'))
        .length;
    final diseasedCount = totalScans - healthyCount;
    final healthyPercent = totalScans == 0
        ? 0.0
        : (healthyCount / totalScans) * 100;

    // Hitung distribusi setiap jenis penyakit/kondisi
    final Map<String, int> distribution = {};
    for (final item in _histories) {
      distribution[item.displayName] =
          (distribution[item.displayName] ?? 0) + 1;
    }
    final sortedEntries = distribution.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                // Header Profil
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 14, 16, 24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF388E3C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.15),
                            ),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Profil & Statistik Lahan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                          _farmerName[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _farmerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Akun Petani Terdaftar',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Konten Statistik
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF2E7D32),
                          ),
                        )
                      : RefreshIndicator(
                          color: const Color(0xFF2E7D32),
                          onRefresh: _loadData,
                          child: ListView(
                            padding: const EdgeInsets.all(18),
                            children: [
                              // 3 Kartu Ringkasan Angka
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      label: 'Total Scan',
                                      value: '$totalScans',
                                      icon: Icons.document_scanner_rounded,
                                      color: const Color(0xFF1565C0),
                                      bg: const Color(0xFFE3F2FD),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _buildStatCard(
                                      label: 'Daun Sehat',
                                      value: '$healthyCount',
                                      icon: Icons.check_circle_rounded,
                                      color: const Color(0xFF2E7D32),
                                      bg: const Color(0xFFE8F5E9),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _buildStatCard(
                                      label: 'Terinfeksi',
                                      value: '$diseasedCount',
                                      icon: Icons.warning_rounded,
                                      color: const Color(0xFFD84315),
                                      bg: const Color(0xFFFBE9E7),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Kartu Indeks Kesehatan Tanaman
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0A000000),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Tingkat Kesehatan Tanaman',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: Color(0xFF263238),
                                          ),
                                        ),
                                        Text(
                                          '${healthyPercent.toStringAsFixed(0)}%',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Color(0xFF2E7D32),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: LinearProgressIndicator(
                                        value: totalScans == 0
                                            ? 0
                                            : healthyCount / totalScans,
                                        minHeight: 10,
                                        backgroundColor: const Color(
                                          0xFFFBE9E7,
                                        ),
                                        color: const Color(0xFF2E7D32),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      totalScans == 0
                                          ? 'Belum ada data pemindaian untuk dianalisis.'
                                          : 'Rasio daun sehat dibanding total daun cabai yang telah diperiksa.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Rincian Penyakit Terdeteksi
                              if (sortedEntries.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x0A000000),
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Rincian Hasil Pemindaian',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF263238),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ...sortedEntries.map((entry) {
                                        final isHealthyItem = entry.key
                                            .toLowerCase()
                                            .contains('sehat');
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                isHealthyItem
                                                    ? Icons.eco_rounded
                                                    : Icons.bug_report_rounded,
                                                size: 18,
                                                color: isHealthyItem
                                                    ? const Color(0xFF2E7D32)
                                                    : const Color(0xFFD84315),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  entry.key,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFF4F7F4,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  '${entry.value}x',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12.5,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Tombol Lihat Semua Riwayat & Keluar
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const HistoryPage(),
                                    ),
                                  );
                                  _loadData();
                                },
                                icon: const Icon(Icons.history_rounded),
                                label: const Text(
                                  'Buka Daftar Riwayat Lengkap',
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF2E7D32),
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFF2E7D32),
                                    width: 1.4,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: _handleLogout,
                                icon: const Icon(Icons.logout_rounded),
                                label: const Text('Keluar dari Akun'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFBE9E7),
                                  foregroundColor: const Color(0xFFD84315),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ],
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

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
