import 'dart:math';

import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import 'cartoon_ui.dart';

/// Builds the right answer widget for a question.
///
/// [onChanged] gets the current answer, or null while the answer is incomplete.
/// Give each attempt a new [Key] so the input resets when the child retries.
class AnswerInput extends StatelessWidget {
  const AnswerInput({super.key, required this.question, required this.onChanged});

  final Question question;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    switch (question.type) {
      case QuestionType.multipleChoice:
        return ChoiceAnswer(options: question.options, onChanged: onChanged);
      case QuestionType.numberInput:
        return NumberAnswer(prefix: question.prefix, suffix: question.suffix, onChanged: onChanged);
      case QuestionType.ordering:
        return OrderingAnswer(items: question.items, unit: question.unit, onChanged: onChanged);
      case QuestionType.matching:
        return MatchingAnswer(pairs: question.pairs, onChanged: onChanged);
    }
  }
}

// ---------------------------------------------------------------------------
// Multiple choice
// ---------------------------------------------------------------------------

class ChoiceAnswer extends StatefulWidget {
  const ChoiceAnswer({super.key, required this.options, required this.onChanged});

  final List<String> options;
  final ValueChanged<Object?> onChanged;

  @override
  State<ChoiceAnswer> createState() => _ChoiceAnswerState();
}

class _ChoiceAnswerState extends State<ChoiceAnswer> {
  String? _selected;

  static const _colors = [AppColors.blue, AppColors.orange, AppColors.green, AppColors.pink];

  @override
  Widget build(BuildContext context) {
    final short = widget.options.every((o) => o.characters.length <= 3);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: List.generate(widget.options.length, (i) {
        final option = widget.options[i];
        final selected = option == _selected;
        final color = _colors[i % _colors.length];
        return GestureDetector(
          onTap: () {
            AudioService.instance.play(Sfx.tap);
            setState(() => _selected = option);
            widget.onChanged(option);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: short ? 80 : double.infinity,
            constraints: BoxConstraints(minHeight: short ? 80 : 58),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            transform: Matrix4.translationValues(0, selected ? 3 : 0, 0),
            decoration: BoxDecoration(
              color: selected ? color : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.ink, width: kOutline),
              boxShadow: [BoxShadow(color: AppColors.ink, offset: Offset(0, selected ? 2 : 5))],
            ),
            child: Row(
              mainAxisSize: short ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: short ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                if (!short) ...[
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: selected ? Colors.white : color,
                    child: Text(
                      String.fromCharCode(65 + i),
                      style: AppText.small(selected ? color : Colors.white).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    option,
                    textAlign: short ? TextAlign.center : TextAlign.start,
                    style: (short ? AppText.title() : AppText.question(selected ? Colors.white : AppColors.ink))
                        .copyWith(fontSize: short ? 38 : 21),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Number input with an on-screen keypad (no system keyboard to cover the screen)
// ---------------------------------------------------------------------------

class NumberAnswer extends StatefulWidget {
  const NumberAnswer({super.key, required this.prefix, required this.suffix, required this.onChanged});

  final String prefix;
  final String suffix;
  final ValueChanged<Object?> onChanged;

  @override
  State<NumberAnswer> createState() => _NumberAnswerState();
}

class _NumberAnswerState extends State<NumberAnswer> {
  String _value = '';

  void _press(String key) {
    AudioService.instance.play(Sfx.tap);
    setState(() {
      if (key == '⌫') {
        if (_value.isNotEmpty) _value = _value.substring(0, _value.length - 1);
      } else if (key == 'C') {
        _value = '';
      } else if (_value.length < 6) {
        _value += key;
      }
    });
    widget.onChanged(_value.isEmpty ? null : _value);
  }

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', '⌫'];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CartoonCard(
          color: const Color(0xFFFFF8E8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.prefix.isNotEmpty) Text('${widget.prefix} ', style: AppText.heading()),
              Flexible(
                child: Text(
                  _value.isEmpty ? '?' : _value,
                  key: const Key('number_display'),
                  style: AppText.title(_value.isEmpty ? Colors.black26 : AppColors.ink),
                ),
              ),
              if (widget.suffix.isNotEmpty) Text(' ${widget.suffix}', style: AppText.heading()),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 270,
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.7,
            children: [
              for (final key in keys)
                GestureDetector(
                  key: Key('key_$key'),
                  onTap: () => _press(key),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: key == 'C' ? AppColors.red : (key == '⌫' ? AppColors.yellow : Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.ink, width: 2.5),
                      boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, 3))],
                    ),
                    child: Text(
                      key,
                      style: AppText.heading(key == 'C' ? Colors.white : AppColors.ink),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Drag-and-drop ordering
// ---------------------------------------------------------------------------

class OrderingAnswer extends StatefulWidget {
  const OrderingAnswer({super.key, required this.items, required this.unit, required this.onChanged});

  final List<String> items;
  final String unit;
  final ValueChanged<Object?> onChanged;

  @override
  State<OrderingAnswer> createState() => _OrderingAnswerState();
}

class _OrderingAnswerState extends State<OrderingAnswer> {
  late final List<int> _display; // shuffled item indexes shown in the pool
  late final List<int?> _slots; // which item index sits in each slot

  @override
  void initState() {
    super.initState();
    _display = List.generate(widget.items.length, (i) => i)..shuffle(Random());
    _slots = List<int?>.filled(widget.items.length, null);
  }

  void _notify() {
    if (_slots.every((s) => s != null)) {
      widget.onChanged(_slots.map((s) => widget.items[s!]).toList());
    } else {
      widget.onChanged(null);
    }
  }

  void _place(int itemIndex, int slot) {
    setState(() {
      final existing = _slots.indexOf(itemIndex);
      if (existing != -1) _slots[existing] = null;
      _slots[slot] = itemIndex; // an item already in this slot returns to the pool
    });
    AudioService.instance.play(Sfx.tap);
    _notify();
  }

  void _remove(int slot) {
    if (_slots[slot] == null) return;
    setState(() => _slots[slot] = null);
    AudioService.instance.play(Sfx.tap);
    _notify();
  }

  void _tapPoolItem(int itemIndex) {
    final empty = _slots.indexOf(null);
    if (empty != -1) _place(itemIndex, empty);
  }

  Widget _chip(int itemIndex, {bool ghost = false}) {
    final text = widget.unit.isEmpty ? widget.items[itemIndex] : '${widget.items[itemIndex]} ${widget.unit}';
    return Opacity(
      opacity: ghost ? 0.35 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.ink, width: 2.5),
          boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, 3))],
        ),
        child: Text(text, style: AppText.heading()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final poolItems = _display.where((i) => !_slots.contains(i)).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: List.generate(_slots.length, (slot) {
            return DragTarget<int>(
              onWillAcceptWithDetails: (_) => true,
              onAcceptWithDetails: (details) => _place(details.data, slot),
              builder: (context, candidate, _) {
                final item = _slots[slot];
                return GestureDetector(
                  key: Key('slot_$slot'),
                  onTap: () => _remove(slot),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 70, minHeight: 56),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: candidate.isNotEmpty ? AppColors.sky : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.ink, width: 2.5),
                    ),
                    child: item == null
                        ? Text('${slot + 1}', style: AppText.heading(Colors.black26))
                        : _chip(item),
                  ),
                );
              },
            );
          }),
        ),
        const SizedBox(height: 8),
        Text('Drag the cards into the boxes (or tap them).', style: AppText.small(Colors.black54)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final i in poolItems)
              Draggable<int>(
                key: Key('pool_${widget.items[i]}'),
                data: i,
                feedback: Material(color: Colors.transparent, child: _chip(i)),
                childWhenDragging: _chip(i, ghost: true),
                child: GestureDetector(onTap: () => _tapPoolItem(i), child: _chip(i)),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Matching (tap a left card, then tap its partner on the right)
// ---------------------------------------------------------------------------

class MatchingAnswer extends StatefulWidget {
  const MatchingAnswer({super.key, required this.pairs, required this.onChanged});

  final List<MatchPair> pairs;
  final ValueChanged<Object?> onChanged;

  @override
  State<MatchingAnswer> createState() => _MatchingAnswerState();
}

class _MatchingAnswerState extends State<MatchingAnswer> {
  late final List<String> _rights;
  final Map<String, String> _matches = {}; // left -> right
  String? _selectedLeft;

  static const _colors = [AppColors.blue, AppColors.orange, AppColors.green, AppColors.pink, AppColors.purple];

  @override
  void initState() {
    super.initState();
    _rights = widget.pairs.map((p) => p.right).toList()..shuffle(Random());
  }

  Color? _colorForLeft(String left) {
    if (!_matches.containsKey(left) && left != _selectedLeft) return null;
    final index = widget.pairs.indexWhere((p) => p.left == left);
    return _colors[index % _colors.length];
  }

  String? _leftForRight(String right) {
    for (final e in _matches.entries) {
      if (e.value == right) return e.key;
    }
    return null;
  }

  void _notify() {
    widget.onChanged(_matches.length == widget.pairs.length ? Map<String, String>.from(_matches) : null);
  }

  void _tapLeft(String left) {
    AudioService.instance.play(Sfx.tap);
    setState(() {
      if (_matches.containsKey(left)) {
        _matches.remove(left); // un-match
        _selectedLeft = left;
      } else {
        _selectedLeft = left;
      }
    });
    _notify();
  }

  void _tapRight(String right) {
    AudioService.instance.play(Sfx.tap);
    setState(() {
      final owner = _leftForRight(right);
      if (owner != null) {
        _matches.remove(owner);
        _selectedLeft = owner;
      } else if (_selectedLeft != null) {
        _matches[_selectedLeft!] = right;
        _selectedLeft = null;
      }
    });
    _notify();
  }

  Widget _tile(String text, Color? color, VoidCallback onTap, Key key) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 58,
        alignment: Alignment.center,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.ink, width: 2.5),
          boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, 3))],
        ),
        child: Text(text, style: AppText.heading(color == null ? AppColors.ink : Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              for (final pair in widget.pairs)
                _tile(pair.left, _colorForLeft(pair.left), () => _tapLeft(pair.left), Key('left_${pair.left}')),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          child: Icon(Icons.swap_horiz_rounded, size: 30, color: AppColors.ink),
        ),
        Expanded(
          child: Column(
            children: [
              for (final right in _rights)
                _tile(
                  right,
                  _leftForRight(right) == null ? null : _colorForLeft(_leftForRight(right)!),
                  () => _tapRight(right),
                  Key('right_$right'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
