import 'package:expense_app/constants/icons.dart';
import 'package:expense_app/models/expense.dart';
import 'package:expense_app/models/expense_category.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseProvider with ChangeNotifier {
  List<ExpenseCategory> _categories = [];
  List<ExpenseCategory> get categories => _categories;
  List<Expense> _expenses = [];
  List<Expense> get expenses => _expenses;

  //Create Database
  Database? _database;
  Future<Database> get database async {
    //database directory
    final dbDirectory = await getDatabasesPath();
    //database name
    const dbName = 'expense_tc.db';
    //full path
    final path = join(dbDirectory, dbName);

    _database = await openDatabase(path, version: 1, onCreate: _createDb);
    return _database!;
  }

  //init database function
  static const cTable = 'categoryTable';
  static const eTable = 'expenseTable';
  Future<void> _createDb(Database db, int version) async {
    await db.transaction((txn) async {
      //create category table
      await txn.execute('''
  CREATE TABLE $cTable(
  title TEXT,
  entries INTEGER,
  totalAmount TEXT
  )
''');

      // create expense table
      await txn.execute('''
  CREATE TABLE $eTable(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT,
  amount  TEXT,
  date TEXT,
  category TEXT
  )
''');

//insert initial catgories
      for (int i = 0; i < icons.length; i++) {
        await txn.insert(cTable, {
          'title': icons.keys.toList()[i],
          'entries': 0,
          'totalAmount': (0.0).toString()
        });
      }
    });
  }

  //Fetch categories
  Future<List<ExpenseCategory>> fetchCategories() async {
    final db = await database;
    return await db.transaction((txn) async {
      return await txn.query(cTable).then((data) {
        //convert from Map<String,Object> toMap<String,dynamic>
        final converted = List<Map<String, dynamic>>.from(data);

        List<ExpenseCategory> cList = List.generate(converted.length,
            (index) => ExpenseCategory.fromString(converted[index]));
        _categories = cList;
        return _categories;
      });
    });
  }

  // update category
  Future<void> updateCategory(
      String title, int cEntries, double cTotalAmount) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn
          .update(
              cTable,
              {
                'entries': cEntries,
                'totalAmount': cTotalAmount.toString(),
              },
              where: 'title == ?',
              whereArgs: [title])
          .then((_) {
        {
          var file =
              _categories.firstWhere((element) => element.title == title);
          file.entries = cEntries;
          file.totalAmount = cTotalAmount;
          notifyListeners();
        }
      });
    });
  }

  //Fetch expense
  Future<List<Expense>> fetchAllExpenses() async {
    final db = await database;
    return await db.transaction((txn) async {
      return await txn.query(eTable).then((data) {
        //convert from Map<String,Object> toMap<String,dynamic>
        final converted = List<Map<String, dynamic>>.from(data);

        List<Expense> eList = List.generate(
            converted.length, (index) => Expense.fromString(converted[index]));
        _expenses = eList;
        return _expenses;
      });
    });
  }

  Future<List<Expense>> fetchExpensesByCategory(String category) async {
    final db = await database;
    return await db.transaction((txn) async {
      return await txn.query(eTable,
          where: 'category == ?', whereArgs: [category]).then((data) {
        //convert from Map<String,Object> toMap<String,dynamic>
        final converted = List<Map<String, dynamic>>.from(data);
        List<Expense> eList = List.generate(
            converted.length, (index) => Expense.fromString(converted[index]));
        _expenses = eList;
        return _expenses;
      });
    });
  }

  //add Expense function
  Future<void> addExpense(Expense exp) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn
          .insert(
        eTable,
        exp.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      )
          .then((generatedId) {
        final file = Expense(
            id: generatedId,
            title: exp.title,
            amount: exp.amount,
            date: exp.date,
            category: exp.category);
        _expenses.add(file);
        notifyListeners();
        //update category
        var cat = findCategory(exp.category);
        updateCategory(
            exp.category, cat.entries + 1, cat.totalAmount + exp.amount);
      });
    });
  }

  //delete Expense
  Future<void> deleteExpense(int expId, String category, double amount) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(eTable, where: 'id == ?', whereArgs: [expId]).then((_) {
        _expenses.removeWhere((element) => element.id == expId);
        notifyListeners();
        //update category
        var cat = findCategory(category);
        updateCategory(category, cat.entries - 1, cat.totalAmount - amount);
      });
    });
  }

  ExpenseCategory findCategory(String title) {
    return _categories.firstWhere((element) => element.title == title);
  }

  double calculateTotalExpenses() {
    return _categories.fold(
        0.0, (previousValue, element) => previousValue + element.totalAmount);
  }
}
