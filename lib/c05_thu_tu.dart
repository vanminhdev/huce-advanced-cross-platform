import 'dart:async';

void main() {
  print('1');
  Future(() => print('4'));
  Future.microtask(() => print('3'));
  print('2');
}
