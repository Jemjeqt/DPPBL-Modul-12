import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/product_cubit.dart';
import '../cubits/product_state.dart';
import '../models/product.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/product_photo.dart';

// Satu halaman untuk dua fungsi:
//   - product == null -> TAMBAH produk (POST /products)
//   - product != null -> UBAH produk   (PATCH /products/{id})
// Validasi klien hanya "wajib diisi"; aturan lain (harga angka, stok
// bilangan bulat) dijawab server dengan 422 dan tampil di SnackBar.

class ProductFormPage extends StatefulWidget {
  final Product? product;

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _categoryController;

  UploadFile? _newImage;
  bool _removeOldImage = false;

  bool get isEdit => widget.product != null;

  bool get _showOldImage =>
      isEdit &&
      widget.product!.imageUrl != null &&
      !_removeOldImage &&
      _newImage == null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.round().toString(),
    );
    _stockController = TextEditingController(
      text: product == null ? '' : product.stock.toString(),
    );
    _categoryController = TextEditingController(text: product?.category ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await FilePicker.pickFile(type: FileType.any);
    if (picked == null) return;

    if (!allowedImageExtensions.contains(fileExtension(picked.name))) {
      showMessage('Gambar harus berformat jpg, jpeg, atau png', isError: true);
      return;
    }

    final bytes = await picked.readAsBytes();
    if (bytes.length > maxImageSize) {
      showMessage('Ukuran gambar maksimal 5 MB', isError: true);
      return;
    }

    setState(() => _newImage = UploadFile(name: picked.name, bytes: bytes));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final fields = {
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': _priceController.text.trim(),
      'stock': _stockController.text.trim(),
      'category': _categoryController.text.trim(),
    };
    final productCubit = context.read<ProductCubit>();

    final bool success;
    if (isEdit) {
      success = await productCubit.updateProduct(
        widget.product!.id,
        fields,
        image: _newImage,
        removeImage: _removeOldImage && _newImage == null,
      );
    } else {
      success = await productCubit.createProduct(fields, image: _newImage);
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
      appBar: AppBar(title: Text(isEdit ? 'Ubah produk' : 'Tambah produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Nama produk',
                validator: (v) => _required(v, 'Nama produk'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _descriptionController,
                label: 'Deskripsi',
                maxLines: 3,
                validator: (v) => _required(v, 'Deskripsi'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _categoryController,
                label: 'Kategori',
                validator: (v) => _required(v, 'Kategori'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _priceController,
                label: 'Harga (Rp)',
                keyboardType: TextInputType.number,
                validator: (v) => _required(v, 'Harga'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _stockController,
                label: 'Stok',
                keyboardType: TextInputType.number,
                validator: (v) => _required(v, 'Stok'),
              ),
              const SizedBox(height: 28),
              _buildImageSection(),
              const SizedBox(height: 28),
              BlocBuilder<ProductCubit, ProductState>(
                builder: (context, state) {
                  return PrimaryButton(
                    text: isEdit ? 'Simpan perubahan' : 'Simpan produk',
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

  Widget _buildImageSection() {
    final hasImage = _newImage != null || _showOldImage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Foto produk',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.tinta,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Opsional. Format jpg, jpeg, atau png, maksimal 5 MB.',
          style: TextStyle(color: AppColors.abu),
        ),
        const SizedBox(height: 16),
        if (_newImage != null)
          Column(
            children: [
              ClipOval(
                child: Image.memory(
                  _newImage!.bytes,
                  width: 180,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_newImage!.name}, ${_newImage!.sizeText}',
                style: const TextStyle(fontSize: 12, color: AppColors.abu),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _newImage = null),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Batal pilih'),
                style: TextButton.styleFrom(foregroundColor: AppColors.merah),
              ),
            ],
          )
        else if (_showOldImage)
          Column(
            children: [
              ProductPhoto(product: widget.product!, size: 140),
              TextButton.icon(
                onPressed: () => setState(() => _removeOldImage = true),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus foto'),
                style: TextButton.styleFrom(foregroundColor: AppColors.merah),
              ),
            ],
          ),
        if (hasImage) const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _pickImage,
          child: Text(hasImage ? 'Ganti foto' : 'Pilih foto'),
        ),
      ],
    );
  }
}
