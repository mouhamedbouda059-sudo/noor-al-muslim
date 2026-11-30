import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// معرفات Google التجريبية هي الافتراضية، وتستبدل عند البناء بـ --dart-define.
const bannerAdId = String.fromEnvironment('ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111');
const interstitialAdId = String.fromEnvironment('ADMOB_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712');
const rewardedAdId = String.fromEnvironment('ADMOB_REWARDED_ID',
    defaultValue: 'ca-app-pub-3940256099942544/5224354917');

/// فارغ في الاختبارات وعلى المنصات التي لم تُجهز للإعلانات.
AdsService? ads;

/// لا تُعرض الإعلانات داخل القرآن أو الأذكار.
class AdsService extends ChangeNotifier {
  static const _gap = Duration(minutes: 5);

  bool ready = false;
  bool _starting = false;
  DateTime _lastFullScreen = DateTime.now();
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  /// يطلب الموافقة أولًا (UMP) ثم يشغل الإعلانات إن كان مسموحًا.
  void init() {
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => _start()),
      (_) => _start(),
    );
    _start();
  }

  Future<void> _start() async {
    try {
      if (_starting) return;
      if (!await ConsentInformation.instance.canRequestAds()) return;
      if (_starting) return;
      _starting = true;
      await MobileAds.instance.initialize();
      ready = true;
      notifyListeners();
      _loadInterstitial();
      _loadRewarded();
    } catch (e) {
      debugPrint('تعذر تشغيل الإعلانات: $e');
    }
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: interstitialAdId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (e) => debugPrint('Interstitial: $e'),
      ),
    );
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: rewardedAdId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (e) => debugPrint('Rewarded: $e'),
      ),
    );
  }

  /// مرة واحدة على الأكثر كل خمس دقائق، وليس عند بدء التطبيق.
  void showInterstitialIfDue() {
    if (!ready) return;
    if (DateTime.now().difference(_lastFullScreen) < _gap) return;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _lastFullScreen = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadInterstitial();
      },
    );
    ad.show();
  }

  /// يعيد false إذا لم يكن هناك إعلان جاهز.
  bool showRewarded(VoidCallback onReward) {
    final ad = _rewarded;
    if (ad == null) {
      if (ready) _loadRewarded();
      return false;
    }
    _rewarded = null;
    _lastFullScreen = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadRewarded();
      },
    );
    ad.show(onUserEarnedReward: (_, reward) => onReward());
    return true;
  }

  /// يعيد false إذا لم تكن خيارات الخصوصية مطلوبة لهذا المستخدم.
  Future<bool> showPrivacyOptions() async {
    final status =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    if (status != PrivacyOptionsRequirementStatus.required) return false;
    await ConsentForm.showPrivacyOptionsForm((_) => _start());
    return true;
  }
}

class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key});

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    ads?.addListener(_load);
    _load();
  }

  void _load() {
    if (_ad != null || !(ads?.ready ?? false)) return;
    _ad = BannerAd(
      adUnitId: bannerAdId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, e) {
          ad.dispose();
          debugPrint('Banner: $e');
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    ads?.removeListener(_load);
    if (_loaded) _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SafeArea(
      child: SizedBox(
        height: ad.size.height.toDouble(),
        child: Center(
          child: SizedBox(
            width: ad.size.width.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ),
      ),
    );
  }
}
