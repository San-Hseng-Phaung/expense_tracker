import 'package:expense_app/constants/icons.dart';
import 'package:expense_app/database/database_provider.dart';
import 'package:expense_app/models/expense.dart';
import 'package:expense_app/screens/expense_screen/confirm_box.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ExpenseList extends StatefulWidget {
  final String category;
  const ExpenseList({super.key, required this.category});

  @override
  State<ExpenseList> createState() => _ExpenseListState();
}

class _ExpenseListState extends State<ExpenseList> {
  late Future<List<Expense>> _expenseList;
  Future<List<Expense>> _getExpenseList() async {
    final provider = Provider.of<DatabaseProvider>(context, listen: false);
    return await provider.fetchExpensesByCategory(widget.category);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _expenseList = _getExpenseList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Expense'),
        ),
        body: FutureBuilder(
            future: _expenseList,
            builder: (_, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(snapshot.error.toString()),
                  );
                } else {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        Expanded(child:
                            Consumer<DatabaseProvider>(builder: (_, db, __) {
                          var exList = db.expenses;
                          return exList.isNotEmpty
                              ? ListView.builder(
                                  itemCount: exList.length,
                                  itemBuilder: (_, i) => Dismissible(
                                    key: ValueKey(exList[i].id),
                                    confirmDismiss: (_) async{
                                      showDialog(context: context, builder: (_)=>ConfirmBox(exp: exList[i]));
                                    },
                                    child: ListTile(
                                          leading: Padding(
                                            padding: EdgeInsets.all(8),
                                            child:
                                                Icon(icons[exList[i].category]),
                                          ),
                                          title: Text(exList[i].title),
                                          subtitle: Text(
                                              DateFormat('MMMM dd yyyy')
                                                  .format(exList[i].date)),
                                          trailing: Text(NumberFormat.currency(
                                                  locale: 'en_US', symbol: 'ks')
                                              .format(exList[i].amount)),
                                        ),
                                  ))
                              : Center(
                                  child: Text('No Expenses Added'),
                                );
                        }))
                      ],
                    ),
                  );
                }
              } else {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
            }));
  }
}
