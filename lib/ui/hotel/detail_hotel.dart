// import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
// import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
// import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
// import 'package:arabic_tour/bloc/language/language_bloc.dart';
// import 'package:arabic_tour/core/helper/format_currency.dart';
// import 'package:arabic_tour/core/helper/error_helper.dart';
// import 'package:arabic_tour/core/theme/colors.dart';
// import 'package:arabic_tour/core/widget/custom_button.dart';
// import 'package:arabic_tour/data/models/hotel_menu_item_models.dart';
// import 'package:arabic_tour/data/models/hotel_model.dart';
// import 'package:arabic_tour/l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:latlong2/latlong.dart';

// class HotelDetailScreen extends StatefulWidget {
//   final String hotelId;
//   final String? profileId;
//   final HotelModel? initialHotel;
//   final Widget Function({
//     required LatLng destination,
//     required String destinationTitle,
//     String? destinationSubtitle,
//   })? mapsBuilder;

//   const HotelDetailScreen({
//     super.key,
//     required this.hotelId,
//     this.profileId,
//     this.initialHotel,
//     this.mapsBuilder,
//   });

//   @override
//   State<HotelDetailScreen> createState() => _HotelDetailScreenState();
// }

// class _HotelDetailScreenState extends State<HotelDetailScreen> {
//   static const Color _bgColor = Color(0xFFF6F7F4);
//   static const Color _darkOliveHeader = Color(0xFF3E5243);
//   static const Color _primaryGreen = Color(0xFF1F3A2E);
//   static const Color _darkButton = Color(0xFF112119);
//   static const Color _softIconBg = Color(0xFFE7EFE9);
//   static const Color _textDark = Color(0xFF161B18);
//   static const Color _textMuted = Color(0xFF6B726E);

//   late final PageController _pageController;
//   int _currentPhotoIndex = 0;
//   bool _isAboutExpanded = false;

//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
//     context.read<HotelBloc>().add(
//           FetchHotelDetail(
//             widget.hotelId,
//             profileId: widget.profileId,
//           ),
//         );
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   void _openDirections(BuildContext context, HotelModel hotel, String lang) {
//     final hotelName = hotel.getName(lang);
//     final lat = hotel.address;
//     final lng = hotel.;

//     if (lat == null || lng == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Koordinat lokasi hotel belum tersedia untuk rute.'),
//         ),
//       );
//       return;
//     }

//     final destination = LatLng(lat, lng);
//     final subtitle = [
//       if (hotel.address != null && hotel.address!.trim().isNotEmpty)
//         hotel.address!.trim(),
//       hotel.city,
//     ].join(', ');

//     if (widget.mapsBuilder != null) {
//       Navigator.of(context).push(
//         MaterialPageRoute(
//           builder: (_) => widget.mapsBuilder!(
//             destination: destination,
//             destinationTitle: hotelName,
//             destinationSubtitle: subtitle,
//           ),
//         ),
//       );
//       return;
//     }

//     // Default navigasi ke route /maps dengan membawa argumen tujuan rute
//     Navigator.of(context).pushNamed(
//       '/maps',
//       arguments: {
//         'destination': destination,
//         'destinationLat': lat,
//         'destinationLng': lng,
//         'destinationTitle': hotelName,
//         'destinationSubtitle': subtitle,
//         'hotel': hotel,
//       },
//     );
//   }

//   void _shareHotel(BuildContext context, HotelModel hotel, String lang) {
//     final name = hotel.getName(lang);
//     final location = [hotel.city, hotel.country].where((e) => e.isNotEmpty).join(', ');
//     final shareText = location.isNotEmpty ? '$name - $location' : name;
//     Clipboard.setData(ClipboardData(text: shareText));
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Info "$name" disalin untuk dibagikan.')),
//     );
//   }

//   void _showAllMenuSheet(
//     BuildContext context,
//     HotelModel hotel,
//     List<HotelMenuItemModel> menuItems,
//     String lang,
//   ) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (sheetContext) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.65,
//           minChildSize: 0.4,
//           maxChildSize: 0.9,
//           builder: (_, scrollController) {
//             return Padding(
//               padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Center(
//                     child: Container(
//                       width: 40,
//                       height: 4,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFD6DDD8),
//                         borderRadius: BorderRadius.circular(999),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Text(
//                     'Restaurant menu · ${hotel.getName(lang)}',
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w800,
//                       color: _textDark,
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Expanded(
//                     child: menuItems.isEmpty
//                         ? const Center(
//                             child: Text(
//                               'Belum ada menu makanan hotel.',
//                               style: TextStyle(color: _textMuted),
//                             ),
//                           )
//                         : ListView.separated(
//                             controller: scrollController,
//                             itemCount: menuItems.length,
//                             separatorBuilder: (_, _) =>
//                                 const Divider(height: 16),
//                             itemBuilder: (_, index) {
//                               final item = menuItems[index];
//                               final desc = item.getDescription(lang);
//                               return Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: BorderRadius.circular(12),
//                                     child: SizedBox(
//                                       width: 64,
//                                       height: 64,
//                                       child: item.imageUrl != null &&
//                                               item.imageUrl!.trim().isNotEmpty
//                                           ? Image.network(
//                                               item.imageUrl!,
//                                               fit: BoxFit.cover,
//                                               errorBuilder: (_, _, _) =>
//                                                   const _PlaceholderMediaBox(),
//                                             )
//                                           : const _PlaceholderMediaBox(),
//                                     ),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           item.getName(lang),
//                                           style: const TextStyle(
//                                             fontSize: 15,
//                                             fontWeight: FontWeight.w700,
//                                             color: _textDark,
//                                           ),
//                                         ),
//                                         if (desc != null &&
//                                             desc.trim().isNotEmpty) ...[
//                                           const SizedBox(height: 3),
//                                           Text(
//                                             desc,
//                                             maxLines: 2,
//                                             overflow: TextOverflow.ellipsis,
//                                             style: const TextStyle(
//                                               fontSize: 12,
//                                               color: _textMuted,
//                                             ),
//                                           ),
//                                         ],
//                                         const SizedBox(height: 6),
//                                         Text(
//                                           CurrencyHelper.formatRupiah(
//                                             item.price,
//                                           ),
//                                           style: const TextStyle(
//                                             fontSize: 13,
//                                             fontWeight: FontWeight.w700,
//                                             color: _primaryGreen,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               );
//                             },
//                           ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalizations.of(context)!;
//     final lang =
//         context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();

//     return Scaffold(
//       backgroundColor: _bgColor,
//       body: BlocBuilder<HotelBloc, HotelState>(
//         builder: (context, state) {
//           if (state is HotelLoading && widget.initialHotel == null) {
//             return const Center(
//               child: CircularProgressIndicator(color: _primaryGreen),
//             );
//           }

//           if (state is HotelError && widget.initialHotel == null) {
//             return Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(24),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.error_outline,
//                       size: 44,
//                       color: AppColors.error,
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       AppErrorMessage.from(state.error, l10n),
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(color: _textDark),
//                     ),
//                     const SizedBox(height: 16),
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _primaryGreen,
//                         foregroundColor: Colors.white,
//                       ),
//                       onPressed: () {
//                         context.read<HotelBloc>().add(
//                               FetchHotelDetail(
//                                 widget.hotelId,
//                                 profileId: widget.profileId,
//                               ),
//                             );
//                       },
//                       child: const Text('Coba Lagi'),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }

//           final HotelModel? hotel = state is HotelDetailLoaded
//               ? state.hotel
//               : widget.initialHotel;

//           if (hotel == null) {
//             return const Center(
//               child: CircularProgressIndicator(color: _primaryGreen),
//             );
//           }

//           final List<HotelMenuItemModel> menuItems = state is HotelDetailLoaded
//               ? state.menuItems
//               : const [];

//           final images = hotel.imageUrls;
//           final totalPhotos = images.isNotEmpty ? images.length : 1;
//           final hotelName = hotel.getName(lang);
//           final categoryText = hotel.getCategory(lang);
//           final descriptionText = hotel.getDescription(lang);
//           final halalDesc = hotel.getHalalBreakfastDesc(lang) ??
//               (hotel.halalBreakfast
//                   ? 'Certified halal buffet available'
//                   : 'Halal breakfast info unavailable');
//           final familyDesc = hotel.getFamilyRoomDesc(lang) ??
//               (hotel.familyRoomAvailable
//                   ? 'Connecting rooms for families'
//                   : 'Family room info unavailable');
//           final prayerText =
//               hotel.prayerFacilities != null && hotel.prayerFacilities!.trim().isNotEmpty
//                   ? hotel.prayerFacilities!.trim()
//                   : 'Prayer room available';
//           final qiblaText = hotel.qiblaDirectionDeg != null
//               ? 'Qibla ${hotel.qiblaDirectionDeg!.round()}°'
//               : 'Qibla direction';
//           final addressText = [
//             if (hotel.address != null && hotel.address!.trim().isNotEmpty)
//               hotel.address!.trim(),
//             if (hotel.city.trim().isNotEmpty) hotel.city.trim(),
//             if (hotel.province != null && hotel.province!.trim().isNotEmpty)
//               hotel.province!.trim(),
//           ].join(', ');

//           return Column(
//             children: [
//               Expanded(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       SizedBox(
//                         height: 310,
//                         child: Stack(
//                           children: [
//                             PageView.builder(
//                               controller: _pageController,
//                               itemCount: totalPhotos,
//                               onPageChanged: (index) {
//                                 setState(() => _currentPhotoIndex = index);
//                               },
//                               itemBuilder: (_, index) {
//                                 if (images.isNotEmpty) {
//                                   return Image.network(
//                                     images[index],
//                                     width: double.infinity,
//                                     height: 310,
//                                     fit: BoxFit.cover,
//                                     errorBuilder: (_, _, _) =>
//                                         const _HeroFallbackBanner(),
//                                   );
//                                 }
//                                 return const _HeroFallbackBanner();
//                               },
//                             ),

//                             // Back, Share, Favorite buttons
//                             Positioned(
//                               top: MediaQuery.of(context).padding.top + 10,
//                               left: 16,
//                               right: 16,
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   _CircleOverlayButton(
//                                     icon: Icons.arrow_back,
//                                     onTap: () => Navigator.of(context).maybePop(),
//                                   ),
//                                   Row(
//                                     children: [
//                                       _CircleOverlayButton(
//                                         icon: Icons.share_outlined,
//                                         onTap: () =>_shareHotel(context, hotel, lang),
//                                       ),
//                                       const SizedBox(width: 10),
//                                       _CircleOverlayButton(
//                                         icon: hotel.isFavorite
//                                             ? Icons.favorite
//                                             : Icons.favorite_border,
//                                         iconColor: hotel.isFavorite
//                                             ? const Color(0xFFE03E3E)
//                                             : Colors.white,
//                                         onTap: () {
//                                           context.read<HotelBloc>().add(
//                                                 ToggleHotelFavorite(
//                                                   hotelId: hotel.id,
//                                                   currentlyFavorite:
//                                                       hotel.isFavorite,
//                                                   profileId: widget.profileId,
//                                                 ),
//                                               );
//                                         },
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),

//                             // Page Dots Indicator (Bottom Left)
//                             Positioned(
//                               left: 20,
//                               bottom: 26,
//                               child: Row(
//                                 children: List.generate(totalPhotos, (idx) {
//                                   final isActive = idx == _currentPhotoIndex;
//                                   return AnimatedContainer(
//                                     duration: const Duration(milliseconds: 200),
//                                     margin: const EdgeInsets.only(right: 6),
//                                     width: isActive ? 18 : 6,
//                                     height: 6,
//                                     decoration: BoxDecoration(
//                                       color: isActive
//                                           ? Colors.white
//                                           : Colors.white.withValues(alpha: 0.5),
//                                       borderRadius: BorderRadius.circular(999),
//                                     ),
//                                   );
//                                 }),
//                               ),
//                             ),

//                             // Photo Counter Badge (Bottom Right, e.g. 1/5)
//                             Positioned(
//                               right: 16,
//                               bottom: 24,
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 10,
//                                   vertical: 4,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: Colors.black.withValues(alpha: 0.45),
//                                   borderRadius: BorderRadius.circular(999),
//                                 ),
//                                 child: Text(
//                                   '${_currentPhotoIndex + 1}/$totalPhotos',
//                                   style: const TextStyle(
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.w700,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                       // --- ROUNDED CONTENT SHEET ---
//                       Transform.translate(
//                         offset: const Offset(0, -16),
//                         child: Container(
//                           width: double.infinity,
//                           decoration: const BoxDecoration(
//                             color: _bgColor,
//                             borderRadius: BorderRadius.vertical(
//                               top: Radius.circular(24),
//                             ),
//                           ),
//                           padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Hotel Title + Price Pill
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       hotelName,
//                                       style: const TextStyle(
//                                         fontSize: 24,
//                                         fontWeight: FontWeight.w800,
//                                         color: _textDark,
//                                         letterSpacing: -0.5,
//                                         height: 1.2,
//                                       ),
//                                     ),
//                                   ),
//                                   if (hotel.priceRange != null &&
//                                       hotel.priceRange!.trim().isNotEmpty) ...[
//                                     const SizedBox(width: 10),
//                                     Container(
//                                       padding: const EdgeInsets.symmetric(
//                                         horizontal: 12,
//                                         vertical: 6,
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color: _primaryGreen,
//                                         borderRadius: BorderRadius.circular(999),
//                                       ),
//                                       child: Text(
//                                         hotel.priceRange!.trim(),
//                                         style: const TextStyle(
//                                           fontSize: 12,
//                                           fontWeight: FontWeight.w700,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ],
//                               ),
//                               const SizedBox(height: 8),

//                               // City, Country + Rating + Category
//                               Wrap(
//                                 crossAxisAlignment: WrapCrossAlignment.center,
//                                 spacing: 6,
//                                 runSpacing: 4,
//                                 children: [
//                                   const Icon(
//                                     Icons.location_on_outlined,
//                                     size: 16,
//                                     color: _textMuted,
//                                   ),
//                                   Text(
//                                     '${hotel.city}, ${hotel.country}',
//                                     style: const TextStyle(
//                                       fontSize: 13,
//                                       color: _textMuted,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 4),
//                                   const Icon(
//                                     Icons.star_rounded,
//                                     size: 16,
//                                     color: Color(0xFFF2B01E),
//                                   ),
//                                   Text(
//                                     '${hotel.ratingAvg.toStringAsFixed(1)} (${hotel.reviewCount})',
//                                     style: const TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w700,
//                                       color: _textDark,
//                                     ),
//                                   ),
//                                   if (categoryText != null &&
//                                       categoryText.trim().isNotEmpty) ...[
//                                     const Text(
//                                       '·',
//                                       style: TextStyle(color: _textMuted),
//                                     ),
//                                     Text(
//                                       categoryText.trim(),
//                                       style: const TextStyle(
//                                         fontSize: 12,
//                                         color: _textMuted,
//                                       ),
//                                     ),
//                                   ],
//                                 ],
//                               ),
//                               const SizedBox(height: 22),

//                               // --- MUSLIM-FRIENDLY SECTION ---
//                               const Text(
//                                 'Muslim-friendly',
//                                 style: TextStyle(
//                                   fontSize: 17,
//                                   fontWeight: FontWeight.w800,
//                                   color: _textDark,
//                                   letterSpacing: -0.3,
//                                 ),
//                               ),
//                               const SizedBox(height: 12),

//                               Row(
//                                 children: [
//                                   Expanded(
//                                     child: _FacilityCard(
//                                       icon: Icons.coffee_outlined,
//                                       title: 'Halal breakfast',
//                                       subtitle: halalDesc,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Expanded(
//                                     child: _FacilityCard(
//                                       icon: Icons.family_restroom_outlined,
//                                       title: 'Family rooms',
//                                       subtitle: familyDesc,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 12),
//                               Row(
//                                 children: [
//                                   Expanded(
//                                     child: _FacilityCard(
//                                       icon: Icons.mosque_outlined,
//                                       title: 'Prayer facilities',
//                                       subtitle: prayerText,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Expanded(
//                                     child: _FacilityCard(
//                                       icon: Icons.explore_outlined,
//                                       title: qiblaText,
//                                       subtitle: 'Arrow in every room',
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 22),

//                               // --- ABOUT SECTION ---
//                               const Text(
//                                 'About',
//                                 style: TextStyle(
//                                   fontSize: 17,
//                                   fontWeight: FontWeight.w800,
//                                   color: _textDark,
//                                   letterSpacing: -0.3,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Text(
//                                 descriptionText != null && descriptionText.trim().isNotEmpty
//                                     ? descriptionText.trim()
//                                     : 'Muslim-friendly hotel with halal dining and comfortable family facilities.',
//                                 maxLines: _isAboutExpanded ? null : 3,
//                                 overflow: _isAboutExpanded
//                                     ? TextOverflow.visible
//                                     : TextOverflow.ellipsis,
//                                 style: const TextStyle(
//                                   fontSize: 14,
//                                   color: _textMuted,
//                                   height: 1.45,
//                                 ),
//                               ),
//                               if (descriptionText != null &&
//                                   descriptionText.trim().length > 110) ...[
//                                 const SizedBox(height: 4),
//                                 GestureDetector(
//                                   onTap: () {
//                                     setState(
//                                       () => _isAboutExpanded = !_isAboutExpanded,
//                                     );
//                                   },
//                                   child: Text(
//                                     _isAboutExpanded
//                                         ? 'Show less'
//                                         : 'Read more',
//                                     style: const TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w700,
//                                       color: _textDark,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                               const SizedBox(height: 22),

//                               // --- RESTAURANT MENU SECTION ---
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text(
//                                     'Restaurant menu',
//                                     style: TextStyle(
//                                       fontSize: 17,
//                                       fontWeight: FontWeight.w800,
//                                       color: _textDark,
//                                       letterSpacing: -0.3,
//                                     ),
//                                   ),
//                                   if (menuItems.isNotEmpty)
//                                     GestureDetector(
//                                       onTap: () => _showAllMenuSheet(context,hotel,menuItems,lang),
//                                       child: const Text(
//                                         'See all',
//                                         style: TextStyle(
//                                           fontSize: 13,
//                                           fontWeight: FontWeight.w600,
//                                           color: _textMuted,
//                                         ),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                               const SizedBox(height: 12),

//                               if (menuItems.isEmpty)
//                                 Container(
//                                   width: double.infinity,
//                                   padding: const EdgeInsets.all(16),
//                                   decoration: BoxDecoration(
//                                     color: Colors.white,
//                                     borderRadius: BorderRadius.circular(16),
//                                   ),
//                                   child: const Text(
//                                     'Belum ada menu makanan hotel tersedia.',
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       color: _textMuted,
//                                     ),
//                                   ),
//                                 )
//                               else
//                                 SizedBox(
//                                   height: 162,
//                                   child: ListView.separated(
//                                     scrollDirection: Axis.horizontal,
//                                     itemCount: menuItems.length,
//                                     separatorBuilder: (_, _) =>
//                                         const SizedBox(width: 12),
//                                     itemBuilder: (_, index) {
//                                       final item = menuItems[index];
//                                       return _MenuPreviewCard(
//                                         item: item,
//                                         lang: lang,
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               const SizedBox(height: 18),

//                               // --- ADDRESS LOCATION TILE ---
//                               Container(
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(18),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       width: 40,
//                                       height: 40,
//                                       decoration: const BoxDecoration(
//                                         color: _softIconBg,
//                                         shape: BoxShape.circle,
//                                       ),
//                                       child: const Icon(
//                                         Icons.location_on_outlined,
//                                         size: 20,
//                                         color: _primaryGreen,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 12),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             addressText.isNotEmpty
//                                                 ? addressText
//                                                 : hotel.city,
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                             style: const TextStyle(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.w600,
//                                               color: _textMuted,
//                                             ),
//                                           ),
//                                           const SizedBox(height: 2),
//                                           const Text(
//                                             'Lihat rute di peta',
//                                             style: TextStyle(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.w700,
//                                               color: _textDark,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               // --- BOTTOM GET DIRECTIONS CTA BAR ---
//               Container(
//                 padding: EdgeInsets.fromLTRB(18,10,18,
//                   MediaQuery.of(context).padding.bottom + 14,
//                 ),
//                 color: _bgColor,
//                 child: PrimaryButton(
//                   text: 'Get directions',
//                   icon: Icons.directions_outlined,
//                   backgroundColor: _darkButton,
//                   textColor: Colors.white,
//                   borderRadius: 999,
//                   onPressed: () => _openDirections(context, hotel, lang),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

// class _CircleOverlayButton extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback onTap;
//   final Color iconColor;

//   const _CircleOverlayButton({
//     required this.icon,
//     required this.onTap,
//     this.iconColor = Colors.white,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Colors.black.withValues(alpha: 0.28),
//       shape: const CircleBorder(),
//       child: InkWell(
//         customBorder: const CircleBorder(),
//         onTap: onTap,
//         child: SizedBox(
//           width: 40,
//           height: 40,
//           child: Icon(icon, color: iconColor, size: 20),
//         ),
//       ),
//     );
//   }
// }

// class _HeroFallbackBanner extends StatelessWidget {
//   const _HeroFallbackBanner();

//   static const Color _darkOliveHeader = Color(0xFF3E5243);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       height: 310,
//       color: _darkOliveHeader,
//       alignment: Alignment.center,
//       child: const Icon(
//         Icons.apartment_rounded,
//         size: 64,
//         color: Colors.white54,
//       ),
//     );
//   }
// }

// class _PlaceholderMediaBox extends StatelessWidget {
//   const _PlaceholderMediaBox();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xFF3E5243),
//       alignment: Alignment.center,
//       child: const Icon(
//         Icons.restaurant_menu_rounded,
//         color: Colors.white70,
//         size: 24,
//       ),
//     );
//   }
// }

// class _FacilityCard extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String subtitle;

//   const _FacilityCard({
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//   });

//   static const Color _primaryGreen = Color(0xFF1F3A2E);
//   static const Color _softIconBg = Color(0xFFE7EFE9);
//   static const Color _textDark = Color(0xFF161B18);
//   static const Color _textMuted = Color(0xFF6B726E);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 34,
//             height: 34,
//             decoration: const BoxDecoration(
//               color: _softIconBg,
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, size: 18, color: _primaryGreen),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w800,
//               color: _textDark,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             subtitle,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(
//               fontSize: 12,
//               color: _textMuted,
//               height: 1.35,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _MenuPreviewCard extends StatelessWidget {
//   final HotelMenuItemModel item;
//   final String lang;

//   const _MenuPreviewCard({
//     required this.item,
//     required this.lang,
//   });

//   static const Color _textDark = Color(0xFF161B18);
//   static const Color _textMuted = Color(0xFF6B726E);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 142,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ClipRRect(
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
//             child: SizedBox(
//               width: double.infinity,
//               height: 92,
//               child: item.imageUrl != null && item.imageUrl!.trim().isNotEmpty
//                   ? Image.network(
//                       item.imageUrl!,
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, _, _) => const _PlaceholderMediaBox(),
//                     )
//                   : const _PlaceholderMediaBox(),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   item.getName(lang),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w700,
//                     color: _textDark,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   CurrencyHelper.formatRupiah(item.price),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                     color: _textMuted,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }