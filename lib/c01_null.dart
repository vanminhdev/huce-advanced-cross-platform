String? timTen(Map<int, String> ds, int id) => ds[id];

void main() {
  final ten = timTen({1: 'An'}, 2);
  print(ten?.toUpperCase() ?? 'Không tìm thấy');
  if (ten != null) {
    print(ten.length);          // đã được thăng cấp thành String
  }
}
