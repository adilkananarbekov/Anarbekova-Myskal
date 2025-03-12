import 'dart:math';
import 'dart:async';

void main() async {
  print('Starting the program...');

  List<int> numbers = [4, 8, 15, 16, 23, 42];
  
  try {
    int sum = await calculateSumAfterDelay(numbers);
    print('Sum of array elements: $sum');
  } catch (e) {
    print('Error occurred: $e');
  }
  
  print('Program completed!');
}

Future<int> calculateSumAfterDelay(List<int> array) {
  Completer<int> completer = Completer<int>();

  final random = Random();
  final seconds = random.nextInt(5) + 1;
  print('The calculation will complete in $seconds seconds...');
 
  Timer(Duration(seconds: seconds), () {
    try {
      int sum = array.reduce((a, b) => a + b);

      completer.complete(sum);
    } catch (e) {
      completer.completeError('Failed to calculate sum: $e');
    }
  });

  return completer.future;
}