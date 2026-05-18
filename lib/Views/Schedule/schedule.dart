import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:zakkiyah_admin_app/widgets/app_menu_drawer.dart';
import 'package:zakkiyah_admin_app/widgets/app_screen_header.dart';
import 'package:zakkiyah_admin_app/widgets/responsive_frame.dart';
import 'package:zakkiyah_admin_app/widgets/voice_tap.dart';

class CalenderScreen extends StatefulWidget {
  const CalenderScreen({super.key});

  @override
  State<CalenderScreen> createState() => _CalenderScreenState();
}

class _CalenderScreenState extends State<CalenderScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final Map<DateTime, List<String>> _events = <DateTime, List<String>>{};

  List<String> get _selectedEvents => _events[_normalizeDate(_selectedDay)] ?? <String>[];

  DateTime _normalizeDate(DateTime day) => DateTime(day.year, day.month, day.day);

  List<String> _eventsForDay(DateTime day) {
    return _events[_normalizeDate(day)] ?? <String>[];
  }

  void _addEvent() {
    _showEventDialog(
      title: 'Add Event',
      onSave: (String value) {
        final DateTime key = _normalizeDate(_selectedDay);
        final List<String> current = List<String>.from(_events[key] ?? <String>[]);
        current.add(value);
        setState(() => _events[key] = current);
      },
    );
  }

  void _editFirstEvent() {
    if (_selectedEvents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No event to edit for selected date.')),
      );
      return;
    }
    _showEventDialog(
      title: 'Edit Event',
      initialValue: _selectedEvents.first,
      onSave: (String value) {
        final DateTime key = _normalizeDate(_selectedDay);
        final List<String> current = List<String>.from(_events[key] ?? <String>[]);
        if (current.isEmpty) return;
        current[0] = value;
        setState(() => _events[key] = current);
      },
    );
  }

  void _clearSelectedDateEvents() {
    final DateTime key = _normalizeDate(_selectedDay);
    if (!_events.containsKey(key)) return;
    setState(() => _events.remove(key));
  }

  Future<void> _showEventDialog({
    required String title,
    required ValueChanged<String> onSave,
    String initialValue = '',
  }) async {
    final TextEditingController controller = TextEditingController(text: initialValue);
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Event title'),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) onSave(result);
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      endDrawer: const AppMenuDrawer(),
      body: SafeArea(
        child: ResponsiveFrame(
          tabletMaxWidth: 1300,
          child: Column(
            children: <Widget>[
              AppScreenHeader(
                topBarHeight: 56,
                topBarPadding: EdgeInsets.symmetric(horizontal: 8.w),
                titleContent: Row(
                  children: <Widget>[
                    _crumb('Home'),
                    SizedBox(width: 10.w),
                    _crumb('Calendar', active: true),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _leftActionRail(),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: LayoutBuilder(
                            builder: (_, BoxConstraints constraints) {
                              final bool compact = constraints.maxWidth < 760;
                              final Widget calendar = _calendarCard();
                              final Widget events = _eventsCard(compact: compact);
                              if (compact) {
                                return SingleChildScrollView(
                                  padding: EdgeInsets.only(bottom: 8.h),
                                  child: Column(
                                    children: <Widget>[
                                      calendar,
                                      SizedBox(height: 8.h),
                                      events,
                                    ],
                                  ),
                                );
                              }
                              return Row(
                                children: <Widget>[
                                  Expanded(flex: 6, child: calendar),
                                  Container(width: 1, color: Colors.black12),
                                  Expanded(flex: 4, child: events),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _calendarCard() {
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: TableCalendar<String>(
        firstDay: DateTime.utc(2010, 1, 1),
        lastDay: DateTime.utc(2100, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (DateTime day) => isSameDay(_selectedDay, day),
        eventLoader: _eventsForDay,
        calendarFormat: CalendarFormat.month,
        availableCalendarFormats: const <CalendarFormat, String>{CalendarFormat.month: 'Month'},
        headerStyle: HeaderStyle(
          titleCentered: true,
          formatButtonVisible: false,
          titleTextStyle: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        calendarStyle: CalendarStyle(
          markerDecoration: const BoxDecoration(
            color: Colors.deepOrange,
            shape: BoxShape.circle,
          ),
          todayDecoration: const BoxDecoration(
            color: Color(0x5563CCF8),
            shape: BoxShape.circle,
          ),
          selectedDecoration: const BoxDecoration(
            color: Color(0xFF63CCF8),
            shape: BoxShape.circle,
          ),
        ),
        onDaySelected: (DateTime selectedDay, DateTime focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onPageChanged: (DateTime focusedDay) {
          _focusedDay = focusedDay;
        },
      ),
    );
  }

  Widget _eventsCard({bool compact = false}) {
    final Widget eventsBody = _selectedEvents.isEmpty
        ? Center(
            child: Text(
              'No events for this date.',
              style: TextStyle(fontSize: 14.sp, color: Colors.black54),
            ),
          )
        : ListView.separated(
            itemCount: _selectedEvents.length,
            separatorBuilder: (_, __) => SizedBox(height: 8.h),
            itemBuilder: (_, int index) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F8FF),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(_selectedEvents[index], style: TextStyle(fontSize: 14.sp)),
              );
            },
          );

    return Padding(
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Events',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
          Text(
            '${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
            style: TextStyle(fontSize: 13.sp, color: Colors.black54),
          ),
          SizedBox(height: 10.h),
          if (compact)
            SizedBox(height: 220.h, child: eventsBody)
          else
            Expanded(child: eventsBody),
        ],
      ),
    );
  }

  Widget _leftActionRail() {
    final bool isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: (isLandscape ? 78 : 92).w,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFE3E3E3),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            SizedBox(height: 8.h),
            _railIcon(
              icon: Icons.arrow_back,
              label: 'Back',
              announceText: 'Back',
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(height: 8.h),
            _railIcon(
              icon: Icons.add_box_outlined,
              label: 'Add',
              announceText: 'Add event',
              onTap: _addEvent,
            ),
            SizedBox(height: 8.h),
            _railIcon(
              icon: Icons.edit_note_outlined,
              label: 'Edit',
              announceText: 'Edit first event',
              onTap: _editFirstEvent,
            ),
            SizedBox(height: 20.h),
            _railIcon(
              icon: Icons.delete_outline,
              label: 'Clear',
              announceText: 'Clear selected day events',
              onTap: _clearSelectedDateEvents,
            ),
            SizedBox(height: 20.h),
            _railIcon(
              icon: Icons.today_outlined,
              label: 'Today',
              announceText: 'Jump to today',
              onTap: () {
                final DateTime now = DateTime.now();
                setState(() {
                  _selectedDay = now;
                  _focusedDay = now;
                });
              },
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  Widget _railIcon({
    required IconData icon,
    required String label,
    required String announceText,
    required VoidCallback onTap,
  }) {
    final bool isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return VoiceTap(
      announceText: announceText,
      onTap: () async => onTap(),
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        width: (isLandscape ? 54 : 64).w,
        padding: EdgeInsets.symmetric(vertical: (isLandscape ? 6 : 8).h),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, size: (isLandscape ? 18 : 22).w, color: isDark ? Colors.white70 : Colors.black54),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                fontSize: (isLandscape ? 9 : 10).sp,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _crumb(String text, {bool active = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.black : Colors.white,
          fontSize: 20.sp,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
