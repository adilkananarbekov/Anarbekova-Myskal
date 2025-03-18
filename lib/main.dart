import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _handleLogin() {
    if (_usernameController.text.toLowerCase() == 'admin' &&
        _passwordController.text == '12345') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => CalculatorScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid username or password.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(labelText: 'Username (admin)'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password (12345)'),
                obscureText: true,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _handleLogin,
                child: Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  @override
  _CalculatorScreenState createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _input = '';
  String _output = '';

  void _addToDisplay(String value) {
    setState(() {
      _input += value;
    });
  }

  void _clearDisplay() {
    setState(() {
      _input = '';
      _output = '';
    });
  }

  void _calculate() {
    try {
      final sanitizedInput = _input.replaceAll('x', '*').replaceAll('÷', '/');
      final result = _evaluateExpression(sanitizedInput);
      setState(() {
        _output = result.isNaN ? 'Error' : result.toString();
      });
    } catch (_) {
      setState(() {
        _output = 'Error';
      });
    }
  }

  double _evaluateExpression(String expression) {
    List<String> tokens = _tokenize(expression);
    List<double> values = [];
    List<String> operators = [];

    for (String token in tokens) {
      if (double.tryParse(token) != null) {
        values.add(double.parse(token));
      } else {
        while (operators.isNotEmpty &&
            _precedence(operators.last) >= _precedence(token)) {
          double b = values.removeLast();
          double a = values.removeLast();
          String op = operators.removeLast();
          values.add(_applyOperation(a, b, op));
        }
        operators.add(token);
      }
    }

    while (operators.isNotEmpty) {
      double b = values.removeLast();
      double a = values.removeLast();
      String op = operators.removeLast();
      values.add(_applyOperation(a, b, op));
    }

    return values.isEmpty ? double.nan : values.first;
  }

  List<String> _tokenize(String expression) {
    RegExp regex =
        RegExp(r'\d+(\.\d+)?|[-+*/]');
    return regex.allMatches(expression).map((m) => m.group(0)!).toList();
  }

  int _precedence(String op) {
    if (op == '+' || op == '-') return 1;
    if (op == '*' || op == '/') return 2;
    return 0;
  }

  double _applyOperation(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '*':
        return a * b;
      case '/':
        return b != 0 ? a / b : double.nan;
      default:
        return 0;
    }
  }

  Widget _buildButton(String label, {Color color = Colors.grey}) {
    return ElevatedButton(
      onPressed: () {
        if (label == 'AC')
          _clearDisplay();
        else if (label == '=')
          _calculate();
        else
          _addToDisplay(label);
      },
      style: ElevatedButton.styleFrom(
        shape: CircleBorder(),
        padding: EdgeInsets.all(20),
        backgroundColor: color,
      ),
      child: Text(label, style: TextStyle(fontSize: 24)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calculator'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(24),
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _input,
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _output,
                    style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  _buildButton('AC', color: Colors.red),
                  _buildButton('÷', color: Colors.orange),
                  _buildButton('x', color: Colors.orange),
                  _buildButton('-', color: Colors.orange),
                  _buildButton('7'),
                  _buildButton('8'),
                  _buildButton('9'),
                  _buildButton('+', color: Colors.orange),
                  _buildButton('4'),
                  _buildButton('5'),
                  _buildButton('6'),
                  _buildButton('='),
                  _buildButton('1'),
                  _buildButton('2'),
                  _buildButton('3'),
                  _buildButton('0'),
                  _buildButton('.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
