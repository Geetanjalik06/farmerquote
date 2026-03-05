import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/language_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/green_header.dart';
import '../../widgets/primary_button.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  static const routeName = 'add-product';
  static const routePath = '/add-product';

  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _farmerPrice = TextEditingController();
  final _quantity = TextEditingController();

  File? _image;
  String _category = 'Vegetables';
  String _unit = 'kg';
  bool _isAvailable = true;
  bool _loading = false;

  static const _categoriesEn = [
    'Vegetables',
    'Fruits',
    'Grains',
    'Herbs',
    'Dairy',
    'Other'
  ];
  static const _categoriesTe = [
    'కూరగాయలు',
    'పండ్లు',
    'ధాన్యాలు',
    'మూలికలు',
    'పాల ఉత్పత్తులు',
    'ఇతర'
  ];
  static const _units = ['kg', 'g', 'litre', 'piece', 'dozen'];

  @override
  void dispose() {
    _name.dispose();
    _farmerPrice.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (picked == null) return;
    setState(() => _image = File(picked.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final farmer = await ref.read(myFarmerProfileProvider.future);
      if (farmer == null) throw Exception('Farmer profile not found');

      // ── Pass imageFile directly — repository handles compression + upload ──
      await ref.read(productRepositoryProvider).addProduct(
            farmerName: farmer.name,
            farmerLocation: farmer.location,
            name: _name.text.trim(),
            category: _category,
            farmerPrice: double.parse(_farmerPrice.text.trim()),
            marketPrice: 0,
            unit: _unit,
            quantity: double.parse(_quantity.text.trim()),
            isAvailable: _isAvailable,
            imageFile: _image, // ← File passed directly
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(languageProvider) == AppLanguage.english
                ? 'Product added successfully! ✅'
                : 'ఉత్పత్తి విజయవంతంగా జోడించబడింది! ✅',
          ),
          backgroundColor: Colors.green,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 8),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final categories =
        lang == AppLanguage.english ? _categoriesEn : _categoriesTe;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GreenHeader(
              title: AppStrings.get(lang, 'add_product'),
              subtitle: lang == AppLanguage.english
                  ? 'List your crop for buyers to see.'
                  : 'కొనుగోలుదారులు చూడటానికి మీ పంటను జాబితా చేయండి.',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                  const SizedBox(width: 4),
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
                      // ── Photo picker (optional) ──
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text(
                                  lang == AppLanguage.english
                                      ? 'Product Photo'
                                      : 'ఉత్పత్తి ఫోటో',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  lang == AppLanguage.english
                                      ? '(optional)'
                                      : '(ఐచ్ఛికం)',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: _loading ? null : _pickImage,
                              child: Container(
                                height: 160,
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.green.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: _image == null
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.add_photo_alternate_outlined,
                                            size: 40,
                                            color: Colors.green,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            lang == AppLanguage.english
                                                ? 'Tap to add photo (optional)'
                                                : 'ఫోటో జోడించడానికి నొక్కండి (ఐచ్ఛికం)',
                                            style: const TextStyle(
                                                color: Colors.green),
                                          ),
                                        ],
                                      )
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Image.file(
                                          _image!,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Product details ──
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              lang == AppLanguage.english
                                  ? 'Product Details'
                                  : 'ఉత్పత్తి వివరాలు',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _name,
                              decoration: InputDecoration(
                                labelText: AppStrings.get(lang, 'product_name'),
                                hintText: lang == AppLanguage.english
                                    ? 'e.g. Tomatoes'
                                    : 'ఉదా. టమాటాలు',
                                prefixIcon: const Icon(Icons.eco_outlined),
                              ),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? lang == AppLanguage.english
                                      ? 'Enter product name'
                                      : 'ఉత్పత్తి పేరు నమోదు చేయండి'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _category,
                              decoration: InputDecoration(
                                labelText: AppStrings.get(lang, 'category'),
                                prefixIcon: const Icon(Icons.category_outlined),
                              ),
                              items: List.generate(
                                _categoriesEn.length,
                                (i) => DropdownMenuItem(
                                  value: _categoriesEn[i],
                                  child: Text(categories[i]),
                                ),
                              ),
                              onChanged: (v) => setState(() => _category = v!),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _farmerPrice,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: AppStrings.get(lang, 'price'),
                                      prefixIcon:
                                          const Icon(Icons.currency_rupee),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.isEmpty) {
                                        return lang == AppLanguage.english
                                            ? 'Enter price'
                                            : 'ధర నమోదు చేయండి';
                                      }
                                      if (double.tryParse(v) == null) {
                                        return lang == AppLanguage.english
                                            ? 'Invalid price'
                                            : 'చెల్లని ధర';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: _unit,
                                    decoration: const InputDecoration(
                                      labelText: 'Unit',
                                    ),
                                    items: _units
                                        .map((u) => DropdownMenuItem(
                                              value: u,
                                              child: Text(u),
                                            ))
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => _unit = v!),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _quantity,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: AppStrings.get(lang, 'quantity'),
                                prefixIcon: const Icon(Icons.scale_outlined),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return lang == AppLanguage.english
                                      ? 'Enter quantity'
                                      : 'పరిమాణం నమోదు చేయండి';
                                }
                                if (double.tryParse(v) == null) {
                                  return lang == AppLanguage.english
                                      ? 'Invalid quantity'
                                      : 'చెల్లని పరిమాణం';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lang == AppLanguage.english
                                        ? 'Available for sale'
                                        : 'అమ్మకానికి అందుబాటులో ఉంది',
                                  ),
                                ),
                                Switch(
                                  value: _isAvailable,
                                  onChanged: (v) =>
                                      setState(() => _isAvailable = v),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      PrimaryButton(
                        label: _loading
                            ? (lang == AppLanguage.english
                                ? 'Saving...'
                                : 'సేవ్ చేస్తున్నారు...')
                            : AppStrings.get(lang, 'save'),
                        onPressed: _loading ? null : _submit,
                        isLoading: _loading,
                      ),
                      const SizedBox(height: 20),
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
