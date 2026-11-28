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

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListTile(
              title: Text('Check-in ${widget.checkIn}'),
              subtitle: Text('${widget.guests} guests'),
            ),

            ExpansionPanelList(
              expansionCallback: (index, isExpanded) {
                setState(() {
                  _rooms[index].isExpanded = isExpanded;
                });
              },
              children: _rooms.map((room) {
                return ExpansionPanel(
                  canTapOnHeader: true,
                  isExpanded: room.isExpanded,
                  headerBuilder: (context, isExpanded) {
                    return ListTile(
                      leading: Icon(room.icon),
                      title: Text(room.name),
                    );
                  },
                  body: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(room.description),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
