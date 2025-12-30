import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  static const String _adRemovedKey = 'ad_removed';

  // テスト用広告ID（本番では実際のIDに置き換えてください）
  static const String _bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

  bool _isInitialized = false;
  bool _isAdRemoved = false;

  bool get isAdRemoved => _isAdRemoved;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await MobileAds.instance.initialize();
    final prefs = await SharedPreferences.getInstance();
    _isAdRemoved = prefs.getBool(_adRemovedKey) ?? false;
    _isInitialized = true;
  }

  Future<void> removeAds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_adRemovedKey, true);
    _isAdRemoved = true;
  }

  Future<void> restoreAds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_adRemovedKey, false);
    _isAdRemoved = false;
  }

  BannerAd? createBannerAd() {
    if (_isAdRemoved) return null;

    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          // 広告読み込み完了
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    );
  }
}
