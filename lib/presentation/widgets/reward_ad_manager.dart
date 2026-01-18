

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardAdManager {
  // Singleton pattern
  static final RewardAdManager _instance = RewardAdManager._internal();
  factory RewardAdManager.instance() => _instance;
  RewardAdManager._internal();

  RewardedAd? _rewardedAd;
  bool isAdLoaded = false;
  late String _unitId;

  void setUnitId(String unitId) {
    _unitId = unitId;
  }

  void loadRewardedAd(String unitId) {
    _unitId = unitId;
    if (unitId.isEmpty) {
      debugPrint('⚠ ERROR: Rewarded Ad Unit ID is empty!');
      return;
    }

    debugPrint('🔍 Loading Rewarded Ad with Unit ID: $unitId');

    RewardedAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          isAdLoaded = true;
          debugPrint('✓ Rewarded Ad loaded successfully');

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (RewardedAd ad) =>
                debugPrint('✓ Rewarded Ad showed full screen'),
            onAdDismissedFullScreenContent: (RewardedAd ad) {
              debugPrint('✓ Rewarded Ad dismissed');
              ad.dispose();
              isAdLoaded = false;
              _rewardedAd = null;
              // Auto reload new ad
              loadRewardedAd(_unitId);
            },
            onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
              debugPrint('✗ Rewarded Ad failed to show: $error');
              ad.dispose();
              isAdLoaded = false;
              _rewardedAd = null;
              // Auto reload new ad
              loadRewardedAd(_unitId);
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          isAdLoaded = false;
          debugPrint('✗ Rewarded Ad failed to load: $error');
          _rewardedAd = null;
          // Optionally, retry after a delay
        },
      ),
    );
  }

  void showRewardedAd({required VoidCallback onUserEarnedReward}) {
    if (_rewardedAd == null || !isAdLoaded) {
      debugPrint('⚠ Rewarded Ad not loaded yet. Loading a new one...');
      loadRewardedAd(_unitId); // Load new ad if none is loaded
      return;
    }

    _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
      debugPrint('✓ User earned reward: ${reward.amount} ${reward.type}');
      onUserEarnedReward();
      isAdLoaded = false;
      _rewardedAd = null;
      // Auto reload new ad
      loadRewardedAd(_unitId);
    });
  }

  void disposeAd() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    isAdLoaded = false;
  }
}
