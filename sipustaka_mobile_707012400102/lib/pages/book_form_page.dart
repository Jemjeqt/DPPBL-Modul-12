import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/book_cover.dart';
import '../widgets/primary_button.dart';

// Satu halaman untuk dua fungsi:
//   - book == null  -> TAMBAH buku (POST /api/books)
//   - book != null  -> UBAH buku   (PATCH /api/books/{id})
// Validasi klien sengaja hanya "wajib diisi"; aturan lain (tahun 4 digit,
// stok minimal 0) dijawab server dengan 422 dan tampil di SnackBar.

class BookFormPage extends StatefulWidget {
  final Book? book;

  const BookFormPage({super.key, this.book});

  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _penulisController;
  late final TextEditingController _penerbitController;
  late final TextEditingController _tahunController;
  late final TextEditingController _stokController;

  UploadFile? _newCover;
  bool _removeOldCover = false;

  bool get isEdit => widget.book != null;

  bool get _showOldCover =>
      isEdit && widget.book!.hasCover && !_removeOldCover && _newCover == null;

  @override
  void initState() {
    super.initState();
    final book = widget.book;
    _judulController = TextEditingController(text: book?.judul ?? '');
    _penulisController = TextEditingController(text: book?.penulis ?? '');
    _penerbitController = TextEditingController(text: book?.penerbit ?? '');
    _tahunController = TextEditingController(
      text: book == null ? '' : book.tahunTerbit.toString(),
    );
    _stokController = TextEditingController(
      text: book == null ? '' : book.stok.toString(),
    );
  }

  @override
  void dispose() {
    _judulController.dispose();
    _penulisController.dispose();
    _penerbitController.dispose();
    _tahunController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picked = await FilePicker.pickFile(type: FileType.any);
    if (picked == null) return;

    if (!allowedCoverExtensions.contains(fileExtension(picked.name))) {
      showMessage('Sampul harus berformat jpg, jpeg, atau png', isError: true);
      return;
    }

    final bytes = await picked.readAsBytes();
    if (bytes.length > maxCoverSize) {
      showMessage('Ukuran sampul maksimal 2 MB', isError: true);
      return;
    }

    setState(() => _newCover = UploadFile(name: picked.name, bytes: bytes));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final fields = {
      'judul': _judulController.text.trim(),
      'penulis': _penulisController.text.trim(),
      'penerbit': _penerbitController.text.trim(),
      'tahun_terbit': _tahunController.text.trim(),
      'stok': _stokController.text.trim(),
    };
    final bookCubit = context.read<BookCubit>();

    final bool success;
    if (isEdit) {
      success = await bookCubit.updateBook(
        widget.book!.id,
        fields,
        cover: _newCover,
        removeCover: _removeOldCover && _newCover == null,
      );
    } else {
      success = await bookCubit.createBook(fields, cover: _newCover);
    }

    if (success && mounted) Navigator.pop(context);
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah buku' : 'Tambah buku')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  AppTextField(
                    controller: _judulController,
                    label: 'Judul',
                    validator: (v) => _required(v, 'Judul'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _penulisController,
                    label: 'Penulis',
                    validator: (v) => _required(v, 'Penulis'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _penerbitController,
                    label: 'Penerbit',
                    validator: (v) => _required(v, 'Penerbit'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _tahunController,
                    label: 'Tahun terbit',
                    keyboardType: TextInputType.number,
                    validator: (v) => _required(v, 'Tahun terbit'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _stokController,
                    label: 'Stok',
                    keyboardType: TextInputType.number,
                    validator: (v) => _required(v, 'Stok'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildCoverCard(),
              const SizedBox(height: 28),
              BlocBuilder<BookCubit, BookState>(
                builder: (context, state) {
                  return PrimaryButton(
                    text: isEdit ? 'Simpan perubahan' : 'Simpan buku',
                    isLoading: state.isSaving,
                    onPressed: _save,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverCard() {
    final hasCover = _newCover != null || _showOldCover;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Sampul',
          style: TextStyle(
            fontFamily: AppFonts.serif,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Opsional. Format jpg, jpeg, atau png, maksimal 2 MB.',
          style: TextStyle(color: AppColors.textGrey),
        ),
        const SizedBox(height: 16),
        if (_newCover != null)
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.memory(
                  _newCover!.bytes,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_newCover!.name}, ${_newCover!.sizeText}',
                style: const TextStyle(
                  fontFamily: AppFonts.mono,
                  fontSize: 12,
                  color: AppColors.textGrey,
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _newCover = null),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Batal pilih'),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              ),
            ],
          )
        else if (_showOldCover)
          Column(
            children: [
              BookCover(book: widget.book!, width: 120),
              TextButton.icon(
                onPressed: () => setState(() => _removeOldCover = true),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus sampul'),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              ),
            ],
          ),
        if (hasCover) const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _pickCover,
          child: Text(hasCover ? 'Ganti sampul' : 'Pilih sampul'),
        ),
      ],
    );
  }
}
