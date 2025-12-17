import 'package:flutter/material.dart';
import '../models/buku.dart';
import '../services/api_service.dart';

class BukuFormScreen extends StatefulWidget {
  final Buku? buku;

  const BukuFormScreen({super.key, this.buku});

  @override
  State<BukuFormScreen> createState() => _BukuFormScreenState();
}

class _BukuFormScreenState extends State<BukuFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _coverUrlController;
  late TextEditingController _descriptionController;

  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();

    _isEditMode = widget.buku != null;

    _titleController = TextEditingController(text: _isEditMode ? widget.buku!.title : '');
    _authorController = TextEditingController(text: _isEditMode ? widget.buku!.author : '');
    _coverUrlController = TextEditingController(text: _isEditMode ? widget.buku!.coverUrl : '');
    _descriptionController = TextEditingController(text: _isEditMode ? widget.buku!.description : '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _coverUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      Map<String, dynamic> data = {
        'title': _titleController.text,
        'author': _authorController.text,
        'description': _descriptionController.text,
        'cover_url': _coverUrlController.text,
      };

      bool success = false;
      if (_isEditMode) {
        success = await _apiService.updateBook(widget.buku!.id, data);
      } else {
        success = await _apiService.addBook(data);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Buku berhasil disimpan!' : 'Gagal menyimpan buku.'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
        if (success) {
          // Return true to indicate data should be refreshed
          Navigator.pop(context, true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Buku' : 'Tambah Buku Baru'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: const Color(0xFFD81B60),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF0F6), Color(0xFFFFD8EB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha((0.9 * 255).round()),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.shade50,
                    blurRadius: 12,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Judul Buku',
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color(0xFFD81B60), width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        labelStyle: const TextStyle(color: Color(0xFFD81B60)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Judul tidak boleh kosong';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _authorController,
                      decoration: InputDecoration(
                        labelText: 'Nama Penulis',
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color(0xFFD81B60), width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        labelStyle: const TextStyle(color: Color(0xFFD81B60)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Penulis tidak boleh kosong';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _coverUrlController,
                      decoration: InputDecoration(
                        labelText: 'URL Cover Buku',
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color(0xFFD81B60), width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        labelStyle: const TextStyle(color: Color(0xFFD81B60)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'URL Cover tidak boleh kosong';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Deskripsi',
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color(0xFFD81B60), width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        labelStyle: const TextStyle(color: Color(0xFFD81B60)),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Deskripsi tidak boleh kosong';
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: _submitForm,
                      icon: const Icon(Icons.save),
                      label: const Text('Simpan'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFFD81B60),
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 8,
                        shadowColor: Colors.pink.withAlpha((0.3 * 255).round()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}