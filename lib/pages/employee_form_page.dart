// lib/pages/employee_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_uts/api/api_services.dart';
import 'package:flutter_uts/const/app_cosntants.dart';
import 'package:flutter_uts/models/employee.dart';

class EmployeeFormPage extends StatefulWidget {
  final Employee? employee;

  const EmployeeFormPage({super.key, this.employee});

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  String? _selectedRole;
  String? _selectedDepartment;

  bool _isLoading = false;
  bool _isEditMode = false;

  final Color primaryColor = Colors.blue; // 🎨 Tema biru utama
  final Color backgroundColor = Colors.blue.shade50;

  @override
  void initState() {
    super.initState();

    _isEditMode = widget.employee != null;

    _nameController = TextEditingController(
      text: _isEditMode ? widget.employee!.name : '',
    );
    _phoneController = TextEditingController(
      text: _isEditMode ? widget.employee!.phone : '',
    );
    _emailController = TextEditingController(
      text: _isEditMode ? widget.employee!.email : '',
    );
    _selectedRole = _isEditMode ? widget.employee!.role : null;
    _selectedDepartment = _isEditMode ? widget.employee!.department : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (!mounted) return;
      setState(() => _isLoading = true);

      try {
        final employeeData = Employee(
          id: _isEditMode ? widget.employee!.id : 0,
          name: _nameController.text,
          phone: _phoneController.text,
          email: _emailController.text,
          role: _selectedRole!,
          department: _selectedDepartment!,
        );

        final result = _isEditMode
            ? await _apiService.editEmployee(employeeData)
            : await _apiService.addEmployee(employeeData);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor:
            result['isSuccess'] == true ? Colors.blue : Colors.red,
          ),
        );

        if (result['isSuccess'] == true) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal terhubung ke server: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (!mounted) return;
        setState(() => _isLoading = false);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap isi semua field yang wajib diisi.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: Text(
          _isEditMode ? 'Edit Pegawai' : 'Tambah Pegawai Baru',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          elevation: 6,
          shadowColor: primaryColor.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    _isEditMode ? Icons.edit_document : Icons.person_add_alt_1,
                    color: primaryColor,
                    size: 60,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isEditMode
                        ? 'Perbarui Data Pegawai'
                        : 'Formulir Pegawai Baru',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // --- Field Nama ---
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.person, color: primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Nama tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // --- Dropdown Role ---
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    items: AppConstants.roles.map((String role) {
                      return DropdownMenuItem<String>(
                        value: role,
                        child: Text(role),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() => _selectedRole = newValue);
                    },
                    decoration: InputDecoration(
                      labelText: 'Jabatan (Role)',
                      prefixIcon:
                      Icon(Icons.work_outline, color: primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (value) =>
                    (value == null) ? 'Jabatan harus dipilih' : null,
                  ),
                  const SizedBox(height: 16),

                  // --- Dropdown Department ---
                  DropdownButtonFormField<String>(
                    value: _selectedDepartment,
                    items: AppConstants.departments.map((String dept) {
                      return DropdownMenuItem<String>(
                        value: dept,
                        child: Text(dept),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() => _selectedDepartment = newValue);
                    },
                    decoration: InputDecoration(
                      labelText: 'Bagian (Department)',
                      prefixIcon:
                      Icon(Icons.business_center, color: primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (value) =>
                    (value == null) ? 'Bagian harus dipilih' : null,
                  ),
                  const SizedBox(height: 16),

                  // --- Field Email ---
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email Pegawai',
                      prefixIcon: Icon(Icons.email, color: primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email tidak boleh kosong';
                      }
                      if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                        return 'Format email tidak valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- Field Nomor HP ---
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: 'Nomor HP',
                      prefixIcon: Icon(Icons.phone, color: primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Nomor HP tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 30),

                  // --- Tombol Submit ---
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 3,
                      ),
                      onPressed: _submitForm,
                      icon: Icon(_isEditMode
                          ? Icons.save_as
                          : Icons.add_task_rounded),
                      label: Text(
                        _isEditMode
                            ? 'SIMPAN PERUBAHAN'
                            : 'TAMBAH PEGAWAI',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
