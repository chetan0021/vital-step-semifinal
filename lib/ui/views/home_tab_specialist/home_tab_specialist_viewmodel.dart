import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:vital_step/Model/accounts.dart';
import 'package:vital_step/app/app.locator.dart';
import 'package:vital_step/services/specialist_service.dart';

class HomeTabSpecialistViewModel extends BaseViewModel {
  late Future<List<Accounts>>? patientAccounts;
  final _specialistService = locator<SpecialistService>();
  String? name;

  void init() async {
    name = await _specialistService.getSpecialistName();
    rebuildUi();
  }

  Future<List<Accounts>> getPatientAccounts() async {
    final List<Accounts> patients = await _specialistService.getAccounts();
    return patients;
  }

  /// Called after QR scan — the QR data IS the access code.
  /// Shows a dialog with editable access code + email fields.
  Future<void> addPatientByAccessCode(String accessCode) async {
    try {
      final context = StackedService.navigatorKey?.currentContext;
      if (context == null) return;

      // Pre-fill with cleaned scanned value — specialist can edit if needed
      final cleanedCode = accessCode.trim().replaceAll(RegExp(r'\s+'), '');
      final codeController = TextEditingController(text: cleanedCode);
      final emailController = TextEditingController();

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add Patient'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Access code from QR:',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 4),
              // Editable — specialist can correct any scan artefacts
              TextField(
                controller: codeController,
                decoration: const InputDecoration(
                  labelText: 'Access Code',
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1565C0)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Patient's Email",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Add Patient')),
          ],
        ),
      );

      if (confirmed == true && emailController.text.trim().isNotEmpty) {
        final finalCode = codeController.text.trim();
        final finalEmail = emailController.text.trim();
        try {
          await _specialistService.addPatient(
            patientEmail: finalEmail,
            patientAccessCode: finalCode,
          );
          Fluttertoast.showToast(msg: 'Patient added successfully');
          patientAccounts = getPatientAccounts();
          rebuildUi();
        } catch (e) {
          Fluttertoast.showToast(
            msg: 'Failed: check email and access code are correct.',
            toastLength: Toast.LENGTH_LONG,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }
}
