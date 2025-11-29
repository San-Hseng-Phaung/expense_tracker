import 'package:expense_app/constants/icons.dart';
import 'package:expense_app/database/database_provider.dart';
import 'package:expense_app/models/expense.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key});

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  DateTime? _date;
  String _initialValue = 'Other';

  _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
        context: context,
        firstDate: DateTime(2023),
        lastDate: DateTime.now(),
        initialDate: DateTime.now());

    if (pickedDate != null) {
      setState(() {
        _date = pickedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DatabaseProvider>(context,listen: false);
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            //title box
            TextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: 'Title of expense',
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            //amount box
            TextField(
              controller: _amount,
              decoration: InputDecoration(
                labelText: 'Amount of expense',
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_date != null
                    ? DateFormat('MMMM dd yyyy').format(_date!)
                    : 'Select Date'),
                IconButton(
                    onPressed: () => _pickDate(),
                    icon: Icon(Icons.calendar_month))
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Category'),
                DropdownButton(
                  value: _initialValue,
                    items: icons.keys
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                    onChanged: (newValue) {
                      setState(() {
                        _initialValue = newValue!;
                      });
                    })
              ],
            ),
              const SizedBox(
              height: 20,
            ),
            ElevatedButton.icon(onPressed: (){
              if(_title.text != '' && _amount.text != ''){
                final exp = Expense(id:0,
                title: _title.text,
                amount: double.parse(_amount.text),
                date: _date!=null ? _date!  : DateTime.now(),
                category: _initialValue,
                );
              provider.addExpense(exp);
              Navigator.pop(context);

              }
            }, label: Text('Add Expense'), icon: Icon(Icons.add),)
          ],
        ),
      ),
    );
  }
}
