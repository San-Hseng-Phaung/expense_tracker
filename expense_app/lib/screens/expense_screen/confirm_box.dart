import 'package:expense_app/database/database_provider.dart';
import 'package:expense_app/models/expense.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ConfirmBox extends StatelessWidget {
  final Expense exp;
  const ConfirmBox({super.key,required this.exp});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DatabaseProvider>(context,listen: false);
    return AlertDialog(
      title: Text('Delete ${exp.title} ?'),
      content: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(onPressed: (){
            Navigator.pop(context,false);//don't delete
          }, child: Text('Cancel')),
          const SizedBox(width: 5.0,),
          ElevatedButton(onPressed: (){
            Navigator.of(context).pop(true); //delete
            provider.deleteExpense(exp.id, exp.category, exp.amount);
          }, child: Text('Ok'))
        ],
      ),

    );
  }
}