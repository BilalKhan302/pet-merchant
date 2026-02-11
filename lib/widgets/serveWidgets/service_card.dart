import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import '../../models/serviceModels/merchant_service_models.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/serviceProvider/merchant_service_provider.dart';
import '../../views/storeScreens/service_edit_screen.dart';

class ServiceCard extends StatelessWidget {
  final MerchantServiceItem service;
  final WidgetRef ref;

  const ServiceCard({super.key, required this.service, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            service.name,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            service.description,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 4.h,
            children: service.tags
                .split(',')
                .where((t) => t.trim().isNotEmpty)
                .map((tag) => _buildTag(tag.trim()))
                .toList(),
          ),
          SizedBox(height: 16.h),
          Text(
            _getPriceText(),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              _buildInfoColumn(
                ref.tr('serve_duration_label'),
                '${service.duration} ${ref.tr('service_duration_unit')}',
              ),
              SizedBox(width: 24.w),
              _buildInfoColumn(
                ref.tr('serve_applicable_label'),
                service.petTypes
                    .split(',')
                    .where((e) => e.trim().isNotEmpty)
                    .map((e) => ref.tr('pet_type_${e.trim()}'))
                    .join(', '),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Align(
            alignment: Alignment.centerLeft,
            child: _buildInfoColumn(
              ref.tr('serve_status_label'),
              ref.tr(
                service.status == 1
                    ? 'service_status_available'
                    : 'service_status_removed',
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Divider(height: 1, color: Colors.grey[100]),
          SizedBox(height: 16.h),
          Row(
            children: [
              _buildActionButton(
                ref.tr('serve_btn_edit'),
                AppColors.primary,
                true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ServiceEditScreen(service: service),
                    ),
                  );
                },
              ),
              SizedBox(width: 12.w),
              _buildActionButton(
                ref.tr('serve_btn_delete'),
                Colors.red,
                false,
                onTap: () => _showDeleteDialog(context),
              ),
              SizedBox(width: 12.w),
              _buildActionButton(
                ref.tr(
                  service.status == 1
                      ? 'serve_btn_removed'
                      : 'serve_btn_available',
                ),
                Colors.grey[600]!,
                false,
                isThreeLine: true,
                onTap: () {
                  ref
                      .read(merchantServiceProvider.notifier)
                      .updateStatus(service.id, service.status == 1 ? 0 : 1);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ref.tr('common_delete')),
        content: Text(ref.tr('common_delete_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ref.tr('common_cancel')),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(merchantServiceProvider.notifier)
                  .deleteService(service.id);
              Navigator.pop(context);
            },
            child: Text(
              ref.tr('common_confirm'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  String _getPriceText() {
    // Note: The API model doesn't seem to have priceUnit,
    // we'll default to the standard currency or check if it's in the tags/metadata if needed.
    return ref
        .tr('serve_price_unit')
        .replaceFirst('{price}', service.price.toStringAsFixed(0));
  }

  Widget _buildTag(String tag) {
    Color color;
    Color bgColor;
    String labelKey;

    if (tag.toLowerCase() == 'popular') {
      color = Colors.red;
      bgColor = Colors.red[50]!;
      labelKey = 'serve_tag_popular';
    } else if (tag.toLowerCase() == 'recommend') {
      color = Colors.green;
      bgColor = Colors.green[50]!;
      labelKey = 'serve_tag_recommend';
    } else {
      color = Colors.blue;
      bgColor = Colors.blue[50]!;
      labelKey = 'serve_tag_new';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        ref.tr(labelKey),
        style: TextStyle(
          color: color,
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    bool isSolid, {
    bool isThreeLine = false,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 50.h,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            color: isSolid ? color : Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSolid ? Colors.transparent : Colors.grey[300]!,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSolid ? Colors.white : color,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
