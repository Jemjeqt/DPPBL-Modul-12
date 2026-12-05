import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../models/user.dart';
import '../widgets/book_card.dart';
import '../widgets/info_view.dart';
import 'book_detail_page.dart';
import 'book_form_page.dart';
import 'loans_page.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  void _openAddBook(BuildContext context) {
    if (!context.read<AuthCubit>().state.isLoggedIn) {
      _openLogin(context);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookFormPage()),
    );
  }

  void _openLoans(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoansPage()),
    );
  }

  void _showProfile(BuildContext context, User user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontFamily: AppFonts.serif,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                user.email,
                style: const TextStyle(
                  fontFamily: AppFonts.mono,
                  fontSize: 13,
                  color: AppColors.textGrey,
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.read<AuthCubit>().logout();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                ),
                child: const Text('Keluar dari akun'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            return BlocBuilder<BookCubit, BookState>(
              builder: (context, bookState) {
                return RefreshIndicator(
                  onRefresh: context.read<BookCubit>().loadBooks,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: _buildMasthead(context, authState, bookState),
                      ),
                      ..._buildBody(context, bookState),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMasthead(
    BuildContext context,
    AuthState authState,
    BookState bookState,
  ) {
    final user = authState.user;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'SiPustaka',
                  style: TextStyle(
                    fontFamily: AppFonts.serif,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (user != null) ...[
                TextButton(
                  onPressed: () => _openLoans(context),
                  child: const Text('Peminjaman'),
                ),
                TextButton(
                  onPressed: () => _showProfile(context, user),
                  child: const Text('Akun'),
                ),
              ] else if (!authState.isChecking)
                TextButton(
                  onPressed: () => _openLogin(context),
                  child: const Text('Masuk'),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(height: 2, color: AppColors.textDark),
          ),
          const SizedBox(height: 20),
          const Text(
            'Koleksi',
            style: TextStyle(
              fontFamily: AppFonts.serif,
              fontSize: 44,
              fontWeight: FontWeight.w700,
              height: 1,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${bookState.books.length} judul',
                  style: const TextStyle(
                    fontFamily: AppFonts.mono,
                    fontSize: 13,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _openAddBook(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah buku'),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, BookState state) {
    final bookCubit = context.read<BookCubit>();

    if (state.isLoading && state.books.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.errorText != null && state.books.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: InfoView(
            title: 'Gagal terhubung ke server',
            subtitle: state.errorText!,
            buttonText: 'Coba lagi',
            onPressed: bookCubit.loadBooks,
          ),
        ),
      ];
    }

    if (state.books.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: InfoView(
            title: 'Belum ada buku',
            subtitle: 'Tambahkan buku pertama lewat tombol "Tambah buku".',
          ),
        ),
      ];
    }

    final cellWidth = (MediaQuery.sizeOf(context).width - 40 - 16) / 2;

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 24,
            mainAxisExtent: cellWidth * 1.5 + 104,
          ),
          itemCount: state.books.length,
          itemBuilder: (context, index) {
            final book = state.books[index];
            return BookCard(
              book: book,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookDetailPage(bookId: book.id),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }
}
