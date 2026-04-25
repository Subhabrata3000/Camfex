import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../data/models/photographer.dart';
import '../../data/services/event_type_service.dart';
import '../booking/booking_controller.dart';

class BookingScreen extends StatefulWidget {
  final Photographer photographer;
  const BookingScreen({super.key, required this.photographer});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final BookingController _bookingCtrl = Get.find<BookingController>();
  final EventTypeService _eventTypeService = Get.find<EventTypeService>();
  
  DateTime? _selectedDate;
  String? _selectedTime;
  String? _selectedPackage;
  String? _eventType;
  final _locationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  int _step = 0;
  bool _isSubmitting = false;
  bool _isLoadingEventTypes = true;

  final _times = ['09:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '02:00 PM', '03:00 PM', '04:00 PM', '05:00 PM'];
  List<String> _eventTypes = [];

  @override
  void initState() {
    super.initState();
    _loadEventTypes();
  }

  Future<void> _loadEventTypes() async {
    try {
      final types = await _eventTypeService.getEventTypes();
      setState(() {
        _eventTypes = types;
        if (_eventTypes.isNotEmpty) _eventType = _eventTypes.first;
        _isLoadingEventTypes = false;
      });
    } catch (e) {
      setState(() => _isLoadingEventTypes = false);
    }
  }

  double get _packageAmount {
    final p = widget.photographer;
    if (_selectedPackage?.contains('Basic') ?? false) return p.pricePerHour * 2;
    if (_selectedPackage?.contains('Premium') ?? false) return p.pricePerHour * 8;
    return p.pricePerHour * 4.5; // Standard
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.photographer;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Book Session', style: AppTextStyles.titleLarge),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => Navigator.pop(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_step + 1) / 3,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ),
      body: LoadingOverlay.wrap(
        isLoading: _isSubmitting,
        message: 'Confirming booking...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photographer mini card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider)),
                child: Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(12), child: NetworkImageWithFallback(url: p.avatar, width: 56, height: 56, fit: BoxFit.cover)),
                  const SizedBox(width: 14),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: AppTextStyles.titleMedium),
                    Text(p.specialty, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
                  ]),
                ]),
              ),
              const SizedBox(height: 28),

              // Step indicator
              Row(children: List.generate(3, (i) => Expanded(child: Row(children: [
                Expanded(child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 3,
                  color: i <= _step ? AppColors.primary : AppColors.divider,
                )),
                if (i < 2) const SizedBox(width: 4),
              ])))),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Details', style: TextStyle(fontSize: 11, color: _step >= 0 ? AppColors.primary : AppColors.grey, fontWeight: FontWeight.w600)),
                Text('Schedule', style: TextStyle(fontSize: 11, color: _step >= 1 ? AppColors.primary : AppColors.grey, fontWeight: FontWeight.w600)),
                Text('Confirm', style: TextStyle(fontSize: 11, color: _step >= 2 ? AppColors.primary : AppColors.grey, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 28),

              if (_step == 0) ...[
                const Text('Event Details', style: AppTextStyles.titleLarge),
                const SizedBox(height: 20),
                const Text('Event Type', style: AppTextStyles.titleMedium),
                const SizedBox(height: 12),
                _isLoadingEventTypes 
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : Wrap(spacing: 8, runSpacing: 8, children: _eventTypes.map((e) => GestureDetector(
                  onTap: () => setState(() => _eventType = e),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _eventType == e ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _eventType == e ? AppColors.primary : AppColors.divider),
                    ),
                    child: Text(e, style: TextStyle(color: _eventType == e ? Colors.white : AppColors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                )).toList()),
                const SizedBox(height: 20),
                const Text('Package', style: AppTextStyles.titleMedium),
                const SizedBox(height: 12),
                ...['Basic (2hrs) - ₹${(p.pricePerHour * 2).round()}', 'Standard (5hrs) - ₹${(p.pricePerHour * 4.5).round()}', 'Premium (Full Day) - ₹${(p.pricePerHour * 8).round()}'].asMap().entries.map((e) => GestureDetector(
                  onTap: () => setState(() => _selectedPackage = e.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _selectedPackage == e.value ? AppColors.primary.withOpacity(0.08) : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _selectedPackage == e.value ? AppColors.primary : AppColors.divider, width: _selectedPackage == e.value ? 1.5 : 1),
                    ),
                    child: Row(children: [
                      Icon(_selectedPackage == e.value ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, color: _selectedPackage == e.value ? AppColors.primary : AppColors.grey, size: 20),
                      const SizedBox(width: 12),
                      Text(e.value, style: TextStyle(color: _selectedPackage == e.value ? AppColors.primary : AppColors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                )),
                const SizedBox(height: 20),
                InputField(controller: _locationCtrl, label: 'Event Location', icon: Icons.location_on_outlined),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
                  child: TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    style: const TextStyle(color: AppColors.white, fontSize: 15),
                    decoration: const InputDecoration(
                      labelText: 'Special Notes (optional)',
                      labelStyle: TextStyle(color: AppColors.grey, fontSize: 13),
                      prefixIcon: Padding(padding: EdgeInsets.only(bottom: 48), child: Icon(Icons.note_outlined, color: AppColors.grey, size: 20)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                      floatingLabelStyle: TextStyle(color: AppColors.primary, fontSize: 12),
                    ),
                  ),
                ),
              ] else if (_step == 1) ...[
                const Text('Pick a Date', style: AppTextStyles.titleLarge),
                const SizedBox(height: 20),
                _CalendarPicker(selected: _selectedDate, onSelected: (d) => setState(() => _selectedDate = d)),
                const SizedBox(height: 24),
                const Text('Available Times', style: AppTextStyles.titleMedium),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 2.2),
                  itemCount: _times.length,
                  itemBuilder: (_, i) {
                    final t = _times[i];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTime = t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: _selectedTime == t ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _selectedTime == t ? AppColors.primary : AppColors.divider),
                        ),
                        child: Center(child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _selectedTime == t ? Colors.white : AppColors.grey))),
                      ),
                    );
                  },
                ),
              ] else ...[
                const Text('Confirm Booking', style: AppTextStyles.titleLarge),
                const SizedBox(height: 20),
                GlassCard(
                  child: Column(
                    children: [
                      _ConfirmRow('Photographer', p.name),
                      _ConfirmRow('Event Type', _eventType ?? 'Not selected'),
                      _ConfirmRow('Package', _selectedPackage ?? 'Not selected'),
                      _ConfirmRow('Date', _selectedDate != null ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}' : 'Not selected'),
                      _ConfirmRow('Time', _selectedTime ?? 'Not selected'),
                      _ConfirmRow('Location', _locationCtrl.text.isNotEmpty ? _locationCtrl.text : 'Not specified'),
                      const Divider(color: AppColors.divider),
                      _ConfirmRow('Total', '₹${_packageAmount.round()}', highlight: true),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary.withOpacity(0.15)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
                    const SizedBox(width: 12),
                    Expanded(child: Text('You will be charged only after the photographer confirms your booking.', style: AppTextStyles.bodyMedium.copyWith(fontSize: 12))),
                  ]),
                ),
              ],
              const SizedBox(height: 32),
              Row(children: [
                if (_step > 0) ...[
                  GoldButton(label: 'BACK', isOutlined: true, width: 100, onTap: () => setState(() => _step--)),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: GoldButton(
                    label: _step == 2 ? 'CONFIRM BOOKING' : 'NEXT',
                    onTap: () async {
                      if (_step < 2) {
                        setState(() => _step++);
                      } else {
                        // Submit to API
                        setState(() => _isSubmitting = true);
                        final success = await _bookingCtrl.createBooking({
                          'photographer': p.id, // Primary key
                          'photographerId': p.id, // Alternative key
                          'vendorId': p.userId, // User ID reference
                          'eventType': _eventType,
                          'date': _selectedDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
                          'location': _locationCtrl.text.trim(),
                          'amount': _packageAmount,
                          'notes': _notesCtrl.text.trim(),
                        });
                        setState(() => _isSubmitting = false);
                        
                        if (success) {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: AppColors.surface,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              content: Column(mainAxisSize: MainAxisSize.min, children: [
                                Container(width: 70, height: 70, decoration: BoxDecoration(color: AppColors.success.withOpacity(0.12), shape: BoxShape.circle), child: const Icon(Icons.check_rounded, color: AppColors.success, size: 40)),
                                const SizedBox(height: 20),
                                const Text('Booking Confirmed!', style: AppTextStyles.titleLarge),
                                const SizedBox(height: 8),
                                Text('Your booking with ${p.name} has been sent. You\'ll be notified once confirmed.', textAlign: TextAlign.center, style: AppTextStyles.bodyMedium),
                                const SizedBox(height: 24),
                                GoldButton(label: 'VIEW BOOKINGS', onTap: () { Navigator.pop(context); Navigator.pop(context); }),
                              ]),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ]),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label, value;
  final bool highlight;
  const _ConfirmRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Text(value, style: TextStyle(fontSize: highlight ? 18 : 14, fontWeight: FontWeight.w700, color: highlight ? AppColors.primary : AppColors.white)),
      ]),
    );
  }
}

class _CalendarPicker extends StatefulWidget {
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;
  const _CalendarPicker({required this.selected, required this.onSelected});
  @override
  State<_CalendarPicker> createState() => _CalendarPickerState();
}

class _CalendarPickerState extends State<_CalendarPicker> {
  DateTime _month = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider)),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            GestureDetector(onTap: () => setState(() => _month = DateTime(_month.year, _month.month - 1)), child: const Icon(Icons.chevron_left_rounded, color: AppColors.white)),
            Text('${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][_month.month-1]} ${_month.year}', style: AppTextStyles.titleMedium),
            GestureDetector(onTap: () => setState(() => _month = DateTime(_month.year, _month.month + 1)), child: const Icon(Icons.chevron_right_rounded, color: AppColors.white)),
          ]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: ['S','M','T','W','T','F','S'].map((d) => SizedBox(width: 36, child: Center(child: Text(d, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12, fontWeight: FontWeight.w700))))).toList()),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1),
            itemCount: daysInMonth + firstWeekday,
            itemBuilder: (_, i) {
              if (i < firstWeekday) return const SizedBox();
              final day = i - firstWeekday + 1;
              final date = DateTime(_month.year, _month.month, day);
              final isPast = date.isBefore(DateTime(now.year, now.month, now.day));
              final isSel = widget.selected != null && date.isAtSameMomentAs(widget.selected!);
              return GestureDetector(
                onTap: isPast ? null : () => widget.onSelected(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSel ? AppColors.primary : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Text(
                    '$day',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isPast ? AppColors.divider : isSel ? Colors.white : AppColors.white),
                  )),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
