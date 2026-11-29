import 'package:flutter/material.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  static const Color primaryBlue = Color(0xFF0878D1);
  static const Color lightBackground = Color(0xFFF5F7FA);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;

  double _guests = 2;
  RoomPreference _room = RoomPreference.double;

  bool _breakfast = false;
  bool _accepted = false;

  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryBlue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF263238),
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted || picked == null) return;

    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();

    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });

    if (!formIsValid || dateError != null || policyError != null) {
      return;
    }

    final guest = _nameController.text.trim();

    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking saved for $guest'),
        backgroundColor: primaryBlue,
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryBlue),
      filled: true,
      fillColor: const Color(0xFFF8FAFD),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryBlue, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263238),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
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
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    const errorStyle = TextStyle(color: Colors.red, fontSize: 12);

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text(
          'Book a Room',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Booking introduction
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.hotel_rounded, color: Colors.white, size: 32),
                    SizedBox(height: 12),
                    Text(
                      'Complete Your Booking',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Please enter your details.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Guest information
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      'Guest Information',
                      subtitle: 'Please provide your contact details.',
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _nameController,
                      decoration: _inputDecoration(
                        label: 'Guest name',
                        icon: Icons.person_outline,
                      ),
                      validator: validateName,
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration(
                        label: 'Phone number',
                        icon: Icons.phone_outlined,
                      ),
                      validator: validatePhone,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Check-in date
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      'Check-in Date',
                      subtitle: 'Select your check-in date.',
                    ),

                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        _checkIn == null
                            ? 'Choose check-in date'
                            : MaterialLocalizations.of(context)
                                  .formatShortDate(_checkIn!),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryBlue,
                        side: const BorderSide(color: Color(0xFFB7D8F3)),
                        backgroundColor: const Color(0xFFF8FAFD),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),

                    if (_dateError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 12),
                        child: Text(_dateError!, style: errorStyle),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Guest and room preferences
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      'Room Preferences',
                      subtitle: '(1 guest - 6 guests).',
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        const Icon(Icons.people_outline, color: primaryBlue),
                        const SizedBox(width: 10),
                        Text(
                          'Guests: ${_guests.round()}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF263238),
                          ),
                        ),
                      ],
                    ),

                    Slider(
                      value: _guests,
                      min: 1,
                      max: 6,
                      divisions: 5,
                      label: _guests.round().toString(),
                      activeColor: primaryBlue,
                      inactiveColor: const Color(0xFFD9EAF8),
                      onChanged: (value) {
                        setState(() {
                          _guests = value;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Room preference',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF263238),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SegmentedButton<RoomPreference>(
                      segments: const [
                        ButtonSegment(
                          value: RoomPreference.single,
                          label: Text('Single'),
                          icon: Icon(Icons.person_outline),
                        ),
                        ButtonSegment(
                          value: RoomPreference.double,
                          label: Text('Double'),
                          icon: Icon(Icons.people_outline),
                        ),
                        ButtonSegment(
                          value: RoomPreference.family,
                          label: Text('Family'),
                          icon: Icon(Icons.family_restroom),
                        ),
                      ],
                      selected: {_room},
                      style: SegmentedButton.styleFrom(
                        foregroundColor: primaryBlue,
                        selectedForegroundColor: Colors.white,
                        selectedBackgroundColor: primaryBlue,
                      ),
                      onSelectionChanged: (selection) {
                        setState(() {
                          _room = selection.first;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    const Divider(color: Color(0xFFEDF0F4)),

                    // FIX: Material prevents the ListTile background
                    // assertion inside the decorated card.
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.free_breakfast_outlined,
                          color: primaryBlue,
                        ),
                        title: const Text(
                          'Include breakfast',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: const Text(
                          'Add breakfast to your stay',
                          style: TextStyle(fontSize: 12),
                        ),
                        activeThumbColor: primaryBlue,
                        value: _breakfast,
                        onChanged: (value) {
                          setState(() {
                            _breakfast = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Hotel policy
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle('Hotel Policy'),

                    const SizedBox(height: 8),

                    // FIX: Material prevents the ListTile background
                    // assertion inside the decorated card.
                    Material(
                      color: Colors.transparent,
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'I accept the hotel policy',
                          style: TextStyle(fontSize: 14),
                        ),
                        value: _accepted,
                        activeColor: primaryBlue,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (bool? value) {
                          setState(() {
                            _accepted = value ?? false;
                            _policyError = null;
                          });
                        },
                      ),
                    ),

                    if (_policyError != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(_policyError!, style: errorStyle),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Reserve button
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.hotel_rounded),
                      SizedBox(width: 10),
                      Text(
                        'Reserve',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Center(
                child: Text(
                  'Thank you for choosing our hotel!',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
