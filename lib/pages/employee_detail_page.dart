// lib/pages/employee_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_uts/api/api_services.dart';
import 'package:flutter_uts/models/employee.dart';
import 'employee_form_page.dart';

class EmployeeDetailPage extends StatefulWidget {
  final Employee employee;

  const EmployeeDetailPage({super.key, required this.employee});

  @override
  State<EmployeeDetailPage> createState() => _EmployeeDetailPageState();
}

class _EmployeeDetailPageState extends State<EmployeeDetailPage> {
  final ApiService _apiService = ApiService();
  late Employee _currentEmployee;
  bool _isDataChanged = false;

  @override
  void initState() {
    super.initState();
    _currentEmployee = widget.employee;
  }

  void _navigateToEditPage() async {
    final isSuccess = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmployeeFormPage(employee: _currentEmployee),
      ),
    );

    if (isSuccess == true) {
      _isDataChanged = true;
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  void _deleteEmployee() async {
    try {
      final result = await _apiService.deleteEmployee(_currentEmployee.id);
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
          content: Text('Gagal terhubung: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showDeleteConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Konfirmasi Hapus',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
          ),
          content: Text(
            'Anda yakin ingin menghapus data "${_currentEmployee.name}"?',
            style: const TextStyle(color: Colors.black87),
          ),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              child: const Text('Hapus',
                  style: TextStyle(color: Colors.redAccent)),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _deleteEmployee();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _isDataChanged);
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F8FB),
        appBar: AppBar(
          title: const Text('Detail Pegawai',
          style: TextStyle(
            color: Colors.white,
          ),
          ),
          backgroundColor: Colors.blue.shade600,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              tooltip: 'Hapus Pegawai',
              onPressed: _showDeleteConfirmationDialog,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
          child: Column(
            children: [
              _buildHeaderCard(context),
              const SizedBox(height: 24),
              _buildInfoCard(context),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Colors.blue.shade600,
          onPressed: _navigateToEditPage,
          icon: const Icon(Icons.edit_outlined, color: Colors.white),
          label: const Text('Edit Data Pegawai',
              style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Card(
      elevation: 5,
      shadowColor: Colors.blue.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: Colors.blue.shade100,
              child: Icon(
                Icons.person_outline,
                size: 55,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _currentEmployee.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _currentEmployee.role,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      elevation: 3,
      shadowColor: Colors.blue.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
      child: Column(
        children: [
          _buildDetailRow(
            context,
            icon: Icons.business_outlined,
            title: 'Bagian (Department)',
            subtitle: _currentEmployee.department,
          ),
          const Divider(indent: 16, endIndent: 16, height: 1),
          _buildDetailRow(
            context,
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: _currentEmployee.email,
          ),
          const Divider(indent: 16, endIndent: 16, height: 1),
          _buildDetailRow(
            context,
            icon: Icons.phone_outlined,
            title: 'Nomor HP',
            subtitle: _currentEmployee.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
      }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade50,
        child: Icon(icon, color: Colors.blue.shade700),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
    );
  }
}
