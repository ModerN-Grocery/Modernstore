import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modern_grocery/bloc/Banner_/GetAllBannerBloc/get_all_banner_bloc.dart';
import 'package:modern_grocery/bloc/Categories_/GetAllCategories/get_all_categories_bloc.dart';
import 'package:modern_grocery/bloc/Categories_/GetCategoryProducts/get_category_products_bloc.dart';
import 'package:modern_grocery/bloc/Product_/offerproduct/offerproduct_bloc.dart';
import 'package:modern_grocery/localization/app_localizations.dart';
import 'package:modern_grocery/services/language_service.dart';
import 'package:modern_grocery/ui/Home_/all_categories_page.dart';
import 'package:modern_grocery/ui/auth_/enter_screen.dart';
import 'package:modern_grocery/ui/bottom_navigationbar.dart';
import 'package:modern_grocery/ui/products/Product_list.dart';
import 'package:modern_grocery/ui/products/product_details.dart';
import 'package:modern_grocery/widgets/app_color.dart';
import 'package:modern_grocery/widgets/fontstyle.dart';
import 'package:modern_grocery/widgets/responsive.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../order/my_orders_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onFavTap;

  const HomePage({super.key, this.onFavTap});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin {
  final ValueNotifier<int> _currentBannerNotifier = ValueNotifier<int>(0);
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  bool _isGuest = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _checkTokenAndFetchData();
  }

  @override
  void dispose() {
    _currentBannerNotifier.dispose();
    super.dispose();
  }

  Future<void> _checkTokenAndFetchData({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final isGuest = token == null || token.isEmpty;
    if (mounted && _isGuest != isGuest) {
      setState(() => _isGuest = isGuest);
    } else {
      _isGuest = isGuest;
    }

    // Fetch data only when needed to avoid redundant rebuilds/lag
    if (mounted) {
      final categoriesBloc = BlocProvider.of<GetAllCategoriesBloc>(context);
      final bannerBloc = BlocProvider.of<GetAllBannerBloc>(context);
      final offerBloc = BlocProvider.of<OfferproductBloc>(context);

      if (forceRefresh || categoriesBloc.state is! GetAllCategoriesLoaded) {
        categoriesBloc.add(fetchGetAllCategories());
      }
      if (forceRefresh || bannerBloc.state is! GetAllBannerLoaded) {
        bannerBloc.add(FetchGetAllBannerEvent());
      }
      if (forceRefresh || offerBloc.state is! OfferproductLoaded) {
        offerBloc.add(fetchOfferproductEvent());
      }
    }
  }

  Future<bool> _ensureLoggedIn(LanguageService languageService) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null && token.isNotEmpty) {
      return true;
    }
    if (!mounted) return false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: const BorderSide(color: Color(0xFFF5E9B5), width: 1),
        ),
        title: Text(
          languageService.getString('please_login'),
          style: GoogleFonts.poppins(
            color: const Color(0xFFF5E9B5),
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          languageService.getString('skip_warning_message'),
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 14.sp,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              languageService.getString('cancel'),
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF5E9B5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const EnterScreen()),
                (route) => false,
              );
            },
            child: Text(
              languageService.getString('login'),
              style: GoogleFonts.poppins(
                color: const Color(0xFF0A0808),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        final lang = languageService.currentLanguage;

        return Scaffold(
          backgroundColor: const Color(
              0xFF0A0909), // Set background color for the whole screen
          body: RefreshIndicator(
            onRefresh: () => _checkTokenAndFetchData(
                forceRefresh: true), // Call the data fetching method on pull-to-refresh
            color: appColor.iconColor, // Customize the refresh indicator color
            backgroundColor: Colors
                .grey[900], // Customize the background of the refresh indicator
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            SizedBox(height: 16.h),
                    // Location and Search Bar
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/modern_logo_gold.png',
                                height: 38.h,
                                fit: BoxFit.contain,
                              ),
                              IconButton(
                                padding: EdgeInsetsDirectional.zero,
                                onPressed: () async {
                                  if (!await _ensureLoggedIn(languageService)) {
                                    return;
                                  }
                                  if (!mounted) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const MyOrdersPage()),
                                  );
                                },
                                icon: Column(
                                  children: [
                                    Icon(
                                      Icons.shopping_bag_outlined,
                                      color: appColor.iconColor,
                                      size: 24.sp,
                                    ),
                                    SizedBox(height: 3.h),
                                    Text('orders',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: appColor.heading2,
                                            fontSize: 12.sp))
                                  ],
                                ),
                              )
                            ],
                          ),

                          SizedBox(height: 18.h),
                          // Search Bar
                          GestureDetector(
                            onTap: () {
                                 Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          NavigationBarWidget(initialIndex: 1)),
                                 
                                );
                            },

                            child: SizedBox(
                              height: 48.h,
                              child: TextField(
                                onTap: () {
                                      Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          NavigationBarWidget(initialIndex: 1)),
                                 
                                );
                                },
                                decoration: InputDecoration(
                                  hintText: AppLocalizations.getString(
                                      'search_something', lang),
                                  hintStyle: fontStyles.primaryTextStyle,
                                  prefixIcon: Icon(Icons.search,
                                      color: Color(0x91FCF8E8)),
                                  filled: true,
                                  fillColor: Color(0xFF0A0909),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                    borderSide: BorderSide(
                                        color: appColor.secondaryText,
                                        width: 2.w),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                    borderSide: BorderSide(
                                        color: appColor.secondaryText,
                                        width: 2.w),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                    borderSide: BorderSide(
                                        color: appColor.secondaryText,
                                        width: 2.w),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 15.h, horizontal: 13.w),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 63.h),
                    // Banner Carousel
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 23.w),
                      child: Column(
                        children: [
                          // Banner section
                          BlocBuilder<GetAllBannerBloc, GetAllBannerState>(
                            builder: (context, state) {
                              if (state is GetAllBannerLoading) {
                                return _buildCarousalshimmer();
                              }

                              if (state is GetAllBannerError) {
                                final isAuthError = _isGuest ||
                                    state.errorMessage
                                        .contains('Unauthorized') ||
                                    state.errorMessage
                                        .contains('Authentication');
                                if (isAuthError) {
                                  return Container(
                                    height: 190.h,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 20.w, vertical: 16.h),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1C1C1C),
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: const Color(0x4DF5E9B5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.lock_outline,
                                            color: const Color(0xFFF5E9B5),
                                            size: 36.sp,
                                          ),
                                          SizedBox(height: 10.h),
                                          Text(
                                            AppLocalizations.getString(
                                                'please_login', lang),
                                            style: GoogleFonts.poppins(
                                              color: const Color(0xFFFCF8E8),
                                              fontSize: 15.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          SizedBox(height: 12.h),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFFF5E9B5),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10.r),
                                              ),
                                            ),
                                            onPressed: () {
                                              Navigator.of(context)
                                                  .pushAndRemoveUntil(
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        const EnterScreen()),
                                                (route) => false,
                                              );
                                            },
                                            child: Text(
                                              languageService
                                                  .getString('login'),
                                              style: GoogleFonts.poppins(
                                                color: const Color(0xFF0A0808),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                                return Container(
                                  height: 200.h,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    borderRadius: BorderRadius.circular(8.0.r),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          color: appColor.errorColor,
                                          size: 40.sp,
                                        ),
                                        SizedBox(height: 10.h),
                                        Text(
                                          AppLocalizations.getString(
                                              'failed_load_banners', lang),
                                          style: fontStyles.errorstyle,
                                        ),
                                        SizedBox(height: 5.h),
                                        Text(
                                          AppLocalizations.getString(
                                              'try_again_later', lang),
                                          style: fontStyles.errorstyle2,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (state is GetAllBannerLoaded) {
                                final banner = state.banner;

                                if (banner.banners.isEmpty) {
                                  return Container(
                                      height: 200.h,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[800],
                                        borderRadius:
                                            BorderRadius.circular(8.0.r),
                                      ),
                                      child: Center(
                                        child: Text(
                                          AppLocalizations.getString(
                                              'no_banners', lang),
                                          style: fontStyles.errorstyle2,
                                        ),
                                      ));
                                }

                                final bannerImages = banner.banners.toList();

                                return Column(
                                  children: [
                                    CarouselSlider(
                                      carouselController: _carouselController,
                                      items: bannerImages.map((imageUrl) {
                                        final String url =
                                            (imageUrl.images.isNotEmpty &&
                                                    imageUrl.images.isNotEmpty)
                                                ? imageUrl.images[0]
                                                : "";

                                        if (url.isEmpty ||
                                            !url.startsWith('http')) {
                                          return _buildErrorImage(lang);
                                        }

                                        return ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8.0.r),
                                          child: CachedNetworkImage(
                                            imageUrl: url,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            memCacheWidth: 800,
                                            maxWidthDiskCache: 800,
                                            errorWidget:
                                                (context, url, error) =>
                                                    _buildErrorImage(lang),
                                            placeholder: (context, url) =>
                                                Shimmer.fromColors(
                                              baseColor: Colors.grey[900]!,
                                              highlightColor: Colors.grey[800]!,
                                              child: Container(
                                                color: Colors.grey[800],
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                      options: CarouselOptions(
                                        height: Responsive.isTablet(context)
                                            ? 250
                                            : 222.h,
                                        aspectRatio: 16 / 9,
                                        viewportFraction:
                                            Responsive.isWide(context)
                                                ? 0.58
                                                : (Responsive.isTablet(context)
                                                    ? 0.72
                                                    : 0.98),
                                        initialPage: 0,
                                        enableInfiniteScroll:
                                            bannerImages.length > 1,
                                        reverse: false,
                                        autoPlay: bannerImages.length > 1,
                                        autoPlayInterval:
                                            const Duration(seconds: 3),
                                        autoPlayAnimationDuration:
                                            const Duration(milliseconds: 800),
                                        autoPlayCurve: Curves.fastOutSlowIn,
                                        enlargeCenterPage: true,
                                        enlargeFactor: 0.3,
                                        scrollDirection: Axis.horizontal,
                                        onPageChanged: (index, reason) {
                                          _currentBannerNotifier.value = index;
                                        },
                                      ),
                                    ),
                                    SizedBox(height: 22.h),
                                    if (bannerImages.length > 1)
                                      Padding(
                                        padding: EdgeInsets.only(top: 8.h),
                                        child: ValueListenableBuilder<int>(
                                          valueListenable:
                                              _currentBannerNotifier,
                                          builder: (context, activeIndex, _) {
                                            return AnimatedSmoothIndicator(
                                              activeIndex: activeIndex,
                                              count: bannerImages.length,
                                              effect: WormEffect(
                                                dotHeight: 8.h,
                                                dotWidth: 8.w,
                                                spacing: 5.w,
                                                activeDotColor: Colors.white,
                                                dotColor: Colors.grey,
                                              ),
                                              onDotClicked: (index) {
                                                _carouselController
                                                    .animateToPage(index);
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                  ],
                                );
                              }

                              return const SizedBox.shrink();
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    // Categories Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.getString('categories', lang),
                            style: fontStyles.heading2,
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const AllCategoriesPage()));
                            },
                            child: Text(
                                AppLocalizations.getString('see_all', lang),
                                style: fontStyles.bodyText),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    BlocBuilder<GetAllCategoriesBloc, GetAllCategoriesState>(
                      builder: (context, state) {
                        if (state is GetAllCategoriesLoading) {
                          return Shimmer.fromColors(
                            baseColor: Colors.grey[900]!,
                            highlightColor: Colors.grey[800]!,
                            child: SizedBox(
                              height: 120.h,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: 5,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                        left: index == 0 ? 24.w : 24.w,
                                        right: 10.w),
                                    child: Column(
                                      children: [
                                        CircleAvatar(
                                          radius: 40.r,
                                          backgroundColor: Colors.white,
                                        ),
                                        SizedBox(height: 10.h),
                                        Container(
                                          width: 60.w,
                                          height: 10.h,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        }
                        if (state is GetAllCategoriesError) {
                          if (_isGuest) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: Center(
                                child: Text(
                                  AppLocalizations.getString(
                                      'please_login', lang),
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 13.sp,
                                  ),
                                ),
                              ),
                            );
                          }
                          return Center(
                              child: Text(
                                  AppLocalizations.getString(
                                      'failed_load_categories', lang),
                                  style: fontStyles.errorstyle));
                        }
                        if (state is GetAllCategoriesLoaded) {
                          final Category = state.categories;

                          return SizedBox(
                            height: 120.h,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: Category.length,
                              itemBuilder: (context, index) {
                                final category = Category[index];
                                final String categoryName = category.name;
                                final String imageUrl = category.image;

                                final bool isNetworkImage =
                                    (imageUrl.startsWith('http'));

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => Product_list(
                                              CategoryId: category.id,
                                              nav_type: 'home')),
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: index == 0 ? 24.w : 10.w,
                                        right: 10.w),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 80.r,
                                          height: 80.r,
                                          decoration: BoxDecoration(
                                            color: Color(0xFFFCF8E8),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: const Color(0xFFFCF8E8),
                                              width: 0.8.w,
                                            ),
                                          ),
                                          // Wrap the child in ClipOval to ensure the image follows the circle shape
                                          child: ClipOval(
                                            child: isNetworkImage
                                                ? CachedNetworkImage(
                                                    imageUrl: imageUrl,
                                                    fit: BoxFit.cover,
                                                    memCacheWidth: 200,
                                                    memCacheHeight: 200,
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            Image.asset(
                                                      'assets/placeholder.png',
                                                      fit: BoxFit.cover,
                                                    ),
                                                  )
                                                : Image.asset(
                                                    imageUrl.isEmpty
                                                        ? 'assets/placeholder.png'
                                                        : imageUrl,
                                                    fit: BoxFit.cover,
                                                  ),
                                          ),
                                        ),
                                        SizedBox(height: 12.h),
                                        Text(
                                          categoryName,
                                          style: fontStyles.primaryTextStyle
                                              .copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: appColor.textColor2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                    // Best Deals Section
                    SizedBox(height: 16.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.getString('best_deals', lang),
                            style: fontStyles.heading2,
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const Product_list(
                                        CategoryId: 'offer', nav_type: 'home')),
                              );
                            },
                            child: Text(
                                AppLocalizations.getString('see_all', lang),
                                style: fontStyles.bodyText),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 0.h),
                          ],
                        ),
                      ),
                    BlocBuilder<OfferproductBloc, OfferproductState>(
                      builder: (context, state) {
                        if (state is OfferproductLoading) {
                          return SliverToBoxAdapter(child: _buildshimmer());
                        }

                        if (state is OfferproductLoaded) {
                          final bestDeals =
                              BlocProvider.of<OfferproductBloc>(context)
                                  .offerproductModel;
                          final items = bestDeals.data ?? [];

                          return SliverPadding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.w, vertical: 8.h),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    Responsive.gridColumns(context),
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                                mainAxisExtent:
                                    Responsive.productMainAxisExtent(context),
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final product = items[index];
                                  return GestureDetector(
                                    onTap: () async {
                                      if (!await _ensureLoggedIn(
                                          languageService)) {
                                        return;
                                      }
                                      if (!mounted) return;
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProductDetails(
                                            productId: product.id.toString(),
                                          ),
                                        ),
                                      );
                                    },
                                    child: ProductCard(
                                      product: {
                                        'name': (product.name ??
                                                AppLocalizations.getString(
                                                    'unknown', lang))
                                            .toString(),
                                        'basePrice': product.basePrice,
                                        'discountPercentage':
                                            product.discountPercentage,
                                        'rating': product.v ?? 0,
                                        'image':
                                            (product.images?.isNotEmpty ??
                                                    false)
                                                ? product.images![0].toString()
                                                : 'assets/placeholder.png',
                                      },
                                    ),
                                  );
                                },
                                childCount: items.length,
                              ),
                            ),
                          );
                        } else if (state is OfferproductError) {
                          return SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 24.w, vertical: 24.h),
                              child: Center(
                                child: Column(
                                  children: [
                                    Text(
                                      _isGuest
                                          ? AppLocalizations.getString(
                                              'please_login', lang)
                                          : AppLocalizations.getString(
                                              'failed_load_deals', lang),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                          color: Colors.white),
                                    ),
                                    if (_isGuest) ...[
                                      SizedBox(height: 12.h),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFF5E9B5),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.r),
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.of(context)
                                              .pushAndRemoveUntil(
                                            MaterialPageRoute(
                                                builder: (_) =>
                                                    const EnterScreen()),
                                            (route) => false,
                                          );
                                        },
                                        child: Text(
                                          languageService.getString('login'),
                                          style: GoogleFonts.poppins(
                                            color: const Color(0xFF0A0808),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        } else {
                          return const SliverToBoxAdapter(
                              child: SizedBox.shrink());
                        }
                      },
                    ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Helper widget to show a standard error image
  Widget _buildErrorImage(String lang) {
    return RepaintBoundary(
      child: Container(
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            color: Colors.grey[400],
            size: 50.sp,
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.getString('image_load_failed', lang),
            style: fontStyles.errorstyle2.copyWith(
              color: Colors.grey[400],
            ),
          ),
          ],
        ),
      ),
    );
  }
}

//
// --- FIX #4 (Product Card Image Logic) ---
//
class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductCard({super.key, required this.product});

  // Helper widget to safely display an image from a network URL or local asset
  Widget _buildProductImage(String imageUrl) {
    bool isNetworkImage = imageUrl.startsWith('http');

    if (isNetworkImage) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        memCacheWidth: 350,
        memCacheHeight: 350,
        placeholder: (context, url) => Container(
          color: Colors.grey[850],
        ),
        errorWidget: (context, url, error) => Image.asset(
          'assets/placeholder.png', // Fallback
          fit: BoxFit.cover,
        ),
      );
    } else {
      // Try to load as an asset, or use placeholder if path is bad
      return Image.asset(
        imageUrl.isEmpty ? 'assets/placeholder.png' : imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          'assets/placeholder.png', // Fallback
          fit: BoxFit.cover,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String imageUrl = product['image'] ?? 'assets/placeholder.png';

    final double basePrice = (product['basePrice'] is num)
        ? (product['basePrice'] as num).toDouble()
        : double.tryParse(product['basePrice']?.toString() ?? '0') ?? 0.0;

    final double discountPercentage = (product['discountPercentage'] is num)
        ? (product['discountPercentage'] as num).toDouble()
        : double.tryParse(product['discountPercentage']?.toString() ?? '0') ??
            0.0;

    final double discountedPrice = discountPercentage > 0
        ? basePrice * (1 - discountPercentage / 100)
        : basePrice;

    return RepaintBoundary(
      child: Container(
      width: 140.w,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height:  190.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF8E8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  // Clip the image to the container's border radius
                  clipBehavior: Clip.hardEdge,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: _buildProductImage(imageUrl), // <-- USE HELPER
                  ),
                ),
                // Align(
                //   alignment: Alignment.bottomRight,
                //   child: Container(
                //     decoration: const BoxDecoration(
                //       color: Color(0xFFFFFFFF),
                //       shape: BoxShape.circle,
                //     ),
                //     child: IconButton(
                //       icon:
                //           const Icon(Icons.add, color: Colors.black, size: 18),
                //       onPressed: () {
                //         // Add to cart logic here
                //       },
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            product['name'] ?? 'Unknown',
            style: GoogleFonts.poppins(
              color: const Color(0xFFFCF8E8),
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 5.h),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   children: List.generate(5, (starIndex) {
          //     return Icon(
          //       starIndex < (product['rating'] ?? 0)
          //           ? Icons.star
          //           : Icons.star_border,
          //       color: Colors.amberAccent,
          //       size: 14.sp,
          //     );
          //   }),
          // ),
          SizedBox(height: 5.h),
          Column(
            children: [
              if (discountPercentage > 0)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        children: [
                          Text(
                            "₹ ${discountedPrice.toStringAsFixed(0)}",
                            style: TextStyle(
                                color: const Color(0xFFFFFFFF),
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            "MRP ₹${basePrice.toStringAsFixed(0)}",
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12.sp,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: Colors.grey),
                          ),
                        ],
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        "${discountPercentage.toInt()}% OFF",
                        style: TextStyle(
                            color: const Color.fromARGB(255, 98, 199, 101),
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          ],
        ),
      ),
    );
  }
}

Widget _buildshimmer() {
  return SizedBox(
    height: 200.h,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(
            left: index == 0 ? 20.w : 10.w,
            right: 10.w,
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[900]!,
            highlightColor: Colors.grey[700]!,
            child: Container(
              width: 140.w,
              decoration: BoxDecoration(
                color: Colors.grey[850],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 120.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget _buildCarousalshimmer() {
  return Shimmer.fromColors(
    baseColor: Colors.grey[900]!,
    highlightColor: Colors.grey[800]!,
    child: CarouselSlider(
      options: CarouselOptions(
        height: 200.h,
        aspectRatio: 16 / 9,
        viewportFraction: 0.8,
        initialPage: 0,
        enableInfiniteScroll: true,
        enlargeCenterPage: true,
        enlargeFactor: 0.3,
        scrollDirection: Axis.horizontal,
      ),
      items: [1, 2, 3].map((i) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              width: MediaQuery.of(context).size.width,
              margin: EdgeInsets.symmetric(horizontal: 5.0.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0.r),
              ),
            );
          },
        );
      }).toList(),
    ),
  );
}
