import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:vital_step/Model/accounts.dart';
import 'package:vital_step/app/app.dialogs.dart';
import 'package:vital_step/app/app.locator.dart';
import 'package:vital_step/app/app.router.dart';
import 'package:vital_step/ui/common/app_colors.dart';
import 'package:vital_step/ui/common/ui_helpers.dart';

import 'home_tab_specialist_viewmodel.dart';

class HomeTabSpecialistView extends StackedView<HomeTabSpecialistViewModel> {
  const HomeTabSpecialistView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    HomeTabSpecialistViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Vital Step'),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Container(
        padding: const EdgeInsets.only(left: 25.0, right: 25.0),
        child: ListView(
          children: [
            Image.asset('assets/stethoscope.png', height: 200),
            verticalSpaceMedium,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Hi ${viewModel.name != null ? ' ${viewModel.name}' : ''}',
                ),
              ],
            ),
            verticalSpaceSmall,
            // Add Patient buttons row
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kcPrimaryColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.person_add_outlined,
                        color: Colors.white, size: 18),
                    label: const Text('Add Patient',
                        style: TextStyle(color: Colors.white)),
                    onPressed: () async {
                      final DialogService dialogService =
                          locator<DialogService>();
                      await dialogService.showCustomDialog(
                          variant: DialogType.addPatient);
                      viewModel.patientAccounts =
                          viewModel.getPatientAccounts();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kcSecondaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                  ),
                  icon: const Icon(Icons.qr_code_scanner,
                      color: Colors.white, size: 18),
                  label: const Text('Scan QR',
                      style: TextStyle(color: Colors.white)),
                  onPressed: () => _openQrScanner(context, viewModel),
                ),
              ],
            ),
            verticalSpaceMedium,
            FutureBuilder<List<Accounts>>(
                future: viewModel.patientAccounts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.black),
                    );
                  } else if (snapshot.connectionState == ConnectionState.done) {
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Text(
                            'No patients yet.\nAdd a patient using the buttons above.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final Accounts account = snapshot.data![index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: MaterialButton(
                              color: Colors.grey.shade400,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              onPressed: () {
                                final NavigationService navigationService =
                                    locator<NavigationService>();
                                navigationService.navigateToAssesmentView(
                                    isSpecialist: true,
                                    patientAccount: account);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(account.user.name!),
                              ),
                            ),
                          );
                        });
                  }
                  return const CircularProgressIndicator();
                })
          ],
        ),
      ),
    );
  }

  void _openQrScanner(
      BuildContext context, HomeTabSpecialistViewModel viewModel) {
    final MobileScannerController scannerController = MobileScannerController();
    bool scanned = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.65,
        child: Column(
          children: [
            const SizedBox(height: 16),
            const Text(
              'Scan Patient QR Code',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Point camera at the QR code on the patient\'s profile',
              style: TextStyle(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(20)),
                child: MobileScanner(
                  controller: scannerController,
                  onDetect: (capture) async {
                    if (scanned) return;
                    final barcode = capture.barcodes.first;
                    final String? code = barcode.rawValue;
                    if (code != null && code.isNotEmpty) {
                      scanned = true;
                      scannerController.stop();
                      Navigator.of(context).pop();
                      await viewModel.addPatientByAccessCode(code);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(() => scannerController.dispose());
  }

  @override
  HomeTabSpecialistViewModel viewModelBuilder(BuildContext context) =>
      HomeTabSpecialistViewModel();

  @override
  void onViewModelReady(HomeTabSpecialistViewModel viewModel) {
    viewModel.patientAccounts = viewModel.getPatientAccounts();
    viewModel.init();
  }
}
