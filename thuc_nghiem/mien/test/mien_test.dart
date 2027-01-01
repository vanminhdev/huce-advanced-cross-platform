import 'package:mien/mien.dart';
import 'package:test/test.dart';

const but = SanPham(id: 1, ten: 'Bút', gia: 100000, tonKho: 3);
const vo = SanPham(id: 2, ten: 'Vở', gia: 99999, tonKho: 5);

class RepoGia implements DonHangRepository {
  int soLan = 0;
  @override
  Future<KetQua<DonHang>> tao(GioHang gio, String tinh) async {
    soLan++;
    return ThanhCong(DonHang(9, gio.tong));
  }
}

void main() {
  test('giỏ trống không tính phí giao', () {
    expect(const GioHang().tong, 0);
  });
  test('dưới ngưỡng thì cộng phí giao', () {
    expect(const GioHang([DongGio(vo, 1)]).tong, 129999);
  });
  test('đúng ngưỡng thì miễn phí giao', () {
    expect(const GioHang([DongGio(but, 3)]).tong, 300000);
  });
  test('sát dưới ngưỡng vẫn tính phí giao', () {
    expect(const GioHang([DongGio(vo, 3)]).phiGiao, 30000);
  });
  test('thêm trùng sản phẩm thì tăng số lượng', () {
    final kq = const GioHang([DongGio(but, 1)]).them(but);
    final gio = (kq as ThanhCong<GioHang>).duLieu;
    expect(gio.dong, hasLength(1));
    expect(gio.soLuong(1), 2);
  });
  test('không thêm quá tồn kho', () {
    final kq = const GioHang([DongGio(but, 3)]).them(but);
    expect((kq as ThatBai<GioHang>).loi, isA<HetHang>());
  });
  test('bớt dòng còn một thì xóa dòng', () {
    expect(const GioHang([DongGio(but, 1)]).bot(1).dong, isEmpty);
  });
  test('đặt giỏ trống bị từ chối và không gọi repository', () async {
    final repo = RepoGia();
    final kq = await DatHang(repo)(const GioHang(), 'Hà Nội');
    expect((kq as ThatBai<DonHang>).loi, isA<GioTrong>());
    expect(repo.soLan, 0);
  });
  test('ngoài vùng giao bị từ chối và không gọi repository', () async {
    final repo = RepoGia();
    final kq = await DatHang(repo)(const GioHang([DongGio(but, 1)]), 'Cà Mau');
    expect((kq as ThatBai<DonHang>).loi, isA<NgoaiVungGiao>());
    expect(repo.soLan, 0);
  });
  test('đặt hàng hợp lệ trả về đơn', () async {
    final kq = await DatHang(RepoGia())(
        const GioHang([DongGio(but, 1)]), ' Hà Nội ');
    expect((kq as ThanhCong<DonHang>).duLieu.tong, 130000);
  });
}
