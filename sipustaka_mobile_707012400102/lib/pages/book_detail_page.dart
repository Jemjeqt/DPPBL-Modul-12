import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../cubits/loan_cubit.dart';
import '../models/book.dart';
import '../widgets/book_cover.dart';
import '../widgets/primary_button.dart';
import 'book_form_page.dart';
import 'login_page.dart';

class BookDetailPage extends StatefulWidget {
  final int bookId;

  const BookDetailPage({super.key, required this.bookId});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<BookCubit>().loadBookDetail(widget.bookId);
  }

  void _openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  Future<void> _borrow() async {
    if (!context.read<AuthCubit>().state.isLoggedIn) {
      _openLogin();
      return;
    }
    final success = await context.read<LoanCubit>().borrowBook(widget.bookId);
    if (success && mounted) {
      context.read<BookCubit>().loadBookDetail(widget.bookId);
    }
  }

  Future<void> _delete(Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus buku?'),
        content: Text('Buku "${book.judul}" akan dihapus permanen.'),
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

    final success = await context.read<BookCubit>().deleteBook(book.id);
    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthCubit>().state.isLoggedIn;

    return BlocBuilder<BookCubit, BookState>(
      builder: (context, state) {
        final matches = state.books.where((b) => b.id == widget.bookId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final book = matches.first;
        final inStock = book.stok > 0;

        return Scaffold(
          appBar: AppBar(
            actions: [
              if (isLoggedIn) ...[
                IconButton(
                  tooltip: 'Ubah buku',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BookFormPage(book: book)),
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus buku',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: state.isSaving ? null : () => _delete(book),
                ),
              ],
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookCover(book: book, width: 170),
                const SizedBox(height: 24),
                Text(
                  book.judul,
                  style: const TextStyle(
                    fontFamily: AppFonts.serif,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  book.penulis,
                  style: const TextStyle(
                    fontFamily: AppFonts.serif,
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 28),
                _RecordRow(
                  label: 'No. induk',
                  value: book.id.toString().padLeft(4, '0'),
                  isFirst: true,
                ),
                _RecordRow(label: 'Penerbit', value: book.penerbit),
                _RecordRow(
                  label: 'Tahun terbit',
                  value: book.tahunTerbit.toString(),
                ),
                _RecordRow(
                  label: 'Stok',
                  value: inStock ? '${book.stok} eksemplar' : 'habis',
                  valueColor: inStock ? AppColors.textDark : AppColors.danger,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  text: 'Pinjam buku',
                  isLoading: context.watch<LoanCubit>().state.isSaving,
                  onPressed: _borrow,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RecordRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isFirst;
  final Color valueColor;

  const _RecordRow({
    required this.label,
    required this.value,
    this.isFirst = false,
    this.valueColor = AppColors.textDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          top: isFirst
              ? const BorderSide(color: AppColors.line)
              : BorderSide.none,
          bottom: const BorderSide(color: AppColors.line),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textGrey)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: AppFonts.mono,
                fontSize: 14,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
