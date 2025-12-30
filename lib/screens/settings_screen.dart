import 'package:flutter/material.dart';
import '../services/ad_service.dart';
import '../services/purchase_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _purchaseService = PurchaseService();
  final _adService = AdService();

  @override
  void initState() {
    super.initState();
    _purchaseService.addListener(_onPurchaseUpdate);
  }

  @override
  void dispose() {
    _purchaseService.removeListener(_onPurchaseUpdate);
    super.dispose();
  }

  void _onPurchaseUpdate() {
    setState(() {});
  }

  Future<void> _restorePurchases() async {
    await _purchaseService.restorePurchases();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _adService.isAdRemoved
              ? '購入を復元しました'
              : '復元可能な購入がありません',
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isAdRemoved = _adService.isAdRemoved;
    final product = _purchaseService.removeAdsProduct;

    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _buildSectionHeader('アプリについて'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('バージョン'),
            subtitle: const Text('1.0.0'),
          ),
          const Divider(),
          _buildSectionHeader('プレミアム'),
          if (isAdRemoved)
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text('広告削除済み'),
              subtitle: const Text('広告は表示されません'),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('広告を削除'),
              subtitle: Text(
                product != null ? product.price : '読み込み中...',
              ),
              trailing: _purchaseService.isPurchasing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: _purchaseService.isPurchasing
                  ? null
                  : () => _showPurchaseDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('購入を復元'),
              subtitle: const Text('以前購入した場合はこちら'),
              onTap: _purchaseService.isPurchasing
                  ? null
                  : () => _restorePurchases(),
            ),
          ],
          if (_purchaseService.errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _purchaseService.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          const Divider(),
          _buildSectionHeader('法的情報'),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('プライバシーポリシー'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showPrivacyPolicy(context),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('利用規約・免責事項'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showTermsOfService(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('プライバシーポリシー'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '本アプリは、ユーザーのプライバシーを尊重し、以下の方針に従って個人情報を取り扱います。',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text('1. 収集する情報', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                '本アプリは、ユーザーが入力した収支データをデバイス内にのみ保存します。これらのデータは外部サーバーに送信されません。',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text('2. 広告について', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                '本アプリはGoogle AdMobを使用して広告を表示します。AdMobはパーソナライズド広告のためにデバイス情報を収集する場合があります。',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text('3. データの保護', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'すべてのデータはお使いのデバイスにローカル保存され、開発者がアクセスすることはありません。',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('利用規約・免責事項'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('【重要】', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
              SizedBox(height: 8),
              Text(
                '本アプリはギャンブル・賭博行為を推奨するものではありません。ギャンブルには依存症のリスクがあります。',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text('1. 目的', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                '本アプリは、ユーザーの収支を記録・管理することを目的としたツールです。ギャンブルへの参加を促進または推奨するものではありません。',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text('2. 免責事項', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                '• 本アプリの使用により生じたいかなる損害についても、開発者は責任を負いません。\n'
                '• 記録されたデータの正確性について、開発者は保証しません。\n'
                '• ギャンブルは適度に楽しみ、依存症の兆候がある場合は専門機関に相談してください。',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text('3. 相談窓口', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'ギャンブル依存症でお困りの方は、以下にご相談ください。\n'
                '• 全国精神保健福祉センター\n'
                '• ギャンブル依存症問題を考える会',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }

  void _showPurchaseDialog(BuildContext context) {
    final product = _purchaseService.removeAdsProduct;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('広告を削除'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('広告を削除すると、アプリ内の全ての広告が非表示になります。'),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.check, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                const Expanded(child: Text('バナー広告の削除')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.check, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                const Expanded(child: Text('買い切り（1回の購入で永久に有効）')),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                product?.price ?? '',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _purchaseService.purchaseRemoveAds();
            },
            child: const Text('購入する'),
          ),
        ],
      ),
    );
  }
}
