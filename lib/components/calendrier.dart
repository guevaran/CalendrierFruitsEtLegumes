import 'dart:convert';
import 'dart:math' as math;

import 'package:calendrier_fruits_et_legumes/components/fruit_tile.dart';
import 'package:calendrier_fruits_et_legumes/components/month.dart';
import 'package:calendrier_fruits_et_legumes/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class Calendrier extends StatefulWidget {
  final ValueNotifier<bool> showCereales;
  final ValueNotifier<bool> showFruits;
  final ValueNotifier<bool> showLegumes;
  final ValueNotifier<String> sortBy;

  const Calendrier({super.key, required this.showFruits, required this.showLegumes, required this.showCereales, required this.sortBy});

  @override
  State<Calendrier> createState() => _CalendrierState();
}

class _CalendrierState extends State<Calendrier> {
  late Future<Map<String, dynamic>> _months;
  late Future<Map<String, dynamic>> _fruitsById;
  Map<String, dynamic>? _fruitsByMonth;
  late int _selectedMonth;
  final _monthScrollController = ItemScrollController();
  final _monthPositionsListener = ItemPositionsListener.create();
  bool _initialMonthCentered = false;

  @override
  void setState(fn) {
    if(mounted) {
      super.setState(fn);
    }
  }

  @override
  void initState() {
    super.initState();

    _selectedMonth = DateTime.now().month;
    _months = _getDataFromJsonFile('months');
    _fruitsById = _getDataFromJsonFile('fruits');

    _generateFruitsByMonth();
    widget.showCereales.addListener(() {
      _generateFruitsByMonth();
      setState(() => _fruitsByMonth);
    });
    widget.showFruits.addListener(() {
      _generateFruitsByMonth();
      setState(() => _fruitsByMonth);
    });
    widget.showLegumes.addListener(() {
      _generateFruitsByMonth();
      setState(() => _fruitsByMonth);
    });
    widget.sortBy.addListener(() {
      _generateFruitsByMonth();
      setState(() => _fruitsByMonth);
    });

  }

  void _centerMonth(int monthIndex) {
    _monthScrollController.scrollTo(
      index: monthIndex,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: 0.5,
    );
  }

  void _scrollMonths({required bool forward}) {
    final positions = _monthPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final firstVisible = positions.map((position) => position.index).reduce(math.min);
    final target = (firstVisible + (forward ? 3 : -3)).clamp(0, 11);
    _monthScrollController.scrollTo(
      index: target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: 0,
    );
  }

  Future<Map<String, dynamic>> _getDataFromJsonFile(String fileName) async {
    return json.decode(await rootBundle.loadString('assets/json/$fileName.json'));
  }

  void _generateFruitsByMonth() {
    _fruitsByMonth = {};
    _fruitsById.then((fruitsById) {
      for (var k in fruitsById.keys) {
        for (var i = 1; i <= 12; i++) {
          _fruitsByMonth!.putIfAbsent(i.toString(), () => []);
          if (fruitsById[k]['months'].contains(i.toString()) && _checkFruitType(fruitsById[k]['type'])) {
            _fruitsByMonth![i.toString()].add(fruitsById[k]);
          }
        }
      }

      // sorting
      for (var i = 1; i <= 12; i++) {
        switch (widget.sortBy.value) {
          case 'alphabet':
            _fruitsByMonth![i.toString()].sort((e1, e2) => compareLabelsAlphabetically(e1['label'] as String, e2['label'] as String));
            break;
        }
      }
    });
  }

  bool _checkFruitType(String type) {
    switch (type) {
      case 'fruit':
        if (widget.showFruits.value) return true;
        break;
      case 'legume':
        if (widget.showLegumes.value) return true;
        break;
      case 'cereale':
        if (widget.showCereales.value) return true;
        break;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Column(
      children: [
        Expanded(
          child: Container(
            alignment: Alignment.center,
            child: FutureBuilder(
              future: _fruitsById,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  debugPrint(snapshot.error.toString());
                  return Center(child: Text('An error has occured', style: TextStyle(color: Theme.of(context).colorScheme.error)));
                } else if (snapshot.hasData) {
                  return SingleChildScrollView(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (_fruitsByMonth != null && _fruitsByMonth![_selectedMonth.toString()] != null) ...[
                          for (var fruit in _fruitsByMonth![_selectedMonth.toString()]) FruitTile(fruit: fruit),
                        ],
                      ],
                    ),
                  );
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
        ),
        Container(
          height: 60 * (textScale < 1 ? 1.0 : textScale),
          decoration: BoxDecoration(
            border: Border.all(width: 2, color: Colors.grey.shade400),
            // boxShadow: <BoxShadow>[BoxShadow(color: Theme.of(context).colorScheme.secondary, blurRadius: 2.0, offset: const Offset(0.0, -0.6))],
          ),
          child: FutureBuilder(
            future: _months,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                debugPrint(snapshot.error.toString());
                return Center(child: Text('An error has occured', style: TextStyle(color: Theme.of(context).colorScheme.error)));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!_initialMonthCentered) {
                _initialMonthCentered = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _monthScrollController.jumpTo(index: _selectedMonth - 1, alignment: 0.5);
                  }
                });
              }

              final months = snapshot.data!;
              return Row(
                children: [
                  _MonthScrollArrow(
                    positions: _monthPositionsListener.itemPositions,
                    forward: false,
                    onPressed: () => _scrollMonths(forward: false),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        ScrollablePositionedList.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.all(0),
                          itemCount: 12,
                          itemScrollController: _monthScrollController,
                          itemPositionsListener: _monthPositionsListener,
                          itemBuilder: (context, i) {
                            final month = months[(i + 1).toString()];
                            return Month(
                              month: month,
                              selected: _selectedMonth,
                              onTap: () {
                                setState(() {
                                  _selectedMonth = int.parse(month['id']);
                                });
                                _centerMonth(i);
                              },
                            );
                          },
                          separatorBuilder: (context, i) => const VerticalDivider(
                            width: 2,
                            color: Colors.grey,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: _MonthScrollFade(
                            positions: _monthPositionsListener.itemPositions,
                            left: true,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: _MonthScrollFade(
                            positions: _monthPositionsListener.itemPositions,
                            left: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _MonthScrollArrow(
                    positions: _monthPositionsListener.itemPositions,
                    forward: true,
                    onPressed: () => _scrollMonths(forward: true),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

bool _hasMonthsBefore(Iterable<ItemPosition> positions) {
  if (positions.isEmpty) return false;
  final firstMonth = positions.where((position) => position.index == 0);
  if (firstMonth.isEmpty) return true;
  return firstMonth.first.itemLeadingEdge < -0.001;
}

bool _hasMonthsAfter(Iterable<ItemPosition> positions) {
  if (positions.isEmpty) return false;
  final lastMonth = positions.where((position) => position.index == 11);
  if (lastMonth.isEmpty) return true;
  return lastMonth.first.itemTrailingEdge > 1.001;
}

class _MonthScrollArrow extends StatelessWidget {
  final ValueListenable<Iterable<ItemPosition>> positions;
  final bool forward;
  final VoidCallback onPressed;

  const _MonthScrollArrow({
    required this.positions,
    required this.forward,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Iterable<ItemPosition>>(
      valueListenable: positions,
      builder: (context, items, _) {
        final enabled = forward ? _hasMonthsAfter(items) : _hasMonthsBefore(items);
        return IconButton(
          onPressed: enabled ? onPressed : null,
          tooltip: forward ? 'Mois suivants' : 'Mois précédents',
          icon: Icon(forward ? Icons.chevron_right : Icons.chevron_left),
          iconSize: 24,
          color: scheme.secondary,
          disabledColor: scheme.onSurface.withValues(alpha: 0.25),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 40, height: 48),
          style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
        );
      },
    );
  }
}

class _MonthScrollFade extends StatelessWidget {
  final ValueListenable<Iterable<ItemPosition>> positions;
  final bool left;

  const _MonthScrollFade({
    required this.positions,
    required this.left,
  });

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return ValueListenableBuilder<Iterable<ItemPosition>>(
      valueListenable: positions,
      builder: (context, items, _) {
        final visible = left ? _hasMonthsBefore(items) : _hasMonthsAfter(items);
        if (!visible) return const SizedBox.shrink();
        return IgnorePointer(
          child: Container(
            width: 28,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: left ? Alignment.centerLeft : Alignment.centerRight,
                end: left ? Alignment.centerRight : Alignment.centerLeft,
                colors: <Color>[surface, surface.withValues(alpha: 0)],
              ),
            ),
          ),
        );
      },
    );
  }
}
