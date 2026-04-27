import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymform_app/core/api/api_client.dart';
import 'package:gymform_app/core/api/api_endpoints.dart';
import 'package:gymform_app/features/auth/presentation/pages/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final baseUrl = await ApiEndpoints.resolveBaseUrl();
  final serverUrl = await ApiEndpoints.resolveServerUrl();
  ApiEndpoints.serverUrl = serverUrl;

  runApp(
    ProviderScope(
      overrides: [resolvedBaseUrlProvider.overrideWithValue(baseUrl)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymForm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
