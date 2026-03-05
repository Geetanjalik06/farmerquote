import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../domain/providers/language_provider.dart';
import '../../widgets/green_header.dart';

class FarmerMapScreen extends ConsumerStatefulWidget {
  static const routeName = 'farmer-map';
  static const routePath = '/map';

  const FarmerMapScreen({super.key});

  @override
  ConsumerState<FarmerMapScreen> createState() => _FarmerMapScreenState();
}

class _FarmerMapScreenState extends ConsumerState<FarmerMapScreen> {
  GoogleMapController? _controller;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GreenHeader(
              title:
                  lang == AppLanguage.english ? 'Farm Map' : 'వ్యవసాయ మ్యాప్',
              subtitle: lang == AppLanguage.english
                  ? 'Your pin + buyer pins for active orders.'
                  : 'మీ పిన్ + క్రియాశీల ఆర్డర్లకు కొనుగోలుదారు పిన్స్.',
              trailing: GestureDetector(
                onTap: () => ref.read(languageProvider.notifier).toggle(),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(0),
                child: GoogleMap(
                  initialCameraPosition: const CameraPosition(
                    target: LatLng(20.5937, 78.9629),
                    zoom: 5,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  onMapCreated: (c) => _controller = c,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                lang == AppLanguage.english
                    ? 'Refresh GPS (placeholder)'
                    : 'GPS రిఫ్రెష్ చేయండి',
              ),
            ),
          );
        },
        icon: const Icon(Icons.my_location),
        label: Text(
          lang == AppLanguage.english ? 'Update' : 'నవీకరించు',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
