import 'package:flutter/material.dart';

import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage>
    with TickerProviderStateMixin {
  static const Color primaryBlue = Color(0xFF0878D1);
  static const Color lightBackground = Color(0xFFF5F7FA);

  late final List<RoomType> _rooms;

  // Animation 1: Room entrance animation
  late final AnimationController _entranceController;
  late final List<Animation<double>> _roomAnimations;

  @override
  void initState() {
    super.initState();

    _rooms = buildRooms(widget.preferred);

    // Control the entrance animation.
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Give each room a different animation start time.
    _roomAnimations = List.generate(_rooms.length, (index) {
      final start = index * 0.18;

      return CurvedAnimation(
        parent: _entranceController,
        curve: Interval(start, 1.0, curve: Curves.easeOutCubic),
      );
    });

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  String _getPrice(RoomType room) {
    switch (room.preference) {
      case RoomPreference.single:
        return 'RM 120';
      case RoomPreference.double:
        return 'RM 180';
      case RoomPreference.family:
        return 'RM 260';
    }
  }

  // Booking summary card
  Widget _buildBookingSummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: primaryBlue, size: 22),
              SizedBox(width: 10),
              Text(
                'Your Booking Details',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263238),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  icon: Icons.calendar_month,
                  label: 'Check-in',
                  value: widget.checkIn,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryItem(
                  icon: Icons.people_outline,
                  label: 'Guests',
                  value: '${widget.guests} guests',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: primaryBlue),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263238),
            ),
          ),
        ],
      ),
    );
  }

  // Animation 1: Fade and slide each room into view.
  Widget _buildAnimatedRoomHeader({
    required RoomType room,
    required int index,
  }) {
    final isPreferred = room.preference == widget.preferred;
    final animation = _roomAnimations[index];

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
        ).animate(animation),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FC),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(room.icon, color: primaryBlue, size: 26),
          ),
          title: Text(
            room.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF263238),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(
              children: [
                Text(
                  '${_getPrice(room)} / night',
                  style: const TextStyle(
                    color: primaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (isPreferred) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F3FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Preferred',
                      style: TextStyle(
                        color: primaryBlue,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Animation 2: Smoothly expand and fade room details.
  Widget _buildAnimatedRoomDetails(RoomType room) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        opacity: room.isExpanded ? 1.0 : 0.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F9FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Room Description',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263238),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  room.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 17,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${_getPrice(room)} per night',
                      style: const TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Room list with expandable panels.
  Widget _buildRoomList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: ExpansionPanelList(
          elevation: 0,
          expandedHeaderPadding: EdgeInsets.zero,
          expansionCallback: (index, isExpanded) {
            setState(() {
              _rooms[index].isExpanded = isExpanded;
            });
          },
          children: _rooms.asMap().entries.map((entry) {
            final index = entry.key;
            final room = entry.value;

            return ExpansionPanel(
              canTapOnHeader: true,
              isExpanded: room.isExpanded,
              backgroundColor: Colors.white,
              headerBuilder: (context, isExpanded) {
                return _buildAnimatedRoomHeader(room: room, index: index);
              },
              body: _buildAnimatedRoomDetails(room),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text(
          'Choose Your Room',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select Your Room',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Choose the one that suits your stay.',
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.5),
            ),

            const SizedBox(height: 20),

            _buildBookingSummary(),

            const SizedBox(height: 24),

            const Text(
              'Available Rooms',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 12),

            _buildRoomList(),

            const SizedBox(height: 24),

            const Center(
              child: Text(
                'Choose a room to view more details.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
