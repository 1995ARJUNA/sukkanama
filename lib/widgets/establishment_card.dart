import 'package:flutter/material.dart';
import 'package:sukkanama/core/models/establishment.dart';
import 'package:url_launcher/url_launcher.dart';

class EstablishmentCard extends StatelessWidget {
  final Establishment establishment;

  const EstablishmentCard({
    super.key,
    required this.establishment,
  });

  @override
  Widget build(BuildContext context) {
    bool isApproved = establishment.approvalStatus == 'approved';
    List<String> facilitiesList = establishment.extraFacilities?.split(',').map((e) => e.trim()).toList() ?? [];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      elevation: 4.0,
      child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      establishment.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Chip(
                    label: Text(
                      establishment.type,
                      style: const TextStyle(fontSize: 10),
                    ),
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    padding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                ],
              ),
              const SizedBox(height: 4.0),
              Text(
                establishment.address,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatusBadge(
                      isApproved ? 'Approved' : 'Pending',
                      isApproved ? Colors.green : Colors.orange),
                  Text(
                    '${establishment.bookingAdvancePercentage.toStringAsFixed(0)}% Advance',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildActionButton(
                    icon: Icons.call,
                    label: 'Call',
                    onPressed: () => _launchURL('tel:${establishment.voiceNo}'),
                  ),
                  _buildActionButton(
                    icon: Icons.message,
                    label: 'WhatsApp',
                    onPressed: () => _launchURL('https://wa.me/${establishment.whatsappNo}'),
                  ),
                  _buildActionButton(
                    icon: Icons.qr_code,
                    label: 'QR',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('QR Code functionality coming soon!')),
                      );
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.location_on,
                    label: 'Location',
                    onPressed: () => _launchURL('https://www.google.com/maps/search/?api=1&query=${establishment.googleLocationAddress}'),
                  ),
                ],
              ),
              if (facilitiesList.isNotEmpty) ...[
                const SizedBox(height: 8.0),
                const Text(
                  'Facilities:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 4.0),
                Wrap(
                  spacing: 6.0,
                  runSpacing: 2.0,
                  children: facilitiesList
                      .map((facility) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle,
                                  color: Theme.of(context).primaryColor, size: 14),
                              const SizedBox(width: 4.0),
                              Text(facility, style: const TextStyle(fontSize: 12),),
                            ],
                          ))
                      .toList(),
                ),
              ]
            ],
          ),
        ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.blueAccent, size: 20,),
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.blueAccent),
        ),
      ],
    );
  }

  Future<void> _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      debugPrint('Could not launch $url');
    }
  }
}
