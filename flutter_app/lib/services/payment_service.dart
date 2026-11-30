/// Payments - PLACEHOLDER ONLY.
///
/// Nothing in this file grants coins or gems. Every method is a TODO stub
/// that throws [PaymentNotAvailable]. Balances only ever change on the server
/// (game results, admin panel). When you implement real payments, the rule is:
///
///   The app NEVER credits a purchase itself. It sends proof of payment to
///   your backend; the backend verifies it with Apple / Google / FIB using
///   their server APIs and only then adds coins/gems in the database.
library;

/// A purchasable bundle shown in the shop.
class ShopPack {
  final String productId; // must match App Store Connect / Play Console ids
  final String title;
  final int coins;
  final int gems;
  final String displayPrice; // real price must come from the store at runtime

  const ShopPack({
    required this.productId,
    required this.title,
    this.coins = 0,
    this.gems = 0,
    required this.displayPrice,
  });
}

class PaymentNotAvailable implements Exception {
  final String message;
  const PaymentNotAvailable(this.message);
  @override
  String toString() => message;
}

class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  static const List<ShopPack> packs = [
    ShopPack(
      productId: 'yc_coins_small',
      title: 'Pouch of coins',
      coins: 5000,
      displayPrice: '\$0.99',
    ),
    ShopPack(
      productId: 'yc_coins_medium',
      title: 'Chest of coins',
      coins: 30000,
      displayPrice: '\$4.99',
    ),
    ShopPack(
      productId: 'yc_coins_large',
      title: 'Vault of coins',
      coins: 100000,
      displayPrice: '\$14.99',
    ),
    ShopPack(
      productId: 'yc_gems_small',
      title: 'Handful of gems',
      gems: 100,
      displayPrice: '\$1.99',
    ),
    ShopPack(
      productId: 'yc_gems_large',
      title: 'Sack of gems',
      gems: 600,
      displayPrice: '\$9.99',
    ),
  ];

  /// Apple App Store / Google Play in-app purchase.
  ///
  /// TODO(payments): implement with the official `in_app_purchase` plugin:
  ///   1. Query product details for [ShopPack.productId] and show the store's
  ///      localized price instead of [ShopPack.displayPrice].
  ///   2. Call buyConsumable(), listen to purchaseStream.
  ///   3. On PurchaseStatus.purchased, POST the receipt / purchase token to a
  ///      new backend endpoint (e.g. api/verify_purchase.php). That endpoint
  ///      must verify it server-side (App Store Server API / Google Play
  ///      Developer API purchases.products.get), reject duplicates by storing
  ///      the transaction id, and only then credit the user.
  ///   4. completePurchase() only after the server confirmed.
  Future<void> buyWithStore(ShopPack pack) async {
    throw const PaymentNotAvailable(
      'In-app purchases are not set up yet. (TODO: App Store / Google Play billing + server verification)',
    );
  }

  /// FIB (First Iraqi Bank) payment.
  ///
  /// TODO(payments): implement via YOUR server, never directly from the app:
  ///   1. App asks backend (e.g. api/fib_create_payment.php) to create a
  ///      payment; the backend calls the FIB API with its secret credentials
  ///      and returns the payment id + QR / deep link.
  ///   2. App opens the FIB app via the deep link.
  ///   3. Backend learns the outcome from FIB's status callback (or by
  ///      polling FIB's status endpoint) and credits coins/gems only when FIB
  ///      reports the payment as PAID. The app just re-reads profile.php.
  Future<void> buyWithFib(ShopPack pack) async {
    throw const PaymentNotAvailable(
      'FIB payments are not set up yet. (TODO: server-side FIB integration)',
    );
  }
}
