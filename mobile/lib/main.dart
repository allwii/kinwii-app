import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/demo_seed.dart';
import 'data/providers.dart';
import 'data/repositories/settings_repository.dart';
import 'l10n/l10n.dart';
import 'services/analytics_service.dart';
import 'services/notification_service.dart';
import 'services/subscription_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  Intl.defaultLocale = L10n.intlLocale;

  final db = AppDatabase();
  await seedDemoDataIfRequested(db);
  final settings = await SettingsRepository(db).load();

  final notifications = NotificationService();
  await notifications.init();
  if (settings.remindersConfigured) await notifications.apply(settings);

  ProAccess.configure();
  await Analytics.init(enabled: settings.analyticsEnabled);

  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      notificationServiceProvider.overrideWithValue(notifications),
    ],
    child: KinwiiApp(initialSettings: settings),
  ));
}
