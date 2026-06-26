import 'package:debttrack/models/debt_transaction.dart';
import 'package:debttrack/providers/transaction_provider.dart';
import 'package:debttrack/screens/transaction_detail_screen.dart';
import 'package:debttrack/screens/transaction_form_screen.dart';
import 'package:debttrack/screens/transactions_screen.dart';
import 'package:debttrack/widgets/summary_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 260,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          actions: [
            IconButton(
              tooltip: 'Muat ulang data',
              onPressed: provider.isLoading
                  ? null
                  : () => context.read<TransactionProvider>().loadTransactions(),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            titlePadding:
                const EdgeInsetsDirectional.only(start: 20, bottom: 14),
            title: const Text('DebtTrack'),
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF7FAFF), Color(0xFFE8EEF7)],
                ),
              ),
              child: const Stack(
                children: [
                  Positioned(
                    top: -30,
                    right: -20,
                    child: _GlowBlob(
                      color: Color(0x1A0F766E),
                      size: 140,
                    ),
                  ),
                  Positioned(
                    bottom: -20,
                    left: -10,
                    child: _GlowBlob(
                      color: Color(0x140F2747),
                      size: 120,
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 18, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _Badge(text: 'Tersimpan lokal di perangkat'),
                          SizedBox(height: 4),
                          Text(
                            'Ikhtisar keuangan yang lebih jelas, tenang, dan siap dipresentasikan.',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 24,
                              height: 1.05,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Pantau hutang, piutang, dan penyelesaian transaksi dalam satu tampilan yang bersih.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              _Badge(text: 'Cepat'),
                              SizedBox(width: 8),
                              _Badge(text: 'Rapi'),
                            ],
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
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate(
              [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 520;
                    final cardWidth =
                        isWide ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: SummaryCard(
                            title: 'Total Hutang',
                            value: provider.formatNominal(provider.totalHutang),
                            icon: Icons.trending_up_rounded,
                            color: const Color(0xFFB91C1C),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: SummaryCard(
                            title: 'Total Piutang',
                            value: provider.formatNominal(provider.totalPiutang),
                            icon: Icons.trending_down_rounded,
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: SummaryCard(
                            title: 'Sudah Lunas',
                            value: provider.formatNominal(provider.totalLunas),
                            icon: Icons.check_circle_outline_rounded,
                            color: const Color(0xFF1D4ED8),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: SummaryCard(
                            title: 'Total Transaksi',
                            value: provider.totalTransaksi.toString(),
                            icon: Icons.receipt_long_outlined,
                            color: const Color(0xFF0F2747),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Aksi Cepat',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _QuickActionTile(
                          icon: Icons.add_circle_outline_rounded,
                          title: 'Tambah transaksi',
                          subtitle: 'Catat hutang atau piutang baru dengan cepat.',
                          onTap: () => _openForm(context),
                        ),
                        const SizedBox(height: 10),
                        _QuickActionTile(
                          icon: Icons.manage_search_rounded,
                          title: 'Cari dan filter data',
                          subtitle: 'Gunakan riwayat untuk menemukan transaksi.',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const TransactionsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Transaksi Terbaru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TransactionsScreen(),
                          ),
                        );
                      },
                      child: const Text('Lihat semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.recentTransactions.isEmpty)
                  const _EmptyState()
                else
                  ...provider.recentTransactions.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RecentTile(item: item),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openForm(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF334155),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2747).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: const Color(0xFF0F2747)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_outlined, size: 44, color: Color(0xFF94A3B8)),
          SizedBox(height: 12),
          Text(
            'Belum ada transaksi',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          SizedBox(height: 6),
          Text(
            'Tambahkan data pertama agar ringkasan keuangan langsung terisi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.item});

  final DebtTransaction item;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TransactionProvider>();
    final isHutang = item.jenis == 'Hutang';
    final color =
        isHutang ? const Color(0xFFB91C1C) : const Color(0xFF0F766E);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TransactionDetailScreen(transaction: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withOpacity(0.09),
                child: Icon(
                  isHutang
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: color,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nama,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.jenis} · ${item.tanggal}',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rp ${provider.formatNominal(item.nominal)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
