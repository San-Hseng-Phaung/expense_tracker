import 'package:expense_app/database/database_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class Totalchart extends StatefulWidget {
  const Totalchart({super.key});

  @override
  State<Totalchart> createState() => _TotalchartState();
}

class _TotalchartState extends State<Totalchart> {
  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseProvider>(builder: (_, db, __) {
      var list = db.categories;
      var total = db.calculateTotalExpenses();
      return Row(
        children: [
          Expanded(
            flex: 60,
            child: Column(
              children: [
                FittedBox(
                  alignment: Alignment.center,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Total Expenses: ${NumberFormat.currency(locale: 'en_US', symbol: 'ks').format(total)}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(
                  height: 8.0,
                ),
                ...list.map((e) => Padding(
                      padding: EdgeInsets.all(3.0),
                      child: Row(
                        children: [
                          Container(
                            width: 8.0,
                            height: 8.0,
                            color: Colors.primaries[list.indexOf(e)],
                          ),
                          const SizedBox(
                            width: 5.0,
                          ),
                          Text(e.title),
                          const SizedBox(
                            width: 5.0,
                          ),
                          Text(total == 0
                              ? '0%'
                              : '${((e.totalAmount / total) * 100).toStringAsFixed(2)}%'),
                        ],
                      ),
                    ))
              ],
            ),
          ),
          Expanded(
            flex: 40,
              child: PieChart(PieChartData(
                  centerSpaceRadius: 20.0,
                  sections: total != 0
                      ? list
                          .map((e) => PieChartSectionData(
                              showTitle: false,
                              value: e.totalAmount,
                              color: Colors.primaries[list.indexOf(e)]))
                          .toList()
                      : list
                          .map((e) => PieChartSectionData(showTitle: false,color: Colors.primaries[list.indexOf(e)]))
                          .toList())))
        ],
      );
    });
  }
}
