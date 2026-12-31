import 'package:calendrier_fruits_et_legumes/components/month.dart';
import 'package:calendrier_fruits_et_legumes/components/scrollable_month_strip.dart';
import 'package:calendrier_fruits_et_legumes/utils.dart';
import 'package:flutter/material.dart';

class FruitDetailPage extends StatefulWidget {
  final dynamic fruit;

  const FruitDetailPage({Key? key, required this.fruit}) : super(key: key);

  @override
  State<FruitDetailPage> createState() => _FruitDetailPageState();
}

class _FruitDetailPageState extends State<FruitDetailPage> {
  late Future<Map<String, dynamic>> _months;
  final _monthsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _months = getDataFromJsonFile('months');
  }

  @override
  void dispose() {
    _monthsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Scaffold(
      appBar: AppBar(title: Text(widget.fruit['label'])),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Center(
                child: Hero(
                  tag: (widget.fruit['img_path'] != null) ? widget.fruit['img_path'] : 'f${widget.fruit['id']}',
                  child: Image(
                    image: AssetImage((widget.fruit['img_path'] != null) ? 'assets/imgs/${widget.fruit['img_path']}' : 'assets/imgs/default_fruit.webp'),
                    height: 300,
                    alignment: Alignment.center,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Description :',
              style: TextStyle(
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.bold,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
              child: Text(widget.fruit['description']),
            ),
            const SizedBox(height: 10),
            const Text(
              'Saison :',
              style: TextStyle(
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              height: 80 * (textScale < 1 ? 1.0 : textScale),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FutureBuilder(
                future: _months,
                builder: (context, smonths) {
                  if (smonths.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (smonths.hasError) {
                    debugPrint(smonths.error.toString());
                    return Center(child: Text('An error has occured', style: TextStyle(color: Theme.of(context).colorScheme.error)));
                  } else if (smonths.hasData) {
                    return ScrollableMonthStrip(
                      controller: _monthsScrollController,
                      showArrows: true,
                      fadeWidth: 20,
                      child: Row(
                        children: [
                          for (dynamic month in smonths.data!.values) Month(month: month, fruit: widget.fruit, horizontalPadding: 5),
                        ],
                      ),
                    );
                  } else {
                    return const Center(child: CircularProgressIndicator());
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
