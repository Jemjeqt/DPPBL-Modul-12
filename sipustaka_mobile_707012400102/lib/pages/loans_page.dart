import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/loan_state.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';
import '../widgets/book_cover.dart';
import '../widgets/info_view.dart';

class LoansPage extends StatefulWidget {
  const LoansPage({super.key});

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  @override
  void initState() {
    super.initState();
    context.read<LoanCubit>().loadLoans();
  }

  Future<void> _return(Loan loan) async {
    final success = await context.read<LoanCubit>().returnLoan(loan.id);
    if (success && mounted) context.read<BookCubit>().loadBooks();
  }

  Future<void> _delete(Loan loan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus peminjaman?'),
        content: const Text('Catatan peminjaman ini akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<LoanCubit>().deleteLoan(loan.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman saya')),
      body: BlocBuilder<LoanCubit, LoanState>(
        builder: (context, state) {
          final loanCubit = context.read<LoanCubit>();

          if (state.isLoading && state.loans.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorText != null && state.loans.isEmpty) {
            return InfoView(
              title: 'Gagal terhubung ke server',
              subtitle: state.errorText!,
              buttonText: 'Coba lagi',
              onPressed: loanCubit.loadLoans,
            );
          }
          if (state.loans.isEmpty) {
            return RefreshIndicator(
              onRefresh: loanCubit.loadLoans,
              child: ListView(
                children: const [
                  SizedBox(height: 40),
                  InfoView(
                    title: 'Belum ada peminjaman',
                    subtitle: 'Pinjam buku dari halaman detail buku.',
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: loanCubit.loadLoans,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              itemCount: state.loans.length,
              itemBuilder: (context, index) {
                final loan = state.loans[index];
                return _LoanRow(
                  loan: loan,
                  isBusy: state.isSaving,
                  onReturn: () => _return(loan),
                  onDelete: () => _delete(loan),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _LoanRow extends StatelessWidget {
  final Loan loan;
  final bool isBusy;
  final VoidCallback onReturn;
  final VoidCallback onDelete;

  const _LoanRow({
    required this.loan,
    required this.isBusy,
    required this.onReturn,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final book = loan.book;
    final statusColor = loan.isReturned
        ? AppColors.textGrey
        : AppColors.primary;
    const mono = TextStyle(
      fontFamily: AppFonts.mono,
      fontSize: 12,
      color: AppColors.textGrey,
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (book != null) ...[
                BookCover(book: book, width: 56),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book?.judul ?? 'Buku #${loan.bookId}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppFonts.serif,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'pinjam   ${formatTanggal(loan.tanggalPinjam)}',
                      style: mono,
                    ),
                    if (loan.tanggalKembali != null)
                      Text(
                        'kembali  ${formatTanggal(loan.tanggalKembali)}',
                        style: mono,
                      ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: statusColor),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        loan.status,
                        style: TextStyle(
                          fontFamily: AppFonts.mono,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (!loan.isReturned)
                TextButton(
                  onPressed: isBusy ? null : onReturn,
                  child: const Text('Kembalikan'),
                ),
              TextButton(
                onPressed: isBusy ? null : onDelete,
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Hapus'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
