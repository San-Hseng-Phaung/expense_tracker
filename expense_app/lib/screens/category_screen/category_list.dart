import 'package:expense_app/database/database_provider.dart';
import 'package:expense_app/screens/expense_screen/expense_list.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CategoryList extends StatelessWidget {
  const CategoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseProvider>(builder: (_,db,__){
      var _categoryList = db.categories;
      return ListView.builder(
        itemCount: _categoryList.length,
        itemBuilder: (_,index)=>ListTile(
          onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (context)=>ExpenseList(category: _categoryList[index].title,))),
        leading: Padding(padding: EdgeInsets.all(8),
        child: Icon(_categoryList[index].icon),),
        title: Text(_categoryList[index].title),
        subtitle: Text('entries: ${_categoryList[index].entries}'),
        trailing: Text(NumberFormat.currency(locale: 'en_US',symbol: 'ks').format(_categoryList[index].totalAmount)),
      ));
    });
  }
}