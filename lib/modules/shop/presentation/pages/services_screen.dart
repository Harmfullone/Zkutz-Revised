import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/edit_service_screen.dart';
import 'package:zkutz_barber/modules/shop/widgets/service_card_widget.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/add_service_screen.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';

class ServicesScreen extends StatefulWidget {
  final String shopId;
  final String token;

  const ServicesScreen({super.key, required this.shopId, required this.token});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  List<Map<String, dynamic>> _services = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final services = await ShopService.getAllShopServices(
        shopId: widget.shopId,
        token: widget.token,
      );

      if (mounted) {
        setState(() {
          _services = services;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error loading services: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToAddService() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                AddServiceScreen(shopId: widget.shopId, token: widget.token),
      ),
    ).then((result) {
      if (result == true) {
        _fetchServices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Services',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.white),
            onPressed: _fetchServices,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddService,
        backgroundColor: AppColors.white,
        child: Icon(Icons.add, color: AppColors.primary, size: 30.sp),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: AppColors.white));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64.sp, color: AppColors.rejected),
            SizedBox(height: 16.h),
            Text(
              'Error Loading Services',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                _error!,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.white.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _fetchServices,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
              ),
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.design_services,
              size: 64.sp,
              color: AppColors.white.withValues(alpha: 0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              'No Services Added',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Add services to your shop to start receiving bookings',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.white.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 0.7,
        ),
        itemCount: _services.length,
        itemBuilder: (context, index) {
          final service = _services[index];
          return ServiceCardWidget(
            service: service,
            onEdit: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => EditServiceScreen(
                        shopId: widget.shopId,
                        token: widget.token,
                        service: service,
                      ),
                ),
              ).then((result) {
                if (result == true) _fetchServices();
              });
            },
            onDelete: () {
              _fetchServices();
            },
          );
        },
      ),
    );
  }
}
