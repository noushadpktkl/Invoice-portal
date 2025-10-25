
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomDateRangeDialog extends StatefulWidget {
  const CustomDateRangeDialog({super.key});

  @override
  State<CustomDateRangeDialog> createState() => _CustomDateRangeDialogState();
}

class _CustomDateRangeDialogState extends State<CustomDateRangeDialog> {
  DateTime _currentMonth = DateTime.now();
  DateTime? _startDate;
  DateTime? _endDate;

  void _onDateTap(DateTime selected) {
    setState(() {
      if (_startDate == null || (_startDate != null && _endDate != null)) {
        _startDate = selected;
        _endDate = null;
      } else if (selected.isBefore(_startDate!)) {
        _startDate = selected;
      } else {
        _endDate = selected;
      }
    });
  }

  bool _isInRange(DateTime date) {
    if (_startDate == null) return false;
    if (_endDate == null) return date == _startDate!;
    return !date.isBefore(_startDate!) && !date.isAfter(_endDate!);
  }

  Future<void> _showJumpDialog() async {
    final monthController = TextEditingController(text: _currentMonth.month.toString());
    final yearController = TextEditingController(text: _currentMonth.year.toString());

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Jump to Month/Year"),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: monthController,
                decoration: const InputDecoration(labelText: "Month (1-12)"),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: yearController,
                decoration: const InputDecoration(labelText: "Year"),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final m = int.tryParse(monthController.text);
              final y = int.tryParse(yearController.text);
              if (m != null && y != null && m >= 1 && m <= 12) {
                setState(() {
                  _currentMonth = DateTime(y, m);
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Go"),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCalendarDays() {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final startWeekday = firstDayOfMonth.weekday % 7;

    List<Widget> dayWidgets = [];

    for (int i = 0; i < startWeekday; i++) {
      dayWidgets.add(const SizedBox());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_currentMonth.year, _currentMonth.month, day);
      final selected = _isInRange(date);
      final isStart = date == _startDate;
      final isEnd = date == _endDate;

      dayWidgets.add(
        GestureDetector(
          onTap: () => _onDateTap(date),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              decoration: BoxDecoration(color: selected ? (isStart || isEnd ? Color(0xffF0E100) : Color(0xffF0E100).withOpacity(0.4)) : null, borderRadius: BorderRadius.circular(6)),
              alignment: Alignment.center,
              child: Text(
                "$day",
                style: TextStyle(fontWeight: isStart || isEnd ? FontWeight.bold : FontWeight.w400, color: isStart || isEnd ? Color(0xff171717) : Colors.black),
              ),
            ),
          ),
        ),
      );
    }

    return dayWidgets;
  }

  String _format(DateTime? date) {
    if (date == null) return "--/--/----";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                  }),
                  icon: const Icon(Icons.chevron_left),
                ),
                GestureDetector(
                  onTap: _showJumpDialog,
                  child: Row(
                    children: [
                      Text("${_currentMonth.month.toString().padLeft(2, '0')}/${_currentMonth.year}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                  }),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 10),

            /// Week Headers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                  .map(
                    (d) => Expanded(
                  child: Center(
                    child: Text(d, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ),
              )
                  .toList(),
            ),
            const SizedBox(height: 6),

            /// Calendar Grid
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 1.1,
              physics: const NeverScrollableScrollPhysics(),
              children: _buildCalendarDays(),
            ),
            const SizedBox(height: 16),

            /// Selected Dates Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _DateDisplay(label: "Start", value: _format(_startDate)),
                const Icon(Icons.arrow_forward, size: 16),
                _DateDisplay(label: "End", value: _format(_endDate)),
              ],
            ),
            const SizedBox(height: 16),

            /// Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: (_startDate != null && _endDate != null) ? () => Navigator.pop(context, DateTimeRange(start: _startDate!, end: _endDate!)) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xffF0E100),
                    foregroundColor: Color(0xff171717),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Apply"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DateDisplay extends StatelessWidget {
  final String label;
  final String value;

  const _DateDisplay({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}