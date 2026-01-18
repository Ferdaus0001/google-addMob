import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class InterstitialAdManager {
  static final InterstitialAdManager _instance = InterstitialAdManager._internal();
  factory InterstitialAdManager.instance() => _instance;
  InterstitialAdManager._internal();

  InterstitialAd? _interstitialAd;
  bool isAdLoaded = false;
  late String _unitId;

  // Optional: set Unit ID manually
  void setUnitId(String unitId) {
    _unitId = unitId;
  }

  void loadInterstitialAd(String unitId) {
    _unitId = unitId;

    if (unitId.isEmpty) {
      debugPrint('⚠ ERROR: INTERSTITIAL_UNIT_ID is empty!');
      return;
    }

    debugPrint('🔍 Loading Interstitial Ad with Unit ID: $unitId');

    InterstitialAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          isAdLoaded = true;
          debugPrint('✓ Interstitial Ad loaded successfully');

          // Full screen callbacks
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (InterstitialAd ad) =>
                debugPrint('✓ Ad showed full screen'),
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              debugPrint('✓ Ad dismissed');
              ad.dispose();
              isAdLoaded = false;
              loadInterstitialAd(_unitId); // Auto reload
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              debugPrint('✗ Ad failed to show full screen: $error');
              ad.dispose();
              isAdLoaded = false;
              loadInterstitialAd(_unitId); // Auto reload
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          isAdLoaded = false;
          debugPrint('✗ Interstitial Ad failed to load: $error');
          // Optionally retry after delay
        },
      ),
    );
  }

  void showAd() {
    if (!isAdLoaded || _interstitialAd == null) {
      debugPrint('⏳ Ad not loaded yet. Loading now...');
      if (_unitId.isNotEmpty) loadInterstitialAd(_unitId);
      return;
    }

    debugPrint('📺 Showing Interstitial Ad');
    _interstitialAd!.show();
  }

  void disposeAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    isAdLoaded = false;
    debugPrint('✓ Interstitial Ad disposed');
  }
}
