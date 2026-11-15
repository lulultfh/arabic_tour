import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/core/widget/scrollable_info.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:flutter/material.dart';

class DestinationDetailPage extends StatefulWidget {
  final DestinationModel destination;
  const DestinationDetailPage({super.key, required this.destination});

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: const Color(0xFFE2E8F0),
            width: double.infinity,
            height: double.infinity,
            child: const Center(
              child: Icon(Icons.map, size: 100, color: Colors.black12),
            ),
          ),
          
          Positioned(
            top: 40,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.45,
            minChildSize: 0.35,
            maxChildSize: 0.75,
            builder: (context, scrollController) {
              return ScrollableInfo(
                scrollController: scrollController,
                category: widget.destination.destinationType,
                title: widget.destination.nameId ?? widget.destination.nameAr,
                timeStatus: widget.destination.openingHours['status'] ?? 'Buka Saat Ini',
                description: widget.destination.descriptionId ?? 'Belum ada deskripsi untuk destinasi ini.',
                rating: widget.destination.ratingAvg,
                features: const ['Mushola', 'Restoran', 'Area Parkir'], 
                actionButtonText: 'Rute Jalan',
                imageUrl: SupabaseServices.client.storage
                    .from('destination-image')
                    .getPublicUrl('destinations/${widget.destination.id}.jpg'), 
                onActionPressed: () {
                  if (widget.destination.navigationUrl != null) {
                    debugPrint('Membuka rute ke: ${widget.destination.navigationUrl}');
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}