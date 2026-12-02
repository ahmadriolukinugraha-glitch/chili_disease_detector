import 'package:flutter/material.dart';

import '../../data/models/detection_model.dart';
import '../../data/services/detection_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<DetectionResult> _histories = [];
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _errorMessage;

  bool _isSelectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _fetchHistories();
  }

  String _formatDateTime(String rawDate) {
    try {
      final dt = DateTime.parse(rawDate).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      final day = dt.day.toString().padLeft(2, '0');
      final month = months[dt.month - 1];
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$day $month $year • $hour:$minute';
    } catch (_) {
      return rawDate;
    }
  }

  Future<void> _fetchHistories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await DetectionService.getMyHistories();
      if (!mounted) return;
      setState(() {
        _histories = data;
        _selectedIds.removeWhere((id) => !data.any((item) => item.id == id));
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
        _isSelectionMode = true;
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      if (_selectedIds.length == _histories.length) {
        _selectedIds.clear();
        _isSelectionMode = false;
      } else {
        _selectedIds.addAll(_histories.map((e) => e.id));
        _isSelectionMode = true;
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  Future<void> _confirmAndDeleteSelected() async {
    if (_selectedIds.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Riwayat Terpilih',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Yakin ingin menghapus ${_selectedIds.length} riwayat yang dipilih?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD84315),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      final count = _selectedIds.length;
      await DetectionService.deleteSelectedHistories(_selectedIds.toList());
      if (!mounted) return;

      setState(() {
        _histories.removeWhere((item) => _selectedIds.contains(item.id));
        _selectedIds.clear();
        _isSelectionMode = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$count riwayat berhasil dihapus'),
          backgroundColor: const Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: const Color(0xFFD84315),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _confirmAndDeleteAll() async {
    if (_histories.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Semua Riwayat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Semua riwayat pemindaian Anda akan dihapus secara permanen. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD84315),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await DetectionService.deleteAllHistories();
      if (!mounted) return;

      setState(() {
        _histories.clear();
        _selectedIds.clear();
        _isSelectionMode = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Semua riwayat berhasil dihapus'),
          backgroundColor: const Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: const Color(0xFFD84315),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _showDetailModal(DetectionResult item) {
    final isHealthy = item.classLabel.toLowerCase().contains('healthy');
    final accentColor = isHealthy
        ? const Color(0xFF2E7D32)
        : const Color(0xFFD84315);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        maxChildSize: 0.9,
        minChildSize: 0.45,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4.5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                item.fullImageUrl,
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 140,
                  color: const Color(0xFFE8F5E9),
                  child: const Icon(
                    Icons.eco_rounded,
                    size: 54,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.displayName,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Akurasi ${item.confidence.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (item.detectedAt != null) ...[
              const SizedBox(height: 4),
              Text(
                'Dipindai pada: ${_formatDateTime(item.detectedAt!)}',
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
              ),
            ],
            const Divider(height: 24),
            _buildModalBlock(
              Icons.search_rounded,
              'Gejala & Deskripsi',
              item.description,
              Colors.blueGrey,
            ),
            const SizedBox(height: 12),
            _buildModalBlock(
              Icons.healing_rounded,
              'Langkah Penanganan',
              item.treatmentSteps,
              const Color(0xFFD84315),
            ),
            const SizedBox(height: 12),
            _buildModalBlock(
              Icons.shield_outlined,
              'Tips Pencegahan',
              item.preventionTips,
              const Color(0xFF2E7D32),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModalBlock(
    IconData icon,
    String title,
    String content,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF455A64),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Stack(
              children: [
                Column(
                  children: [
                    // Custom Header Modern (Normal vs Selection Mode)
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 14, 14, 18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _isSelectionMode
                              ? [
                                  const Color(0xFF144618),
                                  const Color(0xFF2E7D32),
                                ]
                              : [
                                  const Color(0xFF1B5E20),
                                  const Color(0xFF388E3C),
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(26),
                          bottomRight: Radius.circular(26),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x261B5E20),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.15),
                            ),
                            icon: Icon(
                              _isSelectionMode
                                  ? Icons.close_rounded
                                  : Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                            onPressed: _isSelectionMode
                                ? (_isDeleting ? null : _exitSelectionMode)
                                : () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isSelectionMode
                                      ? '${_selectedIds.length} Item Dipilih'
                                      : 'Riwayat Deteksi',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _isSelectionMode
                                      ? 'Ketuk kartu untuk memilih'
                                      : '${_histories.length} catatan pemindaian tersimpan',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_isSelectionMode) ...[
                            IconButton(
                              tooltip: _selectedIds.length == _histories.length
                                  ? 'Batal Pilih Semua'
                                  : 'Pilih Semua',
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.15),
                              ),
                              icon: Icon(
                                _selectedIds.length == _histories.length
                                    ? Icons.deselect_rounded
                                    : Icons.select_all_rounded,
                                color: Colors.white,
                              ),
                              onPressed: _isDeleting ? null : _toggleSelectAll,
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: 'Hapus Terpilih',
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0xFFD84315),
                              ),
                              icon: const Icon(
                                Icons.delete_rounded,
                                color: Colors.white,
                              ),
                              onPressed: _isDeleting
                                  ? null
                                  : _confirmAndDeleteSelected,
                            ),
                          ] else ...[
                            if (_histories.isNotEmpty)
                              IconButton(
                                tooltip: 'Pilih Beberapa',
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(
                                    0.15,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.checklist_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: () =>
                                    setState(() => _isSelectionMode = true),
                              ),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: 'Muat Ulang',
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.15),
                              ),
                              icon: const Icon(
                                Icons.refresh_rounded,
                                color: Colors.white,
                              ),
                              onPressed: _fetchHistories,
                            ),
                            if (_histories.isNotEmpty) ...[
                              const SizedBox(width: 4),
                              PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert_rounded,
                                  color: Colors.white,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                onSelected: (value) {
                                  if (value == 'delete_all') {
                                    _confirmAndDeleteAll();
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                    value: 'delete_all',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_forever_rounded,
                                          color: Color(0xFFD84315),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Hapus Semua Riwayat',
                                          style: TextStyle(
                                            color: Color(0xFFD84315),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),

                    // Daftar Riwayat
                    Expanded(child: _buildBody()),
                  ],
                ),
                if (_isDeleting)
                  Container(
                    color: Colors.black26,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2E7D32),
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

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
      );
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 52, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _fetchHistories,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_histories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.history_toggle_off_rounded,
                size: 48,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Belum Ada Riwayat',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hasil pemindaian daun cabai Anda akan muncul di sini',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _histories.length,
      itemBuilder: (context, index) {
        final item = _histories[index];
        final isSelected = _selectedIds.contains(item.id);
        final isHealthy = item.classLabel.toLowerCase().contains('healthy');
        final statusColor = isHealthy
            ? const Color(0xFF2E7D32)
            : const Color(0xFFD84315);
        final statusBg = isHealthy
            ? const Color(0xFFE8F5E9)
            : const Color(0xFFFBE9E7);

        return GestureDetector(
          onTap: () {
            if (_isSelectionMode) {
              _toggleSelection(item.id);
            } else {
              _showDetailModal(item);
            }
          },
          onLongPress: () => _toggleSelection(item.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF2E7D32)
                    : Colors.transparent,
                width: 1.6,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                if (_isSelectionMode)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Checkbox(
                      value: isSelected,
                      activeColor: const Color(0xFF2E7D32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onChanged: (_) => _toggleSelection(item.id),
                    ),
                  ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    item.fullImageUrl,
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 68,
                      height: 68,
                      color: const Color(0xFFE8F5E9),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: Color(0xFF2E7D32),
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.displayName,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263238),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Akurasi ${item.confidence.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                      if (item.detectedAt != null) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _formatDateTime(item.detectedAt!),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (!_isSelectionMode)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey.shade400,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
