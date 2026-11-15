import 'dart:io';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class DestinationFormPage extends StatefulWidget {
  final DestinationModel? destination;
  const DestinationFormPage({super.key, this.destination});

  @override
  State<DestinationFormPage> createState() => _DestinationFormPageState();
}

class _DestinationFormPageState extends State<DestinationFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameArController;
  late TextEditingController _nameIdController;
  late TextEditingController _descIdController;
  late TextEditingController _typeController;
  late TextEditingController _cityController;
  late TextEditingController _countryController;
  late TextEditingController _priceController;
  late TextEditingController _currencyController;
  
  bool _isActive = true;
  bool _isFeatured = false;
  File? _imageFile;
  bool _isUploadingImage = false;

  bool get isEditMode => widget.destination != null;

  @override
  void initState() {
    super.initState();
    _nameArController = TextEditingController(text: widget.destination?.nameAr ?? '');
    _nameIdController = TextEditingController(text: widget.destination?.nameId ?? '');
    _descIdController = TextEditingController(text: widget.destination?.descriptionId ?? '');
    _typeController = TextEditingController(text: widget.destination?.destinationType ?? '');
    _cityController = TextEditingController(text: widget.destination?.city ?? 'Yogyakarta');
    _countryController = TextEditingController(text: widget.destination?.country ?? 'Indonesia');
    _priceController = TextEditingController(text: widget.destination?.ticketPrice.toString() ?? '0');
    _currencyController = TextEditingController(text: widget.destination?.currency ?? 'IDR');

    if (isEditMode) {
      _isActive = widget.destination!.isActive;
      _isFeatured = widget.destination!.isFeatured;
    }
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameIdController.dispose();
    _descIdController.dispose();
    _typeController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _priceController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<String?> _uploadImage(File file) async {
    try {
      setState(() => _isUploadingImage = true);
      final ext = file.path.split('.').last;
      final fileName = '${const Uuid().v4()}.$ext';
      final bucketPath = 'destinations/$fileName';

      await Supabase.instance.client.storage
          .from('destination-image')
          .upload(bucketPath, file);
      final imageUrl = Supabase.instance.client.storage
          .from('destination-image')
          .getPublicUrl(bucketPath);

      return imageUrl;
    } catch (e) {
      debugPrint('Upload image error: $e');
      return null;
    } finally {
      setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    String? uploadedImageUrl;
    // Jika ada gambar baru yang dipilih, upload terlebih dahulu
    if (_imageFile != null) {
      uploadedImageUrl = await _uploadImage(_imageFile!);
      if (uploadedImageUrl == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal mengupload gambar')),
          );
        }
        return;
      }
    }

    final newDestination = DestinationModel(
      id: isEditMode ? widget.destination!.id : '', // Biarkan string kosong jika Add (UUID digenerate DB)
      nameAr: _nameArController.text,
      nameId: _nameIdController.text,
      descriptionId: _descIdController.text,
      destinationType: _typeController.text,
      city: _cityController.text,
      country: _countryController.text,
      ticketPrice: double.tryParse(_priceController.text) ?? 0,
      currency: _currencyController.text,
      openingHours: isEditMode ? widget.destination!.openingHours : {'status': '24 Jam'}, 
      ratingAvg: isEditMode ? widget.destination!.ratingAvg : 0.0,
      reviewCount: isEditMode ? widget.destination!.reviewCount : 0,
      isActive: _isActive,
      isFeatured: _isFeatured,
      // Catatan: Jika kamu menambahkan field imageUrl di DestinationModel nanti, masukkan di sini
      // imageUrl: uploadedImageUrl ?? widget.destination?.imageUrl, 
    );

    if (isEditMode) {
      context.read<DestinationBloc>().add(UpdateDestination(newDestination));
    } else {
      context.read<DestinationBloc>().add(CreateDestination(newDestination));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBE5E3),
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Destinasi' : 'Tambah Destinasi', style: const TextStyle(color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocConsumer<DestinationBloc, DestinationState>(
        listener: (context, state) {
          if (state is DestinationActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pop(context); // Kembali setelah berhasil
            // Panggil Fetch ulang di halaman sebelumnya jika perlu
            context.read<DestinationBloc>().add(FetchDestinations()); 
          } else if (state is DestinationError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is DestinationLoading || _isUploadingImage;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- IMAGE PICKER SECTION ---
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.darkOlive, width: 1),
                        ),
                        child: _imageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.file(_imageFile!, fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text('Pilih Gambar (Destination-Image Bucket)', style: TextStyle(color: Colors.grey)),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // --- FORM FIELDS ---
                  CustomTextField(
                    controller: _nameIdController,
                    hintText: 'Nama Destinasi (Indonesia)',
                    prefixIcon: Icons.landscape,
                    validator: (val) => val == null || val.isEmpty ? 'Nama tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    controller: _nameArController,
                    hintText: 'Nama Destinasi (Arabic)',
                    prefixIcon: Icons.language,
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _typeController,
                    hintText: 'Tipe Destinasi (Cth: Pantai, Gunung)',
                    prefixIcon: Icons.category,
                    validator: (val) => val == null || val.isEmpty ? 'Tipe tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _cityController,
                          hintText: 'Kota',
                          prefixIcon: Icons.location_city,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _countryController,
                          hintText: 'Negara',
                          prefixIcon: Icons.public,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _priceController,
                          hintText: 'Harga Tiket',
                          prefixIcon: Icons.attach_money,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _currencyController,
                          hintText: 'Mata Uang (IDR)',
                          prefixIcon: Icons.money,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _descIdController,
                    hintText: 'Deskripsi',
                    prefixIcon: Icons.description,
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 24),

                  SwitchListTile(
                    title: const Text('Aktif (Ditampilkan ke User)', style: TextStyle(fontWeight: FontWeight.w600)),
                    value: _isActive,
                    activeColor: AppColors.mediumBrown,
                    onChanged: (val) => setState(() => _isActive = val),
                  ),
                  SwitchListTile(
                    title: const Text('Jadikan Destinasi Unggulan (Featured)', style: TextStyle(fontWeight: FontWeight.w600)),
                    value: _isFeatured,
                    activeColor: AppColors.mediumBrown,
                    onChanged: (val) => setState(() => _isFeatured = val),
                  ),
                  const SizedBox(height: 32),

                  PrimaryButton(
                    text: isEditMode ? 'Simpan Perubahan' : 'Tambah Destinasi',
                    isLoading: isLoading,
                    icon: isEditMode ? Icons.save : Icons.add,
                    onPressed: _onSubmit,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}