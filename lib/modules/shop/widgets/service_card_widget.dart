import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';

class ServiceCardWidget extends StatelessWidget {
  final Map<String, dynamic> service;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;

  const ServiceCardWidget({
    super.key,
    required this.service,
    this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final serviceName = service['service_name'] ?? 'Unknown Service';
    final price = service['price'] ?? '0.00';
    final duration = service['duration_in_secs'];

    // Fix: Extract image_url from the images array
    String? imageUrl;
    if (service['images'] != null && service['images'] is List) {
      final images = service['images'] as List;
      if (images.isNotEmpty && images[0] is Map) {
        imageUrl = images[0]['image_url'];
      }
    }

    // Convert duration from seconds to readable format
    String durationText = '';
    if (duration != null) {
      final durationInSeconds = double.tryParse(duration.toString()) ?? 0;
      final minutes = (durationInSeconds / 60).round();
      durationText = '${minutes}min';
    }

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image container with fixed dimensions
            Container(
              width: 160.w,
              height: 160.h,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child:
                    imageUrl != null && imageUrl.isNotEmpty
                        ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            print('Error loading image: $error');
                            return Container(
                              color: Colors.grey[800],
                              child: Icon(
                                Icons.content_cut,
                                size: 50.sp,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            );
                          },
                        )
                        : Container(
                          color: Colors.grey[800],
                          child: Icon(
                            Icons.content_cut,
                            size: 50.sp,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
              ),
            ),
            SizedBox(height: 6.h),
            // Service name and price row with padding
            Flexible(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        serviceName,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '\$ ${(int.tryParse(price.toString().split('.')[0]) ?? 0)}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (durationText.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  durationText,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ],
        ),

        Positioned(
          top: 8,
          right: 8,
          child: PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.white),
            color: AppColors.customCardBackgroundColor, // dark background
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            onSelected: (value) {
              if (value == 'edit') onEdit?.call();
              if (value == 'delete') _showDeleteDialog(context);
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: AppColors.white, size: 18.sp),
                        SizedBox(width: 8.w),
                        Text('Edit', style: TextStyle(color: AppColors.white)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete,
                          color: AppColors.rejected,
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Delete',
                          style: TextStyle(color: AppColors.rejected),
                        ),
                      ],
                    ),
                  ),
                ],
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text('Delete Service'),
            content: Text(
              'Are you sure you want to delete "${service['service_name']}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  onDelete();
                },
                child: Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }
}
