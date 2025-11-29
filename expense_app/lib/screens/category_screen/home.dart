import 'package:expense_app/database/database_provider.dart';
import 'package:expense_app/models/expense_category.dart';
import 'package:expense_app/screens/category_screen/category_list.dart';
import 'package:expense_app/screens/category_screen/totalChart.dart';
import 'package:expense_app/screens/expense_screen/all_expense_list.dart';
import 'package:expense_app/screens/expense_screen/expense_form.dart';
import 'package:expense_app/screens/expense_screen/expense_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future _categoryList;

  Future _getCategoryList() async {
    final provider =
        Provider.of<DatabaseProvider>(context, listen: false); // context.read()
    return await provider.fetchCategories();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _categoryList = _getCategoryList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Category'),
      ),
      body: FutureBuilder(
          future: _categoryList,
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(snapshot.error.toString()),
                );
              } else {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 250,
                        child: Totalchart(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Expenses',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => AllExpenseList()));
                              },
                              child: Text('View All')),
                        ],
                      ),
                      Expanded(child: CategoryList()),
                    ],
                  ),
                );
              }
            } else {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
          }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
              context: context,
              builder: (_) => ExpenseForm(),
              isScrollControlled: true);
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
