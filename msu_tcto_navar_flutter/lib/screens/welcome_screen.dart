import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../widgets/brand_header.dart';
import 'map_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
          body: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(children: [
          Container(
              padding: const EdgeInsets.fromLTRB(28, 30, 28, 45),
              decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [
                    AppColors.deepMaroon,
                    AppColors.maroon,
                    Color(0xFF8E175A)
                  ]),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(40))),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandHeader(light: true),
                    const SizedBox(height: 36),
                    const Text('Your campus.\nOne clear direction.',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            height: 1.1,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),
                    const Text(
                        'Discover buildings and offices, find your route, and explore MSU-TCTO with confidence.',
                        style: TextStyle(color: Colors.white70, height: 1.6)),
                    const SizedBox(height: 26),
                    ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset('assets/gallery/campus.jpg',
                            height: 155,
                            width: double.infinity,
                            fit: BoxFit.cover)),
                  ])),
          Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CAMPUS ACCESS',
                        style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 2,
                            color: AppColors.muted,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    const Text('Welcome to NavAR',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink)),
                    const SizedBox(height: 10),
                    const Text(
                        'Browse the campus gallery and navigate as a guest. Campus account sign-in is coming soon.',
                        style: TextStyle(color: AppColors.muted, height: 1.6)),
                    const SizedBox(height: 24),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                            onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                    builder: (_) => const _InitializeScreen())),
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Continue as campus guest'))),
                    const SizedBox(height: 16),
                    const Row(children: [
                      Icon(Icons.location_on_outlined,
                          size: 18, color: AppColors.maroon),
                      SizedBox(width: 8),
                      Expanded(
                          child: Text(
                              'Location is requested when you start navigation.',
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.muted)))
                    ]),
                  ])),
        ]),
      )));
}

class _InitializeScreen extends StatelessWidget {
  const _InitializeScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Getting started')),
      body: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(children: [
                    Image.asset('assets/brand/navar-logo.png',
                        width: 110, height: 110, semanticLabel: 'NavAR logo'),
                    const SizedBox(height: 24),
                    const Text('NavAR Campus\nWayfinder',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            height: 1.1)),
                    const SizedBox(height: 16),
                    const Text(
                        'Find your destination in the gallery, check the campus map, and follow walking directions.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted, height: 1.6)),
                    const SizedBox(height: 30),
                    for (final item in [
                      (
                        Icons.photo_library_outlined,
                        'Explore the campus',
                        'Buildings and offices, with photos and descriptions.'
                      ),
                      (
                        Icons.location_on_outlined,
                        'Enable your location',
                        'Used to calculate your walking route.'
                      ),
                      (
                        Icons.camera_alt_outlined,
                        'Choose camera guidance',
                        'Optional camera view with navigation directions.'
                      )
                    ])
                      Card(
                          color: Colors.white,
                          elevation: 0,
                          child: ListTile(
                              leading: Icon(item.$1, color: AppColors.maroon),
                              title: Text(item.$2,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              subtitle: Text(item.$3))),
                    const SizedBox(height: 24),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                            onPressed: () => Navigator.of(context)
                                .pushReplacement(MaterialPageRoute<void>(
                                    builder: (_) => const MapScreen())),
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Explore campus'))),
                  ])))));
}
