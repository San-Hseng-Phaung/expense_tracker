import 'package:expense_app/constants/icons.dart';
import 'package:expense_app/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AllExpenseList extends StatefulWidget {
  const AllExpenseList({super.key});

  @override
  State<AllExpenseList> createState() => _AllExpenseListState();
}

class _AllExpenseListState extends State<AllExpenseList> {
  late Future _allExpensesList;

  Future _getAllExpenses() async {
    final provider = Provider.of<DatabaseProvider>(context, listen: false);
    return await provider.fetchAllExpenses();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _allExpensesList = _getAllExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All expenses'),
      ),
      body: FutureBuilder(
          future: _allExpensesList,
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(snapshot.error.toString()),
                );
              } else {
                return Consumer<DatabaseProvider>(builder: (_, db, __) {
                  var list = db.expenses;
                  return list.isNotEmpty
                      ? ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (_, i) => ListTile(
                                leading: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(icons[list[i].category]),
                                ),
                                title: Text(list[i].title),
                                subtitle: Text(DateFormat('MMMM dd yyyy')
                                    .format(list[i].date)),
                                trailing: Text(NumberFormat.currency(
                                        locale: 'en_US', symbol: 'ks')
                                    .format(list[i].amount)),
                              ))
                      : Center(
                          child: Text('No entries found'),
                        );
                });
              }
            } else {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
          }),
    );
  }
}
