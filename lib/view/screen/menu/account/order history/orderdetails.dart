// ignore_for_file: deprecated_member_use, prefer_const_constructors, prefer_const_literals_to_create_immutables, unused_local_variable, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:kohira/controller/API/menu/account/myOrderDetails.dart';
import 'package:kohira/view/utils/app_color.dart';
import 'package:kohira/view/utils/app_string.dart';
import 'package:kohira/view/utils/widget/horizontalpading.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../utils/app_icon.dart';
import '../../../../utils/app_json.dart';
import '../../../../utils/widget/aapbar.dart';

class Orderdetails extends StatefulWidget {
  final String id;

  const Orderdetails({super.key, required this.id});

  @override
  State<Orderdetails> createState() => _OrderdetailsState();
}

class _OrderdetailsState extends State<Orderdetails> {
  final orderdetails = Get.put(Myorderdetails());
  final _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹ ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    orderdetails.myorderdatails(widget.id);
  }

  Map get _order {
    final data = orderdetails.data;
    if (data['orders'] is Map) return data['orders'] as Map;
    return {};
  }

  Map get _users {
    final users = _order['users'];
    if (users is Map) return users;
    return {};
  }

  List get _items {
    final list = _order['order_detail'];
    if (list is List) return list;
    return [];
  }

  String _str(dynamic value, {String fallback = '-'}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return fallback;
    return text;
  }

  double _num(dynamic value) =>
      double.tryParse(value?.toString().replaceAll(',', '') ?? '') ?? 0;

  String _money(dynamic value) => _currency.format(_num(value));

  String _shippingMethod() {
    final method = _str(_order['shipping_method'], fallback: '');
    if (method.isNotEmpty && method != '-') return method;
    final charge = _num(_order['shippingcharge']);
    return charge <= 0 ? AppString.freeShipping : _money(charge);
  }

  String _shippingAddressText() {
    final users = _users;
    final parts = <String>[
      _str(users['address'], fallback: ''),
      _str(users['address2'], fallback: ''),
      _str(users['city'], fallback: ''),
      _str(users['state'], fallback: ''),
      _str(users['pincode'] ?? users['zipcode'], fallback: ''),
    ].where((e) => e.isNotEmpty && e != '-').toList();

    try {
      final addresses = _order['order_addresses_data'];
      if (addresses is List && addresses.isNotEmpty) {
        final country =
            addresses[0]?['order_country_data']?['name']?.toString() ?? '';
        if (country.trim().isNotEmpty) parts.add(country.trim());
      }
    } catch (_) {}

    if (parts.isEmpty) return '-';
    return parts.join(', ');
  }

  String _phone() => _str(
        _users['mobile'] ??
            _users['phone'] ??
            _users['phonenumber'] ??
            _users['contact'],
        fallback: '',
      );

  String _email() => _str(_users['email'] ?? _users['email_id'], fallback: '');

  Future<void> _launchTel(String phone) async {
    final uri = Uri.parse('tel:${phone.replaceAll(' ', '')}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchMail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      appBar: Appbar(
        lefticon: AppIcon.left,
        hedingname_2: AppString.orderDetailsHistory,
        suffixicon_1: AppIcon.like,
        suffixicon_2: AppIcon.shop,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColor.white_color,
        child: Obx(() {
          if (orderdetails.isLoading.value) {
            return Center(
              child: Lottie.asset(AppJson.loading2, width: 120, height: 120),
            );
          }

          if (_order.isEmpty) {
            return Center(child: Lottie.asset(AppJson.noData));
          }

          final subTotal = _num(_order['totalamount']);
          final discount = _num(_order['discountamt']);
          final tax = _num(_order['globaltaxcharge']);
          final shipping = _num(_order['shippingcharge']);
          final wallet = _num(_order['walletAmount']);
          final payable = subTotal - discount + tax + shipping - wallet;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 750 : double.infinity,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: horizontalpadding(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: isTablet ? 20 : 16),
                      Text(
                        AppString.myOrders,
                        style: TextStyle(
                          fontSize: isTablet ? 20 : 16,
                          fontWeight: FontWeight.w700,
                          color: AppColor.black_color,
                        ),
                      ),
                      SizedBox(height: isTablet ? 16 : 12),
                      _orderDetailsCard(isTablet),
                      SizedBox(height: isTablet ? 16 : 12),
                      _shippingAddressCard(isTablet),
                      SizedBox(height: isTablet ? 16 : 12),
                      ..._items.asMap().entries.map((entry) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: isTablet ? 16 : 12),
                          child: _productCard(entry.value, entry.key, isTablet),
                        );
                      }),
                      _orderSummaryCard(
                        subTotal: subTotal,
                        discount: discount,
                        tax: tax,
                        shipping: shipping,
                        payable: payable,
                        isTablet: isTablet,
                      ),
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required Widget child,
    required bool isTablet,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColor.white_color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isTablet ? 14 : 12,
            ),
            color: AppColor.Appbercolor,
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                fontWeight: FontWeight.w700,
                color: AppColor.black_color,
                letterSpacing: 0.2,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _orderDetailsCard(bool isTablet) {
    final orderId = _str(_order['order_no'] ?? _order['id']);
    final date = _str(_order['order_date']);
    final payment = _str(_order['paymenttype'] ?? _order['payment_method']);
    final txn = _str(
      _order['payment_transaction_id'] ?? _order['transaction_id'],
      fallback: '-',
    );

    return _sectionCard(
      title: AppString.orderDetailsUpper,
      isTablet: isTablet,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 16 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _labeledValue(AppString.orderIdColon, orderId, isTablet),
                    SizedBox(height: 8),
                    _labeledValue(AppString.dateAddedColon, date, isTablet),
                    SizedBox(height: 8),
                    _labeledValue(AppString.shippingMethodColon,
                        _shippingMethod(), isTablet),
                  ],
                ),
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColor.lightDivider,
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 16 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _labeledValue(
                        AppString.paymentMethodColon, payment, isTablet),
                    SizedBox(height: 8),
                    _labeledValue(AppString.transactionIdColon, txn, isTablet),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _labeledValue(String label, String value, bool isTablet) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label ',
            style: TextStyle(
              fontSize: isTablet ? 13.0 : 11.5,
              fontWeight: FontWeight.w600,
              color: AppColor.black_color,
            ),
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              fontSize: isTablet ? 13.0 : 11.5,
              fontWeight: FontWeight.w400,
              color: AppColor.grey_color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _shippingAddressCard(bool isTablet) {
    final phone = _phone();
    final email = _email();

    return _sectionCard(
      title: AppString.shippingAddressUpper,
      isTablet: isTablet,
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _shippingAddressText(),
              style: TextStyle(
                fontSize: isTablet ? 14.0 : 12.0,
                fontWeight: FontWeight.w400,
                color: AppColor.black_color,
                height: 1.4,
              ),
            ),
            if (phone.isNotEmpty) ...[
              SizedBox(height: 10),
              GestureDetector(
                onTap: () => _launchTel(phone),
                child: Row(
                  children: [
                    Icon(Icons.phone,
                        size: isTablet ? 18 : 16, color: AppColor.orderLinkColor),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        phone.startsWith('+') ? phone : '+91 $phone',
                        style: TextStyle(
                          fontSize: isTablet ? 14.0 : 12.0,
                          color: AppColor.orderLinkColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (email.isNotEmpty) ...[
              SizedBox(height: 8),
              GestureDetector(
                onTap: () => _launchMail(email),
                child: Row(
                  children: [
                    Icon(Icons.email_outlined,
                        size: isTablet ? 18 : 16, color: AppColor.orderLinkColor),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        email,
                        style: TextStyle(
                          fontSize: isTablet ? 14.0 : 12.0,
                          color: AppColor.orderLinkColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _productCard(dynamic item, int index, bool isTablet) {
    final jewelry = (item is Map ? item['jewelery'] : null) is Map
        ? item['jewelery'] as Map
        : <dynamic, dynamic>{};

    final image = _str(
      jewelry['default'] is Map ? jewelry['default']['path'] : null,
      fallback: '',
    );
    final title = _str(jewelry['title'], fallback: AppString.product);
    final metalStamp = _str(
        jewelry['metal_stamp'] is Map
            ? jewelry['metal_stamp']['paraname']
            : null,
        fallback: '');
    final metalType = _str(
        jewelry['metal_type'] is Map ? jewelry['metal_type']['paraname'] : null,
        fallback: '');
    final metal = [metalStamp, metalType]
        .where((e) => e.isNotEmpty && e != '-')
        .join(' ');
    final clarity = _str(jewelry['clarity'], fallback: '-');
    final sku = _str(jewelry['sku'] ?? jewelry['skucode'] ?? jewelry['code'],
        fallback: '-');
    final status = _str(
      jewelry['order_current_status'] is Map
          ? jewelry['order_current_status']['customerstatuscaption']
          : item['status'],
      fallback: AppString.orderPlaced,
    );
    final qty = _str(item is Map ? item['qty'] : 1, fallback: '1');
    final price = _num(
      item is Map
          ? (item['price'] ?? jewelry['setting_price'] ?? item['amount'])
          : jewelry['setting_price'],
    );
    final original = _num(
      jewelry['mrp'] ??
          jewelry['original_price'] ??
          jewelry['compare_price'] ??
          item['mrp'],
    );
    final amount = _num(
      item is Map
          ? (item['amount'] ?? item['total'] ?? (price * (_num(qty))))
          : price,
    );
    final date = _str(_order['order_date']);

    final leftWidth = isTablet ? 160.0 : 110.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColor.white_color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: leftWidth,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 10),
                  color: AppColor.Appbercolor,
                  child: Text(
                    AppString.imageHeader,
                    style: TextStyle(
                      fontSize: isTablet ? 13 : 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: AppColor.lightDivider,
                ),
                Expanded(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: isTablet ? 12 : 10,
                    ),
                    color: AppColor.Appbercolor,
                    child: Text(
                      AppString.productDetailsHeader.toUpperCase(),
                      style: TextStyle(
                        fontSize: isTablet ? 13 : 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: leftWidth,
                  padding: EdgeInsets.all(isTablet ? 12 : 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: AppColor.lightDivider),
                    ),
                  ),
                  child: image.isEmpty
                      ? Icon(AppIcon.brokenImage, color: AppColor.grey_color)
                      : Image.network(
                          image,
                          fit: BoxFit.contain,
                          cacheWidth: 280,
                          errorBuilder: (_, __, ___) => Icon(
                            AppIcon.brokenImage,
                            color: AppColor.grey_color,
                          ),
                        ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(isTablet ? 14 : 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: isTablet ? 15 : 13,
                            fontWeight: FontWeight.w700,
                            color: AppColor.black_color,
                          ),
                        ),
                        SizedBox(height: 6),
                        _productMeta(AppString.metalLabel.replaceAll(':', ''),
                            metal.isEmpty ? '-' : metal, isTablet),
                        _productMeta(
                            AppString.diamondQuality, clarity, isTablet),
                        _productMeta(AppString.sku, sku, isTablet),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _kvRow(AppString.dateLabel, Text(date), leftWidth, isTablet),
          _kvRow(
            AppString.statusLabel,
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColor.chipBorderColor),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: isTablet ? 13 : 11,
                  fontWeight: FontWeight.w500,
                  color: AppColor.black_color,
                ),
              ),
            ),
            leftWidth,
            isTablet,
          ),
          _kvRow(AppString.qty, Text(qty), leftWidth, isTablet),
          _kvRow(
            AppString.priceLabel,
            Row(
              children: [
                Text(
                  _money(price),
                  style: TextStyle(
                    fontSize: isTablet ? 14 : 12,
                    fontWeight: FontWeight.w500,
                    color: AppColor.black_color,
                  ),
                ),
                if (original > price && original > 0) ...[
                  SizedBox(width: 8),
                  Text(
                    _money(original),
                    style: TextStyle(
                      fontSize: isTablet ? 12 : 10,
                      color: AppColor.strikeRed,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: AppColor.strikeRed,
                    ),
                  ),
                ],
              ],
            ),
            leftWidth,
            isTablet,
          ),
          _kvRow(
              AppString.amountLabel, Text(_money(amount)), leftWidth, isTablet),
          _kvRow(AppString.action, Text('-'), leftWidth, isTablet),
        ],
      ),
    );
  }

  Widget _productMeta(String label, String value, bool isTablet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: TextStyle(
                fontSize: isTablet ? 13.0 : 11.0,
                fontWeight: FontWeight.w500,
                color: AppColor.black_color,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: isTablet ? 13.0 : 11.0,
                fontWeight: FontWeight.w400,
                color: AppColor.grey_color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kvRow(String label, Widget value, double leftWidth, bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColor.lightDivider),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: leftWidth,
              padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: isTablet ? 12 : 10,
              ),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: AppColor.Appbercolor.withOpacity(0.55),
                border: Border(
                  right: BorderSide(color: AppColor.lightDivider),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 13 : 11,
                  fontWeight: FontWeight.w700,
                  color: AppColor.black_color,
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: isTablet ? 10 : 8,
                ),
                alignment: Alignment.centerLeft,
                child: DefaultTextStyle(
                  style: TextStyle(
                    fontSize: isTablet ? 13 : 11,
                    fontWeight: FontWeight.w400,
                    color: AppColor.black_color,
                  ),
                  child: value,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderSummaryCard({
    required double subTotal,
    required double discount,
    required double tax,
    required double shipping,
    required double payable,
    required bool isTablet,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isTablet ? 14 : 12,
            ),
            color: AppColor.summaryHeaderBg,
            child: Text(
              AppString.orderSummaryUpper,
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                fontWeight: FontWeight.w700,
                color: AppColor.white_color,
                letterSpacing: 0.3,
              ),
            ),
          ),
          _summaryRow(AppString.subTotal, _money(subTotal), isTablet: isTablet),
          _summaryRow(AppString.couponDiscount, _money(discount),
              isTablet: isTablet),
          _summaryRow(AppString.tax3Percent, _money(tax), isTablet: isTablet),
          _summaryRow(
            AppString.shippingAndHandling,
            shipping <= 0 ? AppString.free : _money(shipping),
            valueColor: shipping <= 0 ? AppColor.grey_color : null,
            isTablet: isTablet,
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isTablet ? 16 : 14,
            ),
            color: AppColor.summaryFooterBg,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppString.totalPayable,
                  style: TextStyle(
                    fontSize: isTablet ? 15 : 13,
                    fontWeight: FontWeight.w700,
                    color: AppColor.white_color,
                  ),
                ),
                Text(
                  _money(payable < 0 ? 0 : payable),
                  style: TextStyle(
                    fontSize: isTablet ? 15 : 13,
                    fontWeight: FontWeight.w700,
                    color: AppColor.white_color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {Color? valueColor, required bool isTablet}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isTablet ? 12 : 10,
      ),
      decoration: BoxDecoration(
        color: AppColor.white_color,
        border: Border(
          bottom: BorderSide(color: AppColor.lightDivider),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 14 : 12,
              fontWeight: FontWeight.w500,
              color: AppColor.black_color,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 14 : 12,
              fontWeight: FontWeight.w500,
              color: valueColor ?? AppColor.black_color,
            ),
          ),
        ],
      ),
    );
  }
}
