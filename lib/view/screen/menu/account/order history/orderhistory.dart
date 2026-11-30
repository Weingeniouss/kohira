// ignore_for_file: deprecated_member_use, prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_constructors_in_immutables, avoid_unnecessary_containers

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:kohira/controller/user_inerface/menu/account/orderhistory.dart';
import 'package:kohira/view/screen/credentials/login.dart';
import 'package:kohira/view/screen/menu/account/order%20history/orderdetails.dart';
import 'package:kohira/view/utils/app_color.dart';
import 'package:kohira/view/utils/app_constants.dart';
import 'package:kohira/view/utils/widget/horizontalpading.dart';
import 'package:lottie/lottie.dart';
import 'package:kohira/view/utils/app_string.dart';
import '../../../../utils/app_icon.dart';
import '../../../../utils/app_json.dart';
import '../../../../utils/widget/aapbar.dart';

List extractOrdersList(dynamic rawData) {
  if (rawData == null) return [];
  if (rawData is List) return rawData;
  if (rawData is Map) {
    if (rawData['orders'] is List) return rawData['orders'];
    if (rawData['data'] is Map) {
      final subData = rawData['data'];
      if (subData['orders'] is List) return subData['orders'];
      if (subData is List) return subData;
    }
    if (rawData['data'] is List) return rawData['data'];
  }
  return [];
}

String _orderField(dynamic item, List<String> keys, {String fallback = ''}) {
  if (item is! Map) return fallback;
  for (final key in keys) {
    final value = item[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString().trim();
    }
  }
  return fallback;
}

String _shipToAddress(dynamic item) {
  if (item is! Map) return '-';

  final direct = _orderField(item, [
    'ship_to',
    'shipping_address',
    'shippingAddress',
    'address',
    'full_address',
  ]);
  if (direct.isNotEmpty) return direct;

  final users = item['users'] ?? item['user'] ?? item['shipping'];
  if (users is Map) {
    final parts = <String>[
      users['address']?.toString() ?? '',
      users['address2']?.toString() ?? '',
      users['city']?.toString() ?? '',
      users['state']?.toString() ?? '',
      users['zipcode']?.toString() ?? users['zip']?.toString() ?? '',
    ].where((e) => e.trim().isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(', ');
  }

  return '-';
}

String _formatOrderTotal(dynamic item) {
  final raw =
      _orderField(item, ['totalamount', 'amount', 'total', 'order_total']);
  if (raw.isEmpty) return '₹ 0';
  final value = double.tryParse(raw.replaceAll(',', '')) ?? 0;
  final formatted = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹ ',
    decimalDigits: value % 1 == 0 ? 0 : 2,
  ).format(value);
  return formatted;
}

class Orderhistory extends StatelessWidget {
  final order = Get.put(OrderhistoryControll());

  Orderhistory({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      appBar: Appbar(
        lefticon: AppIcon.left,
        hedingname_2: AppString.Order,
        suffixicon_1: AppIcon.like,
        suffixicon_2: AppIcon.shop,
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(color: AppColor.white_color),
        child: Obx(() {
          if (tokans.isEmpty) {
            return _buildUnauthenticatedState(isTablet);
          }

          if (order.order.isLoading.value) {
            return _buildLoadingState();
          }

          final oderList = extractOrdersList(order.order.data);
          if (oderList.isEmpty) {
            return _buildEmptyState();
          }

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 750 : double.infinity,
              ),
              child: _buildOrderList(oderList, isTablet),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildUnauthenticatedState(bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline,
              size: isTablet ? 80 : 64, color: AppColor.pink_color),
          SizedBox(height: 16),
          Text(
            AppString.pleaseSignInToViewOrders,
            style: TextStyle(
              fontSize: isTablet ? 16 : 15,
              fontWeight: FontWeight.w500,
              color: AppColor.black_color,
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            width: isTablet ? 200 : 180,
            height: isTablet ? 48 : 44,
            child: ElevatedButton(
              onPressed: () => Get.to(() => Login()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.pink_color,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                AppString.signin,
                style: TextStyle(
                  color: AppColor.white_color,
                  fontWeight: FontWeight.bold,
                  fontSize: isTablet ? 15 : 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: CircularProgressIndicator(color: AppColor.pink_color),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Lottie.asset(AppJson.noData),
    );
  }

  Widget _buildOrderList(List oderList, bool isTablet) {
    return horizontalpadding(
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
          Expanded(
            child: ListView.separated(
              itemCount: oderList.length,
              physics: const BouncingScrollPhysics(),
              separatorBuilder: (_, __) => SizedBox(height: isTablet ? 16 : 12),
              itemBuilder: (BuildContext context, int index) {
                final item = oderList[index] ?? {};
                return _buildOrderCard(item, isTablet);
              },
            ),
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildOrderCard(dynamic item, bool isTablet) {
    final orderId = _orderField(item, ['order_no', 'order_id', 'id']);
    final date = _orderField(item, ['order_date', 'date', 'created_at']);
    final shipTo = _shipToAddress(item);
    final total = _formatOrderTotal(item);
    final status = _orderField(
        item, ['status', 'order_status', 'current_status'],
        fallback: AppString.pending);
    final idForDetails = _orderField(item, ['id', 'order_id', 'order_no']);

    return Container(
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
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isTablet ? 14 : 12,
            ),
            color: AppColor.Appbercolor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppString.orderDetailsUpper,
                  style: TextStyle(
                    fontSize: isTablet ? 14 : 12,
                    fontWeight: FontWeight.w700,
                    color: AppColor.black_color,
                    letterSpacing: 0.2,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    if (idForDetails.isEmpty) return;
                    Get.to(() => Orderdetails(id: idForDetails));
                  },
                  child: Text(
                    AppString.view,
                    style: TextStyle(
                      fontSize: isTablet ? 14 : 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pink_color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _detailRow(AppString.orderIdLabel, orderId,
              isTablet: isTablet, isFirst: true),
          _detailRow(AppString.dateLabel, date, isTablet: isTablet),
          _detailRow(AppString.shipToLabel, shipTo, isTablet: isTablet),
          _detailRow(AppString.orderTotalLabel, total, isTablet: isTablet),
          _detailRow(AppString.statusLabel, status,
              isTablet: isTablet, isStatus: true),
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    required bool isTablet,
    bool isStatus = false,
    bool isFirst = false,
  }) {
    final labelFontSize = isTablet ? 14.0 : 12.0;
    final valueFontSize = isTablet ? 14.0 : 12.0;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: isFirst
              ? BorderSide.none
              : BorderSide(color: AppColor.lightDivider),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: isTablet ? 160.0 : 110.0,
              padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: isTablet ? 14 : 12,
              ),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: AppColor.lightDivider),
                ),
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: labelFontSize,
                  fontWeight: FontWeight.w700,
                  color: AppColor.black_color,
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: isTablet ? 12 : 10,
                ),
                alignment: Alignment.centerLeft,
                child: isStatus
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColor.pink_color,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            value,
                            style: TextStyle(
                              fontSize: isTablet ? 13.0 : 11.0,
                              fontWeight: FontWeight.w500,
                              color: AppColor.pink_color,
                            ),
                          ),
                        ),
                      )
                    : Text(
                        value,
                        style: TextStyle(
                          fontSize: valueFontSize,
                          fontWeight: FontWeight.w400,
                          color: AppColor.black_color,
                          height: 1.35,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
