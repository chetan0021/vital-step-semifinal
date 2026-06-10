import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:vital_step/Model/profile.dart';
import 'package:vital_step/app/app.locator.dart';
import 'package:vital_step/app/app.logger.dart';
import 'package:vital_step/services/accounts_service.dart';
import 'package:vital_step/services/login_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountViewModel extends BaseViewModel {
  final _logger = getLogger("AccountViewModel");
  final DialogService _dialogService = locator<DialogService>();
  final _accountService = locator<AccountsService>();
  Profile? profile;
  void signOut() async {
    final loginService = locator<LoginService>();
    await loginService.signOut();
  }

  Future<void> init() async {
    profile = await _accountService.getAccountDetails();
    notifyListeners();
  }

  Map<String, dynamic> getDevices(Profile profile) {
    final devices = profile.device;
    if (devices == null) {
      return {'No devices': 'Click to add a device'};
    }
    final deviceMap = <String, dynamic>{};

    for (final device in devices) {
      String deviceDesc = device.deviceName;
      deviceMap[device.id.toString()] = deviceDesc;
    }
    if (deviceMap.isEmpty) {
      deviceMap['No devices'] = 'Click to add a device';
    }
    return deviceMap;
  }

  void deleteAccount() async {
    final response = await _dialogService.showConfirmationDialog(
      title: 'Delete Account',
      description: 'Are you sure you want to delete your account?',
      cancelTitle: 'Cancel',
    );
    response!.confirmed
        ? await _accountService.deleteAccount()
        : _logger.i('User cancelled');
  }

  Future<void> contactSupport() async {
    const phoneNumber = "919916387717"; // Vital Step support number
    const message = "Hello Vital Step Support, I need help with...";
    final url = Uri.parse(
        "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}");
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      _logger.e("Could not launch WhatsApp: $e");
    }
  }

  Future<void> openTutorial() async {
    final url = Uri.parse(
        "https://drive.google.com/file/d/1osdagMbTrg-geKEcOsgetIH636LCfA1k/view?usp=sharing");
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      _logger.e("Could not open tutorial: $e");
    }
  }

  Future<void> copyAccessCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    Fluttertoast.showToast(msg: "Patient ID copied to clipboard");
  }

  void showQrCode(String code) {
    final context = StackedService.navigatorKey?.currentContext;
    if (context == null) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Your Patient QR Code",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Ask your specialist to scan this",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 24),
              QrImageView(
                data: code,
                version: QrVersions.auto,
                size: 220,
              ),
              const SizedBox(height: 16),
              Text(
                code,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                  color: Color(0xFF1565C0),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Close"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
