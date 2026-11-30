// ignore_for_file: must_be_immutable, strict_top_level_inference, prefer_const_constructors, avoid_unnecessary_containers, use_key_in_widget_constructors, deprecated_member_use, non_constant_identifier_names, prefer_const_literals_to_create_immutables, prefer_const_constructors_in_immutables, avoid_print, use_build_context_synchronously

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:kohira/controller/API/menu/home/homejewelry.dart';
import 'package:kohira/controller/API/menu/home/news_list.dart';
import 'package:kohira/controller/API/menu/home/offer_banner.dart';
import 'package:kohira/controller/page_controllers/home_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kohira/controller/user_inerface/menu/home/menuwidget/homedashbord.dart';
import 'package:kohira/controller/user_inerface/menu/overStore/store_locations_controller.dart';
import 'package:kohira/modal/menu/home/dashboard.dart';
import 'package:kohira/modal/menu/home/store_locations.dart';
import 'package:kohira/view/screen/menu/category/showproduct.dart';
import 'package:kohira/view/screen/menu/home/menuwidget/drawer.dart';
import 'package:kohira/view/utils/app_color.dart';
import 'package:kohira/view/utils/app_image.dart';
import 'package:kohira/view/utils/app_string.dart';
import 'package:shimmer/shimmer.dart';
import '../../../utils/app_icon.dart';
import '../../../utils/app_logo.dart';
import '../../../utils/widget/aapbar.dart';
import '../../../utils/widget/horizontalpading.dart';
import '../../../utils/widget/inputField.dart';
import '../../../utils/widget/video.dart';
import 'Search.dart';

Homedashbord getHomedashbord() => Get.isRegistered<Homedashbord>()
    ? Get.find<Homedashbord>()
    : Get.put(Homedashbord());

OfferBannerCalling getOfferBannerCalling() =>
    Get.isRegistered<OfferBannerCalling>()
        ? Get.find<OfferBannerCalling>()
        : Get.put(OfferBannerCalling());

StoreLocationsController getStoreLocationsController() =>
    Get.isRegistered<StoreLocationsController>()
        ? Get.find<StoreLocationsController>()
        : Get.put(StoreLocationsController());

NewsListCalling getNewsListCalling() => Get.isRegistered<NewsListCalling>()
    ? Get.find<NewsListCalling>()
    : Get.put(NewsListCalling());

class Home extends StatelessWidget {
  HomePageController get homePage => Get.isRegistered<HomePageController>()
      ? Get.find<HomePageController>()
      : Get.put(HomePageController());

  Home({super.key});

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    homePage;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    // Build sections lazily so off-screen widgets are not created up front.
    final List<Widget Function()> homeSections = [
      () => sarchfild(context),
      () => mainSlider(context),
      () => horizontalpadding(child: productList(context)),
      () => plan(context),
      () => Silder(context),
      () => instagramVideo(context),
      () => benner(context),
      () => gifts(context),
      () => jewelrySection2(context),
      () => jewelrySection1(context),
      () => horizontalpadding(child: storeSliderBanner(context)),
      () => offerBannerList(context),
      () => horizontalpadding(child: customerReviews(context)),
      () => lovedCollection(context),
      () => promise(context),
      () => storeLocationsSection(context),
      () => horizontalpadding(child: newsListSection(context)),
    ];

    return Scaffold(
      key: scaffoldKey,
      appBar: aapbar(scaffoldKey),
      drawer: Drawers(),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(color: AppColor.white_color),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 950 : double.infinity,
            ),
            child: ListView.builder(
              itemCount: homeSections.length,
              addAutomaticKeepAlives: false,
              addRepaintBoundaries: true,
              cacheExtent: 350,
              physics: const ClampingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              itemBuilder: (context, index) {
                return RepaintBoundary(child: homeSections[index]());
              },
            ),
          ),
        ),
      ),
    );
  }
}

//AppBar
PreferredSizeWidget aapbar(scaffoldKey) {
  return Appbar(
    prefixicon: AppIcon.menu,
    prefixonTap: () => scaffoldKey.currentState?.openDrawer(),
    logo: AppLogo.logo,
    suffixicon_1: AppIcon.like,
    suffixicon_2: AppIcon.shop,
  );
}

//Search
Widget sarchfild(BuildContext context) {
  final isTablet = MediaQuery.of(context).size.width >= 600;
  return Column(
    children: [
      SizedBox(height: isTablet ? 12 : 8),
      horizontalpadding(
        child: searchField(
          readOnly: true,
          onTap: () => Get.to(Search()),
        ),
      ),
    ],
  );
}

//MainSlider
Widget mainSlider(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final model = homedashbord.dashboardData.value;
    final mainSliders = model?.mainSliderDetail;
    final rawMainSliders =
        homedashbord.homeDashborData['mainSliderDetail'] as List<dynamic>?;

    List<dynamic> items = mainSliders ?? [];
    if (items.isEmpty) {
      items = rawMainSliders ?? [];
    }

    if (items.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(height: isTablet ? 16 : 10),
        CarouselSlider.builder(
          itemCount: items.length,
          itemBuilder: (BuildContext context, int index, int realIndex) {
            final sliderItem = items[index];
            final String mobileImg = sliderItem is MainSliderDetail
                ? (sliderItem.mobileImg ?? '')
                : (sliderItem['mobile_img'] ?? '').toString();
            final String mainImg = sliderItem is MainSliderDetail
                ? (sliderItem.image ?? '')
                : (sliderItem['image'] ?? '').toString();
            final String urlToUse = (isTablet && mainImg.isNotEmpty)
                ? mainImg
                : (mobileImg.isNotEmpty ? mobileImg : mainImg);
            final String imageType = sliderItem is MainSliderDetail
                ? (sliderItem.imageType ?? '').toLowerCase()
                : (sliderItem['image_type'] ?? '').toString().toLowerCase();

            final bool isVideo = imageType == 'video' ||
                urlToUse.toLowerCase().endsWith('.mp4') ||
                urlToUse.toLowerCase().contains('.mp4');

            return Stack(
              fit: StackFit.expand,
              children: [
                if (isVideo)
                  VideoPlayerMenu(videoUrl: urlToUse)
                else
                  Image.network(
                    urlToUse,
                    fit: BoxFit.cover,
                    cacheWidth: 1000,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Text(AppString.imageLoadFailed),
                      );
                    },
                  ),
              ],
            );
          },
          options: CarouselOptions(
            autoPlay: true,
            viewportFraction: 1,
            height: isTablet ? 380.0 : 250.0,
            pauseAutoPlayOnTouch: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 450),
            autoPlayCurve: Curves.easeOut,
          ),
        ),
      ],
    );
  });
}

//Slider
Widget Silder(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final model = homedashbord.dashboardData.value;
    final offerSliders = model?.mainOfferSliderDetail;
    final rawOfferSliders =
        homedashbord.homeDashborData['mainOfferSliderDetail'] as List<dynamic>?;

    List<dynamic> activeSliders = [];
    if (offerSliders != null && offerSliders.isNotEmpty) {
      activeSliders = offerSliders;
    } else if (rawOfferSliders != null && rawOfferSliders.isNotEmpty) {
      activeSliders = rawOfferSliders;
    }

    if (activeSliders.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(height: isTablet ? 16 : 10),
        CarouselSlider.builder(
          itemCount: activeSliders.length,
          itemBuilder: (BuildContext context, int index, int realIndex) {
            final sliderItem = activeSliders[index];
            final String mobileImg = sliderItem is MainOfferSliderDetail
                ? (sliderItem.mobileImg ?? '')
                : (sliderItem['mobile_img'] ?? '').toString();
            final String mainImg = sliderItem is MainOfferSliderDetail
                ? (sliderItem.image ?? '')
                : (sliderItem['image'] ?? '').toString();
            final String urlToUse = (isTablet && mainImg.isNotEmpty)
                ? mainImg
                : (mobileImg.isNotEmpty ? mobileImg : mainImg);
            final String imageType = sliderItem is MainOfferSliderDetail
                ? (sliderItem.imageType ?? '').toLowerCase()
                : (sliderItem['image_type'] ?? '').toString().toLowerCase();

            final bool isVideo = imageType == 'video' ||
                urlToUse.toLowerCase().endsWith('.mp4') ||
                urlToUse.toLowerCase().contains('.mp4');

            return Stack(
              fit: StackFit.expand,
              children: [
                if (isVideo)
                  VideoPlayerMenu(videoUrl: urlToUse)
                else
                  Image.network(
                    urlToUse,
                    fit: BoxFit.cover,
                    cacheWidth: 1000,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Text(AppString.imageLoadFailed),
                      );
                    },
                  ),
              ],
            );
          },
          options: CarouselOptions(
            autoPlay: true,
            viewportFraction: 1,
            height: isTablet ? 380.0 : 250.0,
            pauseAutoPlayOnTouch: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 450),
            autoPlayCurve: Curves.easeOut,
          ),
        ),
      ],
    );
  });
}

//Offer Banner List
Widget offerBannerList(BuildContext context) {
  final offerBannerCtrl = getOfferBannerCalling();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = offerBannerCtrl.isLoading.value;
    final banners = offerBannerCtrl.offerBanners;
    if (isLoading && banners.isEmpty) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: isTablet ? 260.0 : 170.0,
          width: double.infinity,
          margin: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColor.white_color,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
    if (banners.isEmpty) {
      return SizedBox.shrink();
    }
    return Column(
      children: [
        SizedBox(height: isTablet ? 16 : 10),
        CarouselSlider.builder(
          itemCount: banners.length,
          itemBuilder: (BuildContext context, int index, int realIndex) {
            final banner = banners[index];
            final imageUrl = (isTablet && banner.image != null && banner.image!.isNotEmpty)
                ? banner.image!
                : ((banner.mobileImg != null && banner.mobileImg!.isNotEmpty)
                    ? banner.mobileImg!
                    : (banner.image ?? ''));

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  cacheWidth: 1000,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text("Image load failed"),
                    );
                  },
                ),
              ],
            );
          },
          options: CarouselOptions(
            autoPlay: true,
            viewportFraction: 1,
            height: isTablet ? 260.0 : 170.0,
            pauseAutoPlayOnTouch: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 450),
            autoPlayCurve: Curves.easeOut,
          ),
        ),
      ],
    );
  });
}

// Jewelry Section 1
Widget jewelrySection1(BuildContext context) {
  final homejewelry = Get.isRegistered<Homejewelry>()
      ? Get.find<Homejewelry>()
      : Get.put(Homejewelry());
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = homejewelry.isLoading.value;
    final model = homejewelry.sectionsData.value;
    final section1 = model?.data?.section1;
    final cardWidth = isTablet ? 210.0 : 155.0;
    final sectionHeight = isTablet ? 270.0 : 210.0;

    if (isLoading && section1 == null) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: sectionHeight,
          margin: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            itemBuilder: (context, index) => Container(
              width: cardWidth,
              margin: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColor.white_color,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      );
    }

    final items = section1?.items ?? [];
    final String mobileImg = (section1?.mobileImg ?? '').trim();
    final String mainImg = (section1?.image ?? '').trim();
    final String bannerUrl = (isTablet && mainImg.isNotEmpty)
        ? mainImg
        : (mobileImg.isNotEmpty ? mobileImg : mainImg);

    if (items.isEmpty && bannerUrl.isEmpty) return SizedBox.shrink();

    final title =
        section1?.title ?? section1?.titleEn ?? AppString.mostThoughtfulGifts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bannerUrl.isNotEmpty) ...[
          SizedBox(height: 12),
          Image.network(
            bannerUrl,
            width: double.infinity,
            fit: BoxFit.cover,
            cacheWidth: 1000,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        ],
        SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 22.0 : 18.0,
              fontWeight: FontWeight.w600,
              fontFamily: 'Zapf',
              color: AppColor.brown_color,
            ),
          ),
        ),
        SizedBox(height: 8),
        if (items.isNotEmpty)
          SizedBox(
            height: sectionHeight,
            child: ListView.builder(
              itemCount: items.length,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              physics: const ClampingScrollPhysics(),
              addAutomaticKeepAlives: false,
              cacheExtent: 200,
              itemBuilder: (context, index) {
                final item = items[index];
                final imgUrl =
                    (item.allImages != null && item.allImages!.isNotEmpty)
                        ? (item.allImages![0].thumb ?? '')
                        : '';
                return GestureDetector(
                  onTap: () {
                    if (item.slug != null) {
                      Get.to(
                        () => Showproduct(
                          slug: item.slug!,
                          categoryslug: item.title ?? '',
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: cardWidth,
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColor.white_color,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColor.pink_color.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Center(
                            child: Image.network(
                              imgUrl,
                              fit: BoxFit.contain,
                              cacheWidth: 320,
                              filterQuality: FilterQuality.low,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(AppIcon.imageNotSupported),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.title ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isTablet ? 14.0 : 12.0,
                            fontWeight: FontWeight.w500,
                            color: AppColor.black_color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹ ${item.settingPrice ?? 0}",
                          style: TextStyle(
                            fontSize: isTablet ? 15.0 : 13.0,
                            fontWeight: FontWeight.bold,
                            color: AppColor.pink_color,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        SizedBox(height: 16),
      ],
    );
  });
}

// Jewelry Section 2
Widget jewelrySection2(BuildContext context) {
  final homejewelry = Get.isRegistered<Homejewelry>()
      ? Get.find<Homejewelry>()
      : Get.put(Homejewelry());
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = homejewelry.isLoading.value;
    final model = homejewelry.sectionsData.value;
    final section2 = model?.data?.section2;
    final cardWidth = isTablet ? 210.0 : 155.0;
    final sectionHeight = isTablet ? 270.0 : 210.0;

    if (isLoading && section2 == null) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: sectionHeight,
          margin: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            itemBuilder: (context, index) => Container(
              width: cardWidth,
              margin: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColor.white_color,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      );
    }

    final items = section2?.items ?? [];
    final String mobileImg = (section2?.mobileImg ?? '').trim();
    final String mainImg = (section2?.image ?? '').trim();
    final String bannerUrl = (isTablet && mainImg.isNotEmpty)
        ? mainImg
        : (mobileImg.isNotEmpty ? mobileImg : mainImg);

    if (items.isEmpty && bannerUrl.isEmpty) return SizedBox.shrink();

    final title =
        section2?.title ?? section2?.titleEn ?? AppString.newTimelessEditorial;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bannerUrl.isNotEmpty) ...[
          SizedBox(height: 12),
          Image.network(
            bannerUrl,
            width: double.infinity,
            fit: BoxFit.cover,
            cacheWidth: 1000,
            errorBuilder: (context, error, stackTrace) {
              return const SizedBox.shrink();
            },
          ),
        ],
        SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 22.0 : 18.0,
              fontWeight: FontWeight.w600,
              fontFamily: 'Zapf',
              color: AppColor.brown_color,
            ),
          ),
        ),
        if (section2?.descriptionEn != null &&
            section2!.descriptionEn!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              section2.descriptionEn!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTablet ? 14.0 : 12.0,
                color: AppColor.textgray,
              ),
            ),
          ),
        ],
        SizedBox(height: 8),
        if (items.isNotEmpty)
          SizedBox(
            height: sectionHeight,
            child: ListView.builder(
              itemCount: items.length,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              physics: const ClampingScrollPhysics(),
              addAutomaticKeepAlives: false,
              cacheExtent: 200,
              itemBuilder: (context, index) {
                final item = items[index];
                final imgUrl =
                    (item.allImages != null && item.allImages!.isNotEmpty)
                        ? (item.allImages![0].thumb ?? '')
                        : '';
                return GestureDetector(
                  onTap: () {
                    if (item.slug != null) {
                      Get.to(
                        () => Showproduct(
                          slug: item.slug!,
                          categoryslug: item.title ?? '',
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: cardWidth,
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColor.white_color,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColor.pink_color.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Center(
                            child: Image.network(
                              imgUrl,
                              fit: BoxFit.contain,
                              cacheWidth: 320,
                              filterQuality: FilterQuality.low,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(AppIcon.imageNotSupported),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.title ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isTablet ? 14.0 : 12.0,
                            fontWeight: FontWeight.w500,
                            color: AppColor.black_color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹ ${item.settingPrice ?? 0}",
                          style: TextStyle(
                            fontSize: isTablet ? 15.0 : 13.0,
                            fontWeight: FontWeight.bold,
                            color: AppColor.pink_color,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        SizedBox(height: 16),
      ],
    );
  });
}

Widget productList(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final model = homedashbord.dashboardData.value;
    final listFromModel = model?.maindesignledjewelleryDetail;
    final customBanners = model?.customOrderBanner;

    List<dynamic> items = listFromModel ?? [];
    if (items.isEmpty) {
      items = homedashbord.homeDashborData['maindesignledjewelleryDetail']
              as List<dynamic>? ??
          [];
    }

    if (items.isEmpty) {
      return SizedBox.shrink();
    }

    String bannerImg = '';
    if (customBanners != null && customBanners.isNotEmpty) {
      bannerImg = (isTablet && customBanners[0].image != null && customBanners[0].image!.isNotEmpty)
          ? customBanners[0].image!
          : (customBanners[0].mobileImg ?? '');
      if (bannerImg.isEmpty || bannerImg.endsWith('.mp4')) {
        bannerImg = customBanners[0].image ?? '';
      }
    }
    if (bannerImg.isEmpty || bannerImg.endsWith('.mp4')) {
      final rawBanners =
          homedashbord.homeDashborData['customOrderBanner'] as List<dynamic>?;
      if (rawBanners != null && rawBanners.isNotEmpty) {
        bannerImg = rawBanners[0]['mobile_img'] ?? rawBanners[0]['image'] ?? '';
      }
    }
    if (bannerImg.isEmpty || bannerImg.endsWith('.mp4')) {
      bannerImg =
          "https://d2spbytg38ui5z.cloudfront.net/web-banners/mainHomePage/OdrMaVSOxYlj4K4K2eoL7ffWQaj4KV8wCHVVweDO.png";
    }

    return Column(
      children: [
        SizedBox(height: 16),
        Text(
          AppString.designLedJewellery,
          style: TextStyle(
            fontFamily: 'Zapf',
            fontSize: isTablet ? 24.0 : 18.0,
            fontWeight: FontWeight.bold,
            color: AppColor.brown_color,
          ),
        ),
        SizedBox(height: 12),
        SizedBox(
          height: isTablet ? 320.0 : 250.0,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                top: 0,
                left: 12,
                right: 12,
                bottom: isTablet ? 60 : 40,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    bannerImg,
                    fit: BoxFit.cover,
                    cacheWidth: 800,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColor.pink_color.withOpacity(0.2),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: isTablet ? 160.0 : 120.0,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  itemCount: items.length,
                  physics: const ClampingScrollPhysics(),
                  addAutomaticKeepAlives: false,
                  cacheExtent: 200,
                  itemBuilder: (context, index) {
                    final product = items[index];
                    final String imgUrl =
                        product is MaindesignledjewelleryDetail
                            ? (product.mobileImg?.isNotEmpty == true
                                ? product.mobileImg!
                                : (product.image ?? ''))
                            : (product['mobile_img']?.isNotEmpty == true
                                ? product['mobile_img']
                                : (product['image'] ?? ''));
                    final String title = product is MaindesignledjewelleryDetail
                        ? (product.titleEn ?? '')
                        : (product['title_en'] ?? '');

                    return Container(
                      width: isTablet ? 160.0 : 120.0,
                      margin: EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: isTablet ? 110.0 : 80.0,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColor.white_color,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColor.pink_color,
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10.5),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Image.network(
                                  imgUrl,
                                  fit: BoxFit.contain,
                                  cacheWidth: 280,
                                  filterQuality: FilterQuality.low,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(AppIcon.imageNotSupported,
                                          color: AppColor.grey_color),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isTablet ? 14.0 : 12.0,
                              fontWeight: FontWeight.w600,
                              color: AppColor.brown_color,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  });
}

Widget plan(BuildContext context) {
  final isTablet = MediaQuery.of(context).size.width >= 600;
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(isTablet ? 24 : 16),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          AppColor.pink_color.withOpacity(1.0),
          AppColor.pink_color.withOpacity(0.2),
        ],
      ),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppString.gold_Mine,
              style: TextStyle(
                color: AppColor.brown_color,
                fontWeight: FontWeight.w500,
                fontSize: isTablet ? 18 : 14,
              ),
            ),
            SizedBox(width: 8),
            Text(
              AppString.num,
              style: TextStyle(
                color: AppColor.brown_color,
                fontWeight: FontWeight.w600,
                fontSize: isTablet ? 22 : 18,
              ),
            ),
            SizedBox(width: 8),
            Text(
              AppString.monthlyPlan,
              style: TextStyle(
                color: AppColor.brown_color,
                fontWeight: FontWeight.w500,
                fontSize: isTablet ? 18 : 14,
              ),
            )
          ],
        ),
        SizedBox(height: 4),
        Text(
          AppString.installments,
          style: TextStyle(
            color: AppColor.brown_color,
            fontWeight: FontWeight.w500,
            fontSize: isTablet ? 14 : 11,
          ),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 32 : 24,
            vertical: isTablet ? 12 : 8,
          ),
          decoration: BoxDecoration(
            color: AppColor.white_color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColor.brown_color,
            ),
          ),
          child: Text(
            AppString.enrollNow,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: isTablet ? 15 : 13,
            ),
          ),
        )
      ],
    ),
  );
}

Widget benner(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = homedashbord.isLoading.value;
    final model = homedashbord.dashboardData.value;
    final goldMineBanners = model?.goldMineBanner;

    if (isLoading && (goldMineBanners == null || goldMineBanners.isEmpty)) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: isTablet ? 240.0 : 160.0,
          width: double.infinity,
          margin: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColor.white_color,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }

    String imgUrl = '';
    if (goldMineBanners != null && goldMineBanners.isNotEmpty) {
      imgUrl = (isTablet && goldMineBanners[0].image != null && goldMineBanners[0].image!.isNotEmpty)
          ? goldMineBanners[0].image!
          : ((goldMineBanners[0].mobileImg != null && goldMineBanners[0].mobileImg!.isNotEmpty)
              ? goldMineBanners[0].mobileImg!
              : (goldMineBanners[0].image ?? ''));
    } else {
      final rawLists =
          homedashbord.homeDashborData['goldMineBanner'] as List<dynamic>?;
      if (rawLists != null && rawLists.isNotEmpty) {
        imgUrl = rawLists[0]['image'] ?? rawLists[0]['mobile_img'] ?? '';
      }
    }

    if (imgUrl.isEmpty) {
      return SizedBox.shrink();
    }

    return Container(
      height: isTablet ? 240.0 : 160.0,
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imgUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => SizedBox.shrink(),
        ),
      ),
    );
  });
}

Widget instagramVideo(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = homedashbord.isLoading.value;
    final model = homedashbord.dashboardData.value;
    final reels = model?.mainhomepagesinstareelDetail;
    final reelList = reels ?? [];

    List<dynamic> activeReels = reelList.isNotEmpty
        ? reelList
        : (homedashbord.homeDashborData['mainhomepagesinstareelDetail']
                as List<dynamic>? ??
            []);

    if (isLoading && activeReels.isEmpty) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: isTablet ? 380.0 : 280.0,
          margin: EdgeInsets.symmetric(vertical: 12),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, index) => Container(
              width: isTablet ? 200.0 : 150.0,
              margin: EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColor.white_color,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      );
    }

    if (activeReels.isEmpty) return SizedBox.shrink();

    return Column(
      children: [
        SizedBox(height: 12),
        Text(
          getHomepageTitleText('instagramtitle', AppString.withPride),
          style: TextStyle(
            fontFamily: 'Zapf',
            fontSize: isTablet ? 24.0 : 18.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        buildHtmlOrText(
          getHomepageDescText('instagramtitle', AppString.customersWear),
          context,
        ),
        SizedBox(height: 12),
        CarouselSlider.builder(
          itemCount: activeReels.length,
          itemBuilder: (BuildContext context, int index, int realIndex) {
            final product = activeReels[index];
            final String imageUrl = product is MainhomepagesinstareelDetail
                ? (product.image ?? '')
                : (product['image'] ?? '');
            final String imageType = product is MainhomepagesinstareelDetail
                ? (product.imageType ?? '').toLowerCase()
                : (product['image_type'] ?? '').toString().toLowerCase();
            final String link = product is MainhomepagesinstareelDetail
                ? (product.buttonlink ?? '')
                : (product['buttonlink'] ?? '');

            final bool isVideo = imageType == 'video' ||
                imageUrl.toLowerCase().endsWith('.mp4') ||
                imageUrl.toLowerCase().contains('.mp4');

            return GestureDetector(
              onTap: () async {
                if (link.isNotEmpty) {
                  final uri = Uri.parse(link);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                }
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: isVideo
                      ? VideoPlayerMenu(videoUrl: imageUrl)
                      : Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          cacheWidth: 400,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.image_not_supported),
                        ),
                ),
              ),
            );
          },
          options: CarouselOptions(
            height: isTablet ? 380.0 : 280.0,
            autoPlay: true,
            viewportFraction: isTablet ? 0.28 : 0.45,
            enableInfiniteScroll: true,
            pauseAutoPlayOnTouch: true,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 450),
            autoPlayCurve: Curves.easeOut,
            enlargeCenterPage: false,
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  });
}

Widget storeSliderBanner(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = homedashbord.isLoading.value;
    final model = homedashbord.dashboardData.value;
    final editorialList = model?.editorialbannerDetail;

    if (isLoading && (editorialList == null || editorialList.isEmpty)) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: isTablet ? 320.0 : 220.0,
          margin: EdgeInsets.symmetric(vertical: 12),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, index) => Container(
              width: isTablet ? 220.0 : 160.0,
              margin: EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColor.white_color,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      );
    }

    final productList = editorialList ?? [];
    if (productList.isEmpty) {
      final rawEditorial = homedashbord
          .homeDashborData['editorialbannerDetail'] as List<dynamic>?;
      if (rawEditorial == null || rawEditorial.isEmpty) {
        return SizedBox.shrink();
      }
      return Column(
        children: [
          Text(
            getHomepageTitleText('editorialbannertitle', AppString.celebrate),
            style: TextStyle(
              fontFamily: 'Zapf',
              fontSize: isTablet ? 24.0 : 18.0,
            ),
          ),
          buildHtmlOrText(
            getHomepageDescText('editorialbannertitle', AppString.elegance),
            context,
          ),
          SizedBox(height: 12),
          SizedBox(
            height: isTablet ? 320.0 : 220.0,
            child: ListView.builder(
              itemCount: rawEditorial.length,
              padding: EdgeInsets.zero,
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              addAutomaticKeepAlives: false,
              cacheExtent: 200,
              itemBuilder: (BuildContext context, int index) {
                final product = rawEditorial[index];
                return Container(
                  width: isTablet ? 220.0 : 160.0,
                  margin: EdgeInsets.only(right: 5, left: 7),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: ResizeImage(NetworkImage(product['image']),
                          width: 500),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 16),
        ],
      );
    }

    return Column(
      children: [
        Text(
          getHomepageTitleText('editorialbannertitle', AppString.celebrate),
          style: TextStyle(
            fontFamily: 'Zapf',
            fontSize: isTablet ? 24.0 : 18.0,
          ),
        ),
        buildHtmlOrText(
          getHomepageDescText('editorialbannertitle', AppString.elegance),
          context,
        ),
        SizedBox(height: 12),
        SizedBox(
          height: isTablet ? 320.0 : 220.0,
          child: ListView.builder(
            itemCount: productList.length,
            padding: EdgeInsets.zero,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            addAutomaticKeepAlives: false,
            cacheExtent: 200,
            itemBuilder: (BuildContext context, int index) {
              final product = productList[index];
              return Container(
                width: isTablet ? 220.0 : 160.0,
                margin: EdgeInsets.only(right: 5, left: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: ResizeImage(NetworkImage(product.image ?? ''),
                        width: 500),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  });
}

Widget lovedCollection(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = homedashbord.isLoading.value;
    final model = homedashbord.dashboardData.value;
    final categoryList = model?.categories;

    if (isLoading && (categoryList == null || categoryList.isEmpty)) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: isTablet ? 300.0 : 220.0,
          margin: EdgeInsets.symmetric(vertical: 12),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, index) => Container(
              width: isTablet ? 300.0 : 200.0,
              margin: EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: AppColor.white_color,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      );
    }

    final productList = categoryList ?? [];
    List<dynamic> items = productList.isNotEmpty
        ? productList
        : (homedashbord.homeDashborData['categories'] as List<dynamic>? ?? []);

    if (items.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        Text(
          AppString.kohiraMasterpieces,
          style: TextStyle(
            fontFamily: 'Zapf',
            fontSize: isTablet ? 24.0 : 18.0,
            fontWeight: FontWeight.bold,
            color: AppColor.brown_color,
          ),
        ),
        SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            textAlign: TextAlign.center,
            AppString.boldEngagement,
            style: TextStyle(
              fontSize: isTablet ? 14.0 : 11.0,
              color: AppColor.textgray,
            ),
          ),
        ),
        SizedBox(height: 12),
        SizedBox(
          height: isTablet ? 320.0 : 230.0,
          child: ListView.builder(
            itemCount: items.length,
            padding: EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            addAutomaticKeepAlives: false,
            cacheExtent: 200,
            itemBuilder: (BuildContext context, int index) {
              final product = items[index];
              final String imageUrl = product is HomeCategoryItem
                  ? (product.image ?? '')
                  : (product['image'] ?? '');
              final String name = product is HomeCategoryItem
                  ? (product.name ?? '')
                  : (product['name'] ?? '');

              return Container(
                width: isTablet ? 320.0 : 220.0,
                margin: EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: ResizeImage(
                              NetworkImage(imageUrl),
                              width: 600,
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: isTablet ? 15.0 : 12.0,
                        color: AppColor.black_color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  });
}

Widget customerReviews(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = homedashbord.isLoading.value;
    final model = homedashbord.dashboardData.value;
    final reviewListModel = model?.homeCustomerReviewDetail;

    if (isLoading && (reviewListModel == null || reviewListModel.isEmpty)) {
      return SizedBox.shrink();
    }

    List<dynamic> items = [];
    if (reviewListModel != null && reviewListModel.isNotEmpty) {
      items = reviewListModel;
    } else {
      final rawReviews = homedashbord
          .homeDashborData['homeCustomerReviewDetail'] as List<dynamic>?;
      if (rawReviews != null && rawReviews.isNotEmpty) {
        items = rawReviews;
      }
    }

    if (items.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        Text(
          AppString.customerReviewsTitle,
          style: TextStyle(
            fontFamily: 'Zapf',
            fontSize: isTablet ? 24.0 : 18.0,
            fontWeight: FontWeight.bold,
            color: AppColor.brown_color,
          ),
        ),
        SizedBox(height: 4),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            textAlign: TextAlign.center,
            AppString.customerReviewsSubtitle,
            style: TextStyle(
              fontSize: isTablet ? 14.0 : 11.0,
              color: AppColor.textgray,
            ),
          ),
        ),
        SizedBox(height: 12),
        CarouselSlider.builder(
          itemCount: items.length,
          itemBuilder: (BuildContext context, int index, int realIndex) {
            final item = items[index];
            final String name = item is HomeCustomerReviewDetail
                ? (item.userName ?? '')
                : (item['user_name'] ?? '');
            final String body = item is HomeCustomerReviewDetail
                ? (item.body ?? '')
                : (item['body'] ?? '');
            final String rateStr = item is HomeCustomerReviewDetail
                ? (item.rateUs ?? '5')
                : (item['rate_us'] ?? '5');
            final String imageUrl = item is HomeCustomerReviewDetail
                ? (item.image ?? '')
                : (item['image'] ?? '');
            final int rating = int.tryParse(rateStr) ?? 5;

            return Container(
              margin: EdgeInsets.symmetric(vertical: 12),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 30),
                    padding: EdgeInsets.fromLTRB(16, 40, 16, 16),
                    decoration: BoxDecoration(
                      color: AppColor.reviewContainerColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: isTablet ? 70 : 50),
                        Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isTablet ? 16.0 : 13.0,
                            color: AppColor.black_color,
                          ),
                        ),
                        SizedBox(height: 6),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Text(
                              body,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: isTablet ? 13.0 : 11.0,
                                color: AppColor.textgray,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            5,
                            (starIndex) => Icon(
                              starIndex < rating
                                  ? AppIcon.starIcon
                                  : AppIcon.starBorderIcon,
                              color: AppColor.glodcolor,
                              size: isTablet ? 20 : 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    child: Container(
                      width: isTablet ? 110.0 : 90.0,
                      height: isTablet ? 110.0 : 90.0,
                      decoration: BoxDecoration(
                        color: AppColor.white_color,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColor.brown_color, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: imageUrl.isNotEmpty
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Center(
                                  child: Icon(Icons.image_not_supported,
                                      color: AppColor.grey_color),
                                ),
                              )
                            : Center(
                                child: Icon(Icons.image_not_supported,
                                    color: AppColor.grey_color),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          options: CarouselOptions(
            height: isTablet ? 340.0 : 280.0,
            autoPlay: true,
            viewportFraction: isTablet ? 0.55 : 0.82,
            enableInfiniteScroll: true,
            pauseAutoPlayOnTouch: true,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 450),
            autoPlayCurve: Curves.easeOut,
            enlargeCenterPage: true,
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  });
}

Widget promise(BuildContext context) {
  final isTablet = MediaQuery.of(context).size.width >= 600;
  return horizontalpadding(
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 16.0 : 8.0),
      child: Image.asset(AppImage.promise),
    ),
  );
}

Widget storeLocationsSection(BuildContext context) {
  final storeController = getStoreLocationsController();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final isLoading = storeController.isLoading.value;
    final states = storeController.storeLocations;

    if (isLoading && states.isEmpty) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: isTablet ? 200.0 : 160.0,
          margin: EdgeInsets.symmetric(vertical: 12),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, index) => Container(
              width: isTablet ? 360.0 : 260.0,
              margin: EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColor.white_color,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      );
    }

    if (states.isEmpty) {
      return SizedBox.shrink();
    }

    List<Map<String, dynamic>> allStores = [];
    for (var state in states) {
      if (state.cities != null) {
        for (var city in state.cities!) {
          if (city.stores != null) {
            for (var store in city.stores!) {
              allStores.add({
                'state': state.stateName ?? '',
                'city': city.cityName ?? '',
                'store': store,
              });
            }
          }
        }
      }
    }

    if (allStores.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        Text(
          AppString.ourStores,
          style: TextStyle(
            fontFamily: 'Zapf',
            fontSize: isTablet ? 24.0 : 18.0,
            fontWeight: FontWeight.bold,
            color: AppColor.brown_color,
          ),
        ),
        SizedBox(height: 4),
        Text(
          textAlign: TextAlign.center,
          AppString.experienceKohira,
          style: TextStyle(
            fontSize: isTablet ? 14.0 : 11.0,
            color: AppColor.textgray,
          ),
        ),
        SizedBox(height: 16),
        SizedBox(
          height: isTablet ? 200.0 : 160.0,
          child: ListView.builder(
            itemCount: allStores.length,
            padding: EdgeInsets.symmetric(horizontal: 8),
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            addAutomaticKeepAlives: false,
            cacheExtent: 200,
            itemBuilder: (BuildContext context, int index) {
              final item = allStores[index];
              final store = item['store'] as StoreItem;
              final String stateName = item['state'];
              final String cityName = item['city'];

              return Container(
                width: isTablet ? 360.0 : 260.0,
                margin: EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: AppColor.white_color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColor.brown_color.withOpacity(0.15),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColor.white_color,
                          Color(0xFFFBF9F7),
                        ],
                      ),
                    ),
                    padding: EdgeInsets.all(isTablet ? 16 : 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColor.brown_color.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                AppIcon.storefrontRoundedIcon,
                                color: AppColor.brown_color,
                                size: isTablet ? 22 : 18,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    store.name ?? '',
                                    style: TextStyle(
                                      fontSize: isTablet ? 15.0 : 13.0,
                                      fontWeight: FontWeight.bold,
                                      color: AppColor.brown_color,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    "$cityName, $stateName",
                                    style: TextStyle(
                                      fontSize: isTablet ? 12.0 : 10.0,
                                      color: AppColor.textgray,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Divider(
                            color: AppColor.dividercolor.withOpacity(0.5),
                            height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(AppIcon.locationPinIcon,
                                    color: AppColor.pink_color,
                                    size: isTablet ? 18 : 14),
                                SizedBox(width: 4),
                                Text(
                                  store.pincode != null
                                      ? "Pincode: ${store.pincode}"
                                      : "Store Location",
                                  style: TextStyle(
                                    fontSize: isTablet ? 12.0 : 10.0,
                                    color: AppColor.grey_color,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColor.pink_color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "View Store",
                                style: TextStyle(
                                  fontSize: isTablet ? 12.0 : 10.0,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.pink_color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  });
}

String getHomepageTitleText(String key, String fallback) {
  try {
    final homedashbord = getHomedashbord();
    final model = homedashbord.dashboardData.value;
    final hp = model?.homepageTitle;
    TitleDetailItem? item;
    if (hp != null) {
      if (key == 'instagramtitle') {
        item = hp.instagramtitle;
      } else if (key == 'ledjewelrttitle') {
        item = hp.ledjewelrttitle;
      } else if (key == 'homenewstitle') {
        item = hp.homenewstitle;
      } else if (key == 'homeeeducationtitle') {
        item = hp.homeeeducationtitle;
      } else if (key == 'editorialbannertitle') {
        item = hp.editorialbannertitle;
      }
    }
    if (item?.titleEn != null && item!.titleEn!.isNotEmpty) {
      return item.titleEn!;
    }
    final rawHp = homedashbord.homeDashborData['homepage_title'];
    if (rawHp is Map && rawHp[key] is Map) {
      final t = rawHp[key]['title_en'];
      if (t != null && t.toString().isNotEmpty) {
        return t.toString();
      }
    }
  } catch (_) {}
  return fallback;
}

String getHomepageDescText(String key, String fallback) {
  try {
    final homedashbord = getHomedashbord();
    final model = homedashbord.dashboardData.value;
    final hp = model?.homepageTitle;
    TitleDetailItem? item;
    if (hp != null) {
      if (key == 'instagramtitle') {
        item = hp.instagramtitle;
      } else if (key == 'ledjewelrttitle') {
        item = hp.ledjewelrttitle;
      } else if (key == 'homenewstitle') {
        item = hp.homenewstitle;
      } else if (key == 'homeeeducationtitle') {
        item = hp.homeeeducationtitle;
      } else if (key == 'editorialbannertitle') {
        item = hp.editorialbannertitle;
      }
    }
    if (item?.descriptionEn != null && item!.descriptionEn!.isNotEmpty) {
      return item.descriptionEn!;
    }
    final rawHp = homedashbord.homeDashborData['homepage_title'];
    if (rawHp is Map && rawHp[key] is Map) {
      final d = rawHp[key]['description_en'];
      if (d != null && d.toString().isNotEmpty) {
        return d.toString();
      }
    }
  } catch (_) {}
  return fallback;
}

Widget buildHtmlOrText(String content, BuildContext context) {
  final isTablet = MediaQuery.of(context).size.width >= 600;
  final fontSize = isTablet ? 14.0 : 11.0;

  if (content.contains('<') && content.contains('>')) {
    return Html(
      data: content,
      style: {
        "div": Style(
          textAlign: TextAlign.center,
          color: AppColor.textgray,
          fontSize: FontSize(fontSize),
          margin: Margins.zero,
        ),
        "span": Style(
          color: AppColor.textgray,
          fontSize: FontSize(fontSize),
        ),
        "font": Style(
          color: AppColor.textgray,
        ),
      },
    );
  } else {
    return Text(
      content,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: fontSize,
        color: AppColor.textgray,
      ),
    );
  }
}

Widget newsStorySection(BuildContext context) {
  final isTablet = MediaQuery.of(context).size.width >= 600;
  final title = getHomepageTitleText('homenewstitle', '');
  final desc = getHomepageDescText('homenewstitle', '');

  if (title.isEmpty && desc.isEmpty) {
    return SizedBox.shrink();
  }

  return Column(
    children: [
      SizedBox(height: 16),
      Text(
        title,
        style: TextStyle(
          fontFamily: 'Zapf',
          fontSize: isTablet ? 24.0 : 18.0,
        ),
      ),
      SizedBox(height: 4),
      if (desc.isNotEmpty)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: buildHtmlOrText(desc, context),
        ),
      SizedBox(height: 16),
    ],
  );
}

Widget educationSection(BuildContext context) {
  final homedashbord = getHomedashbord();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    final model = homedashbord.dashboardData.value;
    final educationList = model?.mainhomeeducationlistDetail ??
        homedashbord.homeDashborData['mainhomeeducationlistDetail']
            as List<dynamic>?;

    final title = getHomepageTitleText('homeeeducationtitle', '');
    final desc = getHomepageDescText('homeeeducationtitle', '');

    if ((educationList == null || educationList.isEmpty) &&
        title.isEmpty &&
        desc.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        if (title.isNotEmpty) ...[
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Zapf',
              fontSize: isTablet ? 24.0 : 18.0,
            ),
          ),
          SizedBox(height: 4),
        ],
        if (desc.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: buildHtmlOrText(desc, context),
          ),
        SizedBox(height: 16),
        if (educationList != null && educationList.isNotEmpty)
          SizedBox(
            height: isTablet ? 180.0 : 120.0,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: educationList.length,
              itemBuilder: (context, index) {
                final item = educationList[index];
                final imageUrl = item is Map ? item['image'] ?? '' : '';
                if (imageUrl.isEmpty) return SizedBox.shrink();
                return Container(
                  width: isTablet ? 220.0 : 140.0,
                  margin: EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ),
        SizedBox(height: 16),
      ],
    );
  });
}

Widget gifts(BuildContext context) {
  final isTablet = MediaQuery.of(context).size.width >= 600;
  return Container(
    height: isTablet ? 240.0 : 160.0,
    width: double.infinity,
    margin: EdgeInsets.symmetric(vertical: 8),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        AppImage.gift,
        fit: BoxFit.cover,
      ),
    ),
  );
}

Widget newsListSection(BuildContext context) {
  final newsController = getNewsListCalling();
  final isTablet = MediaQuery.of(context).size.width >= 600;

  return Obx(() {
    if (newsController.isLoading.value && newsController.newsItems.isEmpty) {
      return Shimmer.fromColors(
        baseColor: AppColor.lodingcolor,
        highlightColor: AppColor.highlightColor,
        child: Container(
          height: isTablet ? 340.0 : 260.0,
          margin: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColor.white_color,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
    }

    final items = newsController.newsItems;
    if (items.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(height: 16),
        Text(
          AppString.newsTitle,
          style: TextStyle(
            fontFamily: 'Zapf',
            fontSize: isTablet ? 24.0 : 18.0,
            fontWeight: FontWeight.bold,
            color: AppColor.brown_color,
          ),
        ),
        SizedBox(height: 16),
        CarouselSlider.builder(
          itemCount: items.length,
          itemBuilder: (context, index, realIndex) {
            final item = items[index];
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              padding: EdgeInsets.all(isTablet ? 24 : 16),
              decoration: BoxDecoration(
                color: AppColor.white_color,
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppColor.dividercolor.withOpacity(0.6)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (item.imageLogo != null && item.imageLogo!.isNotEmpty)
                    Image.network(
                      item.imageLogo!,
                      height: isTablet ? 60 : 45,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(AppIcon.imageNotSupported),
                    )
                  else
                    SizedBox.shrink(),
                  SizedBox(height: 8),
                  Text(
                    item.descriptionEn ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isTablet ? 14.0 : 12.0,
                      color: AppColor.textgray,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  if (item.buttonlink != null && item.buttonlink!.isNotEmpty)
                    InkWell(
                      onTap: () async {
                        final url = Uri.parse(item.buttonlink!);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url,
                              mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 36 : 28, vertical: 10),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColor.black_color, width: 1.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          AppString.readMore,
                          style: TextStyle(
                            fontSize: isTablet ? 14.0 : 11.0,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: AppColor.black_color,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
          options: CarouselOptions(
            height: isTablet ? 340.0 : 280.0,
            autoPlay: true,
            autoPlayInterval: Duration(seconds: 4),
            viewportFraction: isTablet ? 0.60 : 0.85,
            enlargeCenterPage: true,
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  });
}
