import 'package:debttrack/models/debt_transaction.dart';
import 'package:debttrack/providers/transaction_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key, this.transaction});

  final DebtTransaction? transaction;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _nominalController;
  late final TextEditingController _keteranganController;
  late final TextEditingController _tanggalController;
  String _jenis = 'Hutang';
  String _status = 'Belum Lunas';

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _namaController = TextEditingController(text: transaction?.nama ?? '');
    _nominalController = TextEditingController(
      text: transaction?.nominal.toStringAsFixed(0) ?? '',
    );
    _keteranganController =
        TextEditingController(text: transaction?.keterangan ?? '');
    _tanggalController = TextEditingController(
      text: transaction?.tanggal ??
          DateFormat('dd-MM-yyyy').format(DateTime.now()),
    );
    _jenis = transaction?.jenis ?? 'Hutang';
    _status = transaction?.status ?? 'Belum Lunas';
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nominalController.dispose();
    _keteranganController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.transaction != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Transaksi' : 'Tambah Transaksi'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            Card(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F2747), Color(0xFF173A63)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.edit_note_rounded,
                        color: Colors.white, size: 30),
                    const SizedBox(height: 14),
                    Text(
                      isEdit ? 'Perbarui transaksi' : 'Buat transaksi baru',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Isi data dengan jelas agar catatan tetap rapi, mudah dicari, dan enak dilihat di dashboard.',
                      style: TextStyle(
                        color: Color(0xFFE2E8F0),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionCard(
                    title: 'Informasi Utama',
                    subtitle: 'Data dasar transaksi yang paling sering dipakai.',
                    children: [
                      TextFormField(
                        controller: _namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama',
                          hintText: 'Contoh: Andi Pratama',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _jenis,
                        decoration: const InputDecoration(
                          labelText: 'Jenis transaksi',
                          prefixIcon: Icon(Icons.swap_horiz_rounded),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Hutang',
                            child: Text('Hutang'),
                          ),
                          DropdownMenuItem(
                            value: 'Piutang',
                            child: Text('Piutang'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _jenis = value ?? 'Hutang'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nominalController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Nominal',
                          hintText: 'Masukkan angka tanpa simbol',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nominal wajib diisi';
                          }
                          final parsed = double.tryParse(
                            value.replaceAll('.', '').replaceAll(',', ''),
                          );
                          if (parsed == null || parsed <= 0) {
                            return 'Nominal tidak valid';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Detail Transaksi',
                    subtitle: 'Tambahkan tanggal, keterangan, dan status penyelesaian.',
                    children: [
                      TextFormField(
                        controller: _tanggalController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal',
                          prefixIcon: Icon(Icons.date_range_outlined),
                        ),
                        onTap: () async {
                          final selected = await showDatePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                            initialDate: DateTime.now(),
                          );
                          if (selected != null) {
                            _tanggalController.text =
                                DateFormat('dd-MM-yyyy').format(selected);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _keteranganController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan',
                          hintText: 'Contoh: Pembayaran tahap pertama',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Keterangan wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          prefixIcon: Icon(Icons.verified_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Belum Lunas',
                            child: Text('Belum Lunas'),
                          ),
                          DropdownMenuItem(
                            value: 'Sudah Lunas',
                            child: Text('Sudah Lunas'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _status = value ?? 'Belum Lunas'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _save,
                    child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Transaksi'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TransactionProvider>();
    final nominal = double.parse(
      _nominalController.text.replaceAll('.', '').replaceAll(',', ''),
    );
    final transaction = DebtTransaction(
      id: widget.transaction?.id,
      nama: _namaController.text.trim(),
      jenis: _jenis,
      nominal: nominal,
      tanggal: _tanggalController.text,
      keterangan: _keteranganController.text.trim(),
      status: _status,
    );

    if (widget.transaction == null) {
      await provider.addTransaction(transaction);
    } else {
      await provider.updateTransaction(transaction);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
