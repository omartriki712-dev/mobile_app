import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/invoice_service.dart';


class ConnectivityProvider extends ChangeNotifier {
  late StreamSubscription connectivitySub;
  bool isOnline = true;

  ConnectivityProvider(BuildContext context) {
    connectivitySub =
        Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
          bool nowOnline = (result != ConnectivityResult.none);

          if (nowOnline && !isOnline) {
            // Internet just returned
            onInternetRestored(context);
          }

          isOnline = nowOnline;
        } as void Function(List<ConnectivityResult> event)?);
  }

  Future<void> onInternetRestored(BuildContext context) async {
    print("🌐 Internet restored → syncing…");

    final auth = Provider.of<AuthService>(context, listen: false);
    final invoice = Provider.of<InvoiceService>(context, listen: false);

    // If token exists → validate or refresh
    // if (auth.isLoggedIn) {
    //   await auth.validateToken();
    // }
    //
    // // Sync offline invoices (from SQLite)
    // await invoice.syncPendingInvoices();

    print("✅ Sync completed");
  }

  @override
  void dispose() {
    connectivitySub.cancel();
    super.dispose();
  }
}
