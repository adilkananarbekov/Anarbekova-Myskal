import 'dart:async';
import 'dart:math';

void main() {
  print('Starting try/catch/then examples...\n');

  exampleTryCatchWithAsyncAwait();
  
  exampleThenCatchError();
  
  exampleWhenComplete();
  
  exampleChainingFutures();
}

void exampleTryCatchWithAsyncAwait() async {
  print('EXAMPLE 1: try-catch with async/await');
  
  try {
    print('Fetching data...');
    String data = await fetchData(true);
    print('Data received: $data');
  } catch (e) {
    print('Error caught: $e');
  } finally {
    print('Finally block executed');
  }
  
  print('Example 1 completed\n');
}

void exampleThenCatchError() {
  print('EXAMPLE 2: then() and catchError()');
  
  print('Fetching data...');
  fetchData(false)
    .then((data) {
      print('Data received: $data');
    })
    .catchError((error) {
      print('Error caught: $error');
    })
    .whenComplete(() {
      print('Operation completed');
      print('Example 2 completed\n');
    });
}

void exampleWhenComplete() {
  print('EXAMPLE 3: whenComplete()');

  fetchData(true)
    .then((data) {
      print('This won\'t execute due to error');
      return 'Processed: $data';
    }, onError: (e) {
      print('First error handler: $e');
      return 'Recovered from error';
    })
    .then((result) {
      print('Result: $result');
    })
    .catchError((e) {
      print('Second error handler (won\'t trigger): $e');
    })
    .whenComplete(() {
      print('Example 3 completed\n');
    });
}

void exampleChainingFutures() {
  print('EXAMPLE 4: Chaining futures');
  
  fetchData(false)
    .then((data) {
      print('First operation: $data');
      return processData(data);
    })
    .then((processedData) {
      print('Second operation: $processedData');
      return Future<String>.error('Simulated error in chain');
    })
    .then((finalData) {
      print('Third operation: $finalData');
      return 'Final: $finalData';
    })
    .catchError((e) {
      print('Chain error caught: $e');
      return 'Recovered chain';
    })
    .then((result) {
      print('Chain result after error recovery: $result');
      print('Example 4 completed\n');
    });
}

Future<String> fetchData(bool shouldFail) async {
  await Future.delayed(Duration(seconds: 1));
  
  if (shouldFail) {
    throw 'Network error: could not fetch data';
  }
  
  return 'Some important data';
}

Future<String> processData(String data) async {
  await Future.delayed(Duration(milliseconds: 500));
  return 'Processed: $data';
}