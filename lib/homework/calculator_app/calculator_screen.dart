import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '0';
  bool _shouldReplace = false;
  
  void _addToExpression(String value) {
    setState(() {
      if (_shouldReplace) {
        _expression = value;
        _shouldReplace = false;
      } else {
        _expression += value;
      }
    });
  }
  
  void _clear() {
    setState(() {
      _expression = '';
      _result = '0';
    });
  }
  
  void _delete() {
    if (_expression.isNotEmpty) {
      setState(() {
        _expression = _expression.substring(0, _expression.length - 1);
      });
    }
  }
  
  void _calculate() {
    try {
      // Заменяем x на * для умножения
      String finalExpression = _expression.replaceAll('x', '*');
      
      // Используем парсер для вычисления выражения
      dynamic eval = _evaluateExpression(finalExpression);
      
      setState(() {
        _result = eval.toString();
        _shouldReplace = true;
        _expression = _result;
      });
    } catch (e) {
      setState(() {
        _result = 'Ошибка';
      });
    }
  }
  
  // Простой вычислитель математических выражений
  dynamic _evaluateExpression(String expression) {
    // Очень простой парсер. В реальном приложении лучше использовать специальную библиотеку
    expression = expression.replaceAll(' ', '');
    
    // Проверяем наличие операторов
    if (expression.contains('+')) {
      List<String> parts = expression.split('+');
      return _evaluateExpression(parts[0]) + _evaluateExpression(parts[1]);
    } else if (expression.contains('-')) {
      // Ищем не унарный минус
      int index = 0;
      if (expression.startsWith('-')) {
        index = expression.indexOf('-', 1);
      } else {
        index = expression.indexOf('-');
      }
      
      if (index > 0) {
        String left = expression.substring(0, index);
        String right = expression.substring(index + 1);
        return _evaluateExpression(left) - _evaluateExpression(right);
      }
    } else if (expression.contains('*')) {
      List<String> parts = expression.split('*');
      return _evaluateExpression(parts[0]) * _evaluateExpression(parts[1]);
    } else if (expression.contains('/')) {
      List<String> parts = expression.split('/');
      double divisor = _evaluateExpression(parts[1]);
      if (divisor == 0) {
        throw Exception('Деление на ноль');
      }
      return _evaluateExpression(parts[0]) / divisor;
    }
    
    // Если нет операторов, преобразуем строку в число
    if (expression.startsWith('-')) {
      return -1 * double.parse(expression.substring(1));
    }
    return double.parse(expression.isEmpty ? '0' : expression);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }
  
  // Создаем кнопку калькулятора
  Widget _buildButton(String text, {Color? color, Function()? onPressed}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: onPressed ?? () => _addToExpression(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Colors.white,
            foregroundColor: color != null ? Colors.white : Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(20),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Выйти',
          ),
        ],
      ),
      body: Column(
        children: [
          // Дисплей калькулятора
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              alignment: Alignment.bottomRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    _expression,
                    style: const TextStyle(fontSize: 24),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _result,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          // Кнопки калькулятора
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('C', color: Colors.redAccent, onPressed: _clear),
                        _buildButton('⌫', onPressed: _delete),
                        _buildButton('%'),
                        _buildButton('/', color: Colors.orange),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('7'),
                        _buildButton('8'),
                        _buildButton('9'),
                        _buildButton('x', color: Colors.orange),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('4'),
                        _buildButton('5'),
                        _buildButton('6'),
                        _buildButton('-', color: Colors.orange),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('1'),
                        _buildButton('2'),
                        _buildButton('3'),
                        _buildButton('+', color: Colors.orange),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('0'),
                        _buildButton('.'),
                        _buildButton('=', color: Colors.blue, onPressed: _calculate),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}