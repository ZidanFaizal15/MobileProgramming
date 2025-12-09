import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Halaman_Utama extends StatefulWidget {
  const Halaman_Utama({super.key});

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _npmController = TextEditingController();
  final TextEditingController _tglLahirController = TextEditingController();
  final TextEditingController _telpController = TextEditingController();

  String? _selectedKelas;
  String? _selectedProdi;
  String _jenisKelamin = "Pria";

  final List<String> _kelasList = ["A", "B", "C", "D", "E"];
  final List<String> _prodiList = [
    "Informatika",
    "Teknik Sipil",
    "Manajemen",
    "Teknologi Pangan"
  ];

  List<Map<String, dynamic>> _items = [];
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString("data_mahasiswa");
    if (dataString != null) {
      setState(() {
        _items = List<Map<String, dynamic>>.from(json.decode(dataString));
      });
    }
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("data_mahasiswa", json.encode(_items));
  }

  void _addItem() {
    if (_namaController.text.isEmpty ||
        _alamatController.text.isEmpty ||
        _npmController.text.isEmpty ||
        _tglLahirController.text.isEmpty ||
        _telpController.text.isEmpty ||
        _selectedKelas == null ||
        _selectedProdi == null) {
      _showMessage("Semua data wajib diisi.");
      return;
    }

    final newItem = {
      "nama": _namaController.text,
      "alamat": _alamatController.text,
      "npm": _npmController.text,
      "tglLahir": _tglLahirController.text,
      "telp": _telpController.text,
      "kelas": _selectedKelas,
      "prodi": _selectedProdi,
      "jk": _jenisKelamin,
    };

    setState(() {
      if (_editingIndex != null) {
        _items[_editingIndex!] = newItem;
        _editingIndex = null;
        _showMessage("Data berhasil diperbarui.");
      } else {
        _items.add(newItem);
        _showMessage("Data berhasil ditambahkan.");
      }
    });

    _saveItems();
    _clearForm();
  }

  void _clearForm() {
    _namaController.clear();
    _alamatController.clear();
    _npmController.clear();
    _tglLahirController.clear();
    _telpController.clear();
    _selectedKelas = null;
    _selectedProdi = null;
    _jenisKelamin = "Pria";
    _editingIndex = null;
    setState(() {});
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FFF8),
      appBar: AppBar(
        title: const Text("Form Data Mahasiswa"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.green.shade800,
                Colors.green.shade600,
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _inputField(_namaController, "Nama", Icons.person),
            const SizedBox(height: 14),

            _inputField(_alamatController, "Alamat", Icons.location_on),
            const SizedBox(height: 14),

            _inputField(_npmController, "NPM", Icons.badge),
            const SizedBox(height: 14),

            _inputField(
              _tglLahirController,
              "Tanggal Lahir",
              Icons.cake,
              type: TextInputType.datetime,
            ),
            const SizedBox(height: 14),

            _inputField(
              _telpController,
              "Nomor Telepon",
              Icons.phone,
              type: TextInputType.phone,
            ),
            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: _selectedKelas,
              decoration: _dropdownDecoration("Kelas", Icons.class_),
              items: _kelasList
                  .map((kelas) => DropdownMenuItem(
                value: kelas,
                child: Text(kelas),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedKelas = value;
                });
              },
            ),
            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: _selectedProdi,
              decoration: _dropdownDecoration("Program Studi", Icons.school),
              items: _prodiList
                  .map((prodi) => DropdownMenuItem(
                value: prodi,
                child: Text(prodi),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedProdi = value;
                });
              },
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Jenis Kelamin",
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  RadioListTile<String>(
                    value: "Pria",
                    groupValue: _jenisKelamin,
                    title: const Text("Pria"),
                    onChanged: (value) {
                      setState(() {
                        _jenisKelamin = value!;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    value: "Wanita",
                    groupValue: _jenisKelamin,
                    title: const Text("Wanita"),
                    onChanged: (value) {
                      setState(() {
                        _jenisKelamin = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _addItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                padding: const EdgeInsets.symmetric(vertical: 14),
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(
                _editingIndex == null ? "Simpan Data" : "Update Data",
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(
      TextEditingController controller,
      String label,
      IconData icon, {
        TextInputType type = TextInputType.text,
      }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.green.shade700),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.green.shade600, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.green.shade700),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
