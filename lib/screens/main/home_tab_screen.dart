import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({super.key});

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  // AdMob
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  // Slideshow
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _slideTimer;
  
  // We will cache the document IDs or count to handle the timer correctly
  int _bannerCount = 0;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _startSlideShowTimer();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-6594773998975046/9772359873', 
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('BannerAd failed to load: $err');
          ad.dispose();
        },
      ),
    )..load();
  }

  void _startSlideShowTimer() {
    _slideTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_bannerCount > 0 && _pageController.hasClients) {
        int nextPage = _currentPage + 1;
        if (nextPage >= _bannerCount) {
          nextPage = 0;
        }
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    _pageController.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [


                  // Top Slideshow
                  AspectRatio(
                    aspectRatio: 1.586,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('banners').orderBy('createdAt', descending: true).snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(child: Text('Error loading banners'));
                        }
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final docs = snapshot.data?.docs ?? [];
                        final displayDocs = docs.take(5).toList();

                        if (_bannerCount != displayDocs.length) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _bannerCount = displayDocs.length;
                              });
                            }
                          });
                        }

                        if (displayDocs.isEmpty) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Center(child: Text('No banners available')),
                          );
                        }

                        return Stack(
                          children: [
                            PageView.builder(
                              controller: _pageController,
                              itemCount: displayDocs.length,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentPage = index;
                                });
                              },
                              itemBuilder: (context, index) {
                                final data = displayDocs[index].data() as Map<String, dynamic>;
                                final imageUrl = data['imageUrl'] as String? ?? '';
                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    image: imageUrl.isNotEmpty
                                        ? DecorationImage(
                                            image: NetworkImage(imageUrl),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                    color: Colors.grey[200],
                                  ),
                                  child: imageUrl.isEmpty
                                      ? const Icon(Icons.image, size: 50, color: Colors.grey)
                                      : null,
                                );
                              },
                            ),
                            // Dots Indicator
                            Positioned(
                              bottom: 16,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(displayDocs.length, (index) {
                                  return InkWell(
                                    onTap: () {
                                      _pageController.animateToPage(
                                        index,
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      margin: const EdgeInsets.symmetric(horizontal: 5),
                                      height: 10,
                                      width: _currentPage == index ? 25 : 10,
                                      decoration: BoxDecoration(
                                        color: _currentPage == index
                                            ? Theme.of(context).primaryColor
                                            : Colors.grey.shade400,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 24),

                  // Service Buttons Grid
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.0, 
                      children: [
                        _buildServiceButton(context, 'Rooms', Icons.hotel_rounded, Colors.blue, () {
                          Navigator.pushNamed(context, '/room_type_selection');
                        }),
                        _buildServiceButton(context, 'Bus', Icons.directions_bus_filled_rounded, Colors.orange, () {
                          debugPrint('Bus tapped');
                          // TODO: Implement navigation
                        }),
                        _buildServiceButton(context, 'Ride', Icons.two_wheeler_rounded, Colors.green, () {
                          debugPrint('Ride tapped');
                          // TODO: Implement navigation
                        }),
                        _buildServiceButton(context, 'Rent Vehicle', Icons.car_rental_rounded, Colors.purple, () {
                          debugPrint('Rent Vehicle tapped');
                          // TODO: Implement navigation
                        }),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),

                  // AdMob Banner
                  if (_bannerAd != null && _isAdLoaded)
                    Container(
                      width: _bannerAd!.size.width.toDouble(),
                      height: _bannerAd!.size.height.toDouble(),
                      alignment: Alignment.center,
                      child: AdWidget(ad: _bannerAd!),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white.withOpacity(0.9),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
