import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/language_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/green_header.dart';
import '../../widgets/primary_button.dart';
import '../dashboard/dashboard_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  static const routeName = 'register';
  static const routePath = '/register';

  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _address = TextEditingController();

  File? _photo;
  GeoPoint? _location;
  bool _locLoading = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (picked == null) return;
    setState(() => _photo = File(picked.path));
  }

  Future<void> _detectLocation() async {
    setState(() => _locLoading = true);
    try {
      final gp = await LocationService().getCurrentGeoPoint();
      if (!mounted) return;
      setState(() => _location = gp);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppStrings.get(ref.read(languageProvider), 'location_saved'))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _locLoading = false);
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_location == null) {
      final lang = ref.read(languageProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.get(lang, 'detect_location'))),
      );
      return;
    }

    await ref.read(authControllerProvider.notifier).registerFarmer(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          address: _address.text.trim(),
          location: _location!,
          profileImage: _photo,
        );

    final state = ref.read(authControllerProvider);
    state.whenOrNull(
      error: (err, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err.toString())),
        );
      },
      data: (_) {
        context.go(DashboardScreen.routePath);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GreenHeader(
              title: AppStrings.get(lang, 'create_account'),
              subtitle: lang == AppLanguage.english
                  ? 'Set up your profile and start selling today.'
                  : 'మీ ప్రొఫైల్ సెటప్ చేయండి మరియు నేడే అమ్మకం ప్రారంభించండి.',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Language Toggle Button ──
                  GestureDetector(
                    onTap: () => ref.read(languageProvider.notifier).toggle(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white54),
                      ),
                      child: Text(
                        lang == AppLanguage.english ? 'తె' : 'EN',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor:
                                      Colors.black.withValues(alpha: 0.06),
                                  backgroundImage: _photo == null
                                      ? null
                                      : FileImage(_photo!),
                                  child: _photo == null
                                      ? const Text('🧑‍🌾',
                                          style: TextStyle(fontSize: 20))
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: isLoading ? null : _pickPhoto,
                                    icon:
                                        const Icon(Icons.photo_camera_outlined),
                                    label: Text(
                                      lang == AppLanguage.english
                                          ? 'Pick profile photo'
                                          : 'ప్రొఫైల్ ఫోటో ఎంచుకోండి',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _name,
                              decoration: InputDecoration(
                                labelText: AppStrings.get(lang, 'full_name')
                                    .toUpperCase(),
                                hintText: lang == AppLanguage.english
                                    ? 'Your name'
                                    : 'మీ పేరు',
                              ),
                              validator: (v) =>
                                  Validators.requiredField(v, label: 'Name'),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText:
                                    AppStrings.get(lang, 'phone').toUpperCase(),
                                hintText: '+91 98765 43210',
                              ),
                              validator: Validators.phone,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText:
                                    AppStrings.get(lang, 'email').toUpperCase(),
                                hintText: 'you@farm.com',
                              ),
                              validator: Validators.email,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _password,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: AppStrings.get(lang, 'password')
                                    .toUpperCase(),
                                hintText: lang == AppLanguage.english
                                    ? 'Create a password'
                                    : 'పాస్‌వర్డ్ సృష్టించండి',
                              ),
                              validator: Validators.password,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _address,
                              decoration: InputDecoration(
                                labelText: AppStrings.get(lang, 'address')
                                    .toUpperCase(),
                                hintText: lang == AppLanguage.english
                                    ? 'Village / Street / City'
                                    : 'గ్రామం / వీధి / నగరం',
                              ),
                              validator: (v) =>
                                  Validators.requiredField(v, label: 'Address'),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: (isLoading || _locLoading)
                                  ? null
                                  : _detectLocation,
                              icon: _locLoading
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Icon(Icons.my_location),
                              label: Text(
                                _location == null
                                    ? AppStrings.get(lang, 'detect_location')
                                    : AppStrings.get(lang, 'location_saved'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: AppStrings.get(lang, 'create_account'),
                              onPressed: isLoading ? null : _register,
                              isLoading: isLoading,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
